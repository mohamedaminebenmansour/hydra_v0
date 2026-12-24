import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/ui/pictures.dart';

/// A drawing forgotten would be an empty place on the screen, without error.
void main() {
  test('each picture has its file, and each file is used', () {
    final files = Directory('assets/pictures').listSync().whereType<File>();
    expect(
      {for (final f in files) f.uri.pathSegments.last},
      {for (final p in Pic.values) '${p.name}.svg'},
    );
  });

  test('a drawing has no letters: they would need a font and a language', () {
    for (final p in Pic.values) {
      final text = File('assets/pictures/${p.name}.svg').readAsStringSync();
      expect(text, isNot(contains('<text')), reason: p.name);
    }
  });
}
