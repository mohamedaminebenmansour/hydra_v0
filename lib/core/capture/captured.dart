import 'package:flutter/foundation.dart';

enum MediaKind { photo, voice }

/// A photo or voice already in the folder of the app, small, with its proof.
@immutable
class CapturedFile {
  const CapturedFile({
    required this.id,
    required this.kind,
    required this.path,
    required this.sha256,
  });

  factory CapturedFile.fromJson(Map<String, dynamic> json) => CapturedFile(
    id: json['id'] as String,
    kind: MediaKind.values.byName(json['kind'] as String),
    path: json['path'] as String,
    sha256: json['sha256'] as String,
  );

  final String id;
  final MediaKind kind;
  final String path;
  final String sha256;

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'path': path,
    'sha256': sha256,
  };
}

/// Where the phone was: a fact to read, never a reason to block (rule C3).
@immutable
class PhonePosition {
  const PhonePosition({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.at,
    required this.mocked,
  });

  factory PhonePosition.fromJson(Map<String, dynamic> json) => PhonePosition(
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
    accuracyM: (json['accuracyM'] as num).toDouble(),
    at: DateTime.parse(json['at'] as String),
    mocked: json['mocked'] as bool,
  );

  final double lat;
  final double lng;
  final double accuracyM;
  final DateTime at;

  /// Android says that another app gives a false position.
  final bool mocked;

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    'accuracyM': accuracyM,
    'at': at.toUtc().toIso8601String(),
    'mocked': mocked,
  };
}
