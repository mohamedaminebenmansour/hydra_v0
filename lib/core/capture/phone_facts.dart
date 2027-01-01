import 'package:flutter/services.dart';

import 'ports.dart';

/// `PhoneFacts.kt` reads them: no plugin for seven lines of Android.
class AndroidFacts implements FactsPort {
  static const _channel = MethodChannel('hydra/phone');

  @override
  Future<PhoneFacts?> read() async {
    try {
      final found = await _channel.invokeMapMethod<String, Object?>('facts');
      return found == null ? null : PhoneFacts.fromJson(found);
    } on MissingPluginException {
      return null; // The background job, and the iPhone.
    } on PlatformException {
      return null;
    }
  }
}
