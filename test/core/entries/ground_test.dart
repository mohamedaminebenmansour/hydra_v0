import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/entries/ground.dart';

/// T369: the ground of a stretch, said with a finger.
void main() {
  List<(String, num, num)> said(
    num from,
    num to,
    Set<int> rock, {
    bool sand = false,
  }) => [
    for (final g in groundsOf(from, to, rock: rock, sand: sand))
      (g.kind.word, g.from, g.to),
  ];

  test('five pieces at most, cut at whole metres, without a hole', () {
    expect(fifths(0, 100).map((p) => p.to), [20, 40, 60, 80, 100]);
    expect(fifths(60, 63), [
      (from: 60, to: 61),
      (from: 61, to: 62),
      (from: 62, to: 63),
    ]);
    expect(fifths(60, 60.5), [(from: 60, to: 60.5)]);
    for (final (from, to) in [(0, 7), (12.5, 48), (3, 101), (0, 2.4)]) {
      final all = fifths(from, to);
      expect((all.first.from, all.last.to), (from, to));
      for (var i = 1; i < all.length; i++) {
        expect(all[i].from, all[i - 1].to);
        expect(all[i].to, greaterThan(all[i].from));
      }
    }
  });

  test('pieces side by side are one stretch; sand only where the rock is', () {
    expect(said(0, 100, {}), [('EARTH', 0, 100)]);
    expect(said(0, 100, {0, 1, 2, 3, 4}, sand: true), [
      ('ROCK', 0, 100),
      ('SAND', 0, 100),
    ]);
    expect(said(0, 100, {2}, sand: true), [
      ('EARTH', 0, 40),
      ('ROCK', 40, 60),
      ('EARTH', 60, 100),
      ('SAND', 40, 60),
    ]);
    expect(said(0, 100, {}, sand: true), [('EARTH', 0, 100), ('SAND', 0, 100)]);
  });
}
