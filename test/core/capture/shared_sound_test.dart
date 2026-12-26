import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/capture/shared_sound.dart';

void main() {
  DateTime? said(String name) =>
      SharedSound(path: '', name: name, size: 1).saidAt;

  test('the day is read in the name that WhatsApp gives', () {
    expect(said('PTT-20260120-WA0003.opus'), DateTime(2026, 1, 20, 12));
    expect(said('AUD-20260120-WA0003.m4a'), DateTime(2026, 1, 20, 12));
    expect(
      said('WhatsApp Audio 2026-01-20 at 07.42.10.ogg'),
      DateTime(2026, 1, 20, 7, 42, 10),
    );
    expect(
      said('WhatsApp Ptt 2026-01-20 at 7.42.10 PM.ogg'),
      DateTime(2026, 1, 20, 19, 42, 10),
    );
    expect(
      said('WhatsApp Ptt 2026-01-20 at 12.05.00 AM.ogg'),
      DateTime(2026, 1, 20, 0, 5),
    );
  });

  test('a name that says nothing, or a day that does not exist: no day', () {
    expect(said('voix.opus'), isNull);
    expect(said('PTT-20260231-WA0003.opus'), isNull);
    expect(said('WhatsApp Audio 2026-13-20 at 07.42.10.ogg'), isNull);
  });

  test('the first bytes say what it is, never the name', () {
    bool sound(List<int> head) => SharedSound.isSound(Uint8List.fromList(head));
    expect(sound('OggS....'.codeUnits), isTrue);
    expect(sound([0, 0, 0, 24, ...'ftypM4A '.codeUnits]), isTrue);
    expect(sound([0x1A, 0x45, 0xDF, 0xA3]), isTrue);
    expect(sound('%PDF-1.7'.codeUnits), isFalse);
    expect(sound('Ogg'.codeUnits), isFalse);
    expect(sound(const []), isFalse);
  });
}
