import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// The lock of the phone (finger, face or code), asked before « Mon argent ».
abstract interface class PhoneLock {
  /// True when the person opened it, or when this phone has no lock.
  Future<bool> open(String reason);
}

class SystemPhoneLock implements PhoneLock {
  final _auth = LocalAuthentication();

  @override
  Future<bool> open(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) return true;
      return await _auth.authenticate(localizedReason: reason);
    } on LocalAuthException catch (e) {
      return e.code == LocalAuthExceptionCode.noCredentialsSet;
    } on PlatformException {
      return false;
    }
  }
}

final phoneLockProvider = Provider<PhoneLock>((ref) => SystemPhoneLock());
