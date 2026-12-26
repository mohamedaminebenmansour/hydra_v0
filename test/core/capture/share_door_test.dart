import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/capture/providers.dart';

/// T197: « Partager » of WhatsApp is behind one switch, off by default, in the
/// Dart code and in the manifest together.
void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  test('the code is off when nobody says anything', () {
    expect(shareInSwitch, isFalse);
  });

  test('only the alias receives a sound, and the switch opens it', () {
    final alias = RegExp(
      '<activity-alias.*?</activity-alias>',
      dotAll: true,
    ).allMatches(manifest).single[0]!;
    expect(alias, contains(r'android:enabled="${shareIn}"'));
    expect(alias, contains('android.intent.action.SEND_MULTIPLE'));
    final rest = manifest.replaceFirst(alias, '');
    expect(rest, isNot(contains('android.intent.action.SEND')));
    expect(rest, isNot(contains('audio/')));
  });

  test('the manifest and the code read the same word', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    final code = File('lib/core/capture/providers.dart').readAsStringSync();
    expect(gradle, contains('"HYDRA_SHARE_IN=true"'));
    expect(gradle, contains('manifestPlaceholders["shareIn"]'));
    expect(code, contains("bool.fromEnvironment('HYDRA_SHARE_IN')"));
  });
}
