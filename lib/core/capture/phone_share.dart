import 'package:flutter/services.dart';

import 'ports.dart';
import 'shared_sound.dart';

/// « Partager » of WhatsApp: `ShareReceiver.kt` copies the sounds, this reads
/// them. No plugin says what it does with the sounds of WhatsApp.
class PhoneShare implements SharePort {
  static const _channel = MethodChannel('hydra/share');

  @override
  Future<List<SharedSound>> take() async {
    final List<Map<dynamic, dynamic>>? found;
    try {
      found = await _channel.invokeListMethod<Map<dynamic, dynamic>>('take');
    } on MissingPluginException {
      return const []; // iPhone: not yet (docs/PLAN.md).
    }
    return [
      for (final f in found ?? const <Map<dynamic, dynamic>>[])
        SharedSound(
          path: f['path'] as String,
          name: f['name'] as String? ?? '',
          size: f['size'] as int,
        ),
    ];
  }

  @override
  void onArrival(void Function() arrived) =>
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'arrived') arrived();
      });
}
