import 'package:flutter/foundation.dart';

/// What the trench went through, or what was put under the pipe.
enum GroundKind {
  earth('EARTH'),
  rock('ROCK'),
  sand('SAND');

  const GroundKind(this.word);
  final String word;
}

/// Metres of one ground, on the line of the entry. The phone says what was
/// seen; the server calculates (docs/SYNC.md §6).
@immutable
class GroundStretch {
  const GroundStretch(this.kind, this.from, this.to);

  factory GroundStretch.fromJson(Map<String, dynamic> json) => GroundStretch(
    GroundKind.values.firstWhere((k) => k.word == json['kind']),
    json['from'] as num,
    json['to'] as num,
  );

  final GroundKind kind;
  final num from;
  final num to;

  Map<String, dynamic> toJson() => {'kind': kind.word, 'from': from, 'to': to};
}

/// The stretch of the day in at most five pieces, cut at whole metres: near
/// enough to show with a finger where the rock was.
List<({num from, num to})> fifths(num from, num to) {
  final count = (to - from).floor().clamp(1, 5);
  num cut(int i) => i == 0
      ? from
      : i == count
      ? to
      : (from + (to - from) * i / count).round();
  return [for (var i = 0; i < count; i++) (from: cut(i), to: cut(i + 1))];
}

/// What was touched becomes stretches, side by side pieces together. [rock]:
/// the numbers of the pieces in rock; the others are earth. Sand lies under the
/// whole pipe, or only where the rock was.
List<GroundStretch> groundsOf(
  num from,
  num to, {
  required Set<int> rock,
  required bool sand,
}) {
  final pieces = fifths(from, to);
  final dug = <GroundStretch>[];
  for (final (i, p) in pieces.indexed) {
    final kind = rock.contains(i) ? GroundKind.rock : GroundKind.earth;
    if (dug.isNotEmpty && dug.last.kind == kind) {
      dug.last = GroundStretch(kind, dug.last.from, p.to);
    } else {
      dug.add(GroundStretch(kind, p.from, p.to));
    }
  }
  final both = dug.length > 1;
  return [
    ...dug,
    if (sand && !both) GroundStretch(GroundKind.sand, from, to),
    if (sand && both)
      for (final g in dug)
        if (g.kind == GroundKind.rock)
          GroundStretch(GroundKind.sand, g.from, g.to),
  ];
}
