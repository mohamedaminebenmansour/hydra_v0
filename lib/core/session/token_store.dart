import 'dart:convert';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Who is signed in on this phone.
@immutable
class SignedIn {
  const SignedIn({
    required this.personId,
    required this.personName,
    required this.token,
    this.ended = false,
    this.his = false,
  });

  factory SignedIn.fromJson(Map<String, dynamic> json) => SignedIn(
    personId: json['personId'] as String,
    personName: json['personName'] as String,
    token: json['token'] as String,
    ended: json['ended'] as bool? ?? false,
    his: json['his'] as bool? ?? false,
  );

  final String personId;
  final String personName;
  final String token;

  /// The server stopped this phone, or 30 days have passed. The person can
  /// still record and read; the sending waits for a new sign-in (SYNC.md §7).
  final bool ended;

  /// A person of a subcontractor (T381): only his own pages, never those of
  /// the company.
  final bool his;

  Map<String, dynamic> toJson() => {
    'personId': personId,
    'personName': personName,
    'token': token,
    'ended': ended,
    'his': his,
  };

  SignedIn end() => SignedIn(
    personId: personId,
    personName: personName,
    token: token,
    ended: true,
    his: his,
  );
}

/// The safe of the phone: the token is never in the database.
abstract interface class TokenStore {
  Future<SignedIn?> read();
  Future<void> write(SignedIn? person);
}

class SecureTokenStore implements TokenStore {
  static const _key = 'signed_in';
  final _safe = const FlutterSecureStorage();

  @override
  Future<SignedIn?> read() async {
    final text = await _safe.read(key: _key);
    return text == null
        ? null
        : SignedIn.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  @override
  Future<void> write(SignedIn? person) => person == null
      ? _safe.delete(key: _key)
      : _safe.write(key: _key, value: jsonEncode(person.toJson()));
}

/// The name shown in HYDRA beside « Arrêter ce téléphone ».
Future<String> readPhoneName() async {
  try {
    final info = await DeviceInfoPlugin().deviceInfo;
    final d = info.data;
    final name = [
      d['manufacturer'],
      d['model'],
    ].whereType<String>().join(' ').trim();
    return name.isEmpty ? defaultTargetPlatform.name : name;
  } on Exception {
    return defaultTargetPlatform.name;
  }
}
