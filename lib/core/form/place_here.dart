import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models/places_answer.dart';
import '../capture/captured.dart';
import '../entries/entry.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../entries/providers.dart';
import 'place_choice.dart';

/// A line that passes where the person stands. The phone finds a place on a
/// line already drawn by the office; it never measures a length (T370).
@immutable
class NearLine {
  const NearLine(this.line, this.mark, this.away, this.pk);
  final WorkLine line;

  /// The nearest point of the plan, or mark every ten metres.
  final num mark;

  /// The same place at the metre, for where a rock begins or ends: a person
  /// looks at it before it leaves (T398).
  final num pk;

  /// Metres between the person and the line.
  final double away;
}

/// A worse position says nothing useful about a line.
const _worst = 30.0;

/// Beside the trench, not in it.
const _beside = 15.0;

/// Closer than this, two lines cannot be told apart.
const _apart = 10.0;

const _metresOfDegree = 111320.0;

/// The nearest line first. Several = the phone cannot tell: it asks.
List<NearLine> linesNear(List<WorkLine> lines, PhonePosition at) {
  if (at.accuracyM > _worst) return const [];
  final near = [
    for (final l in lines)
      if (_nearest(l, at) case final n? when n.away <= _beside + at.accuracyM)
        n,
  ]..sort((a, b) => a.away.compareTo(b.away));
  if (near.isEmpty) return near;
  final doubt = max(_apart, at.accuracyM);
  return [...near.where((n) => n.away - near.first.away <= doubt)];
}

NearLine? _nearest(WorkLine line, PhonePosition at) {
  final wide = _metresOfDegree * cos(at.lat * pi / 180);
  (double, double) flat(LinePoint p) =>
      ((p.lng - at.lng) * wide, (p.lat - at.lat) * _metresOfDegree);
  double? away;
  num pk = line.from;
  for (var i = 1; i < line.drawn.length; i++) {
    final (before, after) = (line.drawn[i - 1], line.drawn[i]);
    final ((ax, ay), (bx, by)) = (flat(before), flat(after));
    final (dx, dy) = (bx - ax, by - ay);
    final long = dx * dx + dy * dy;
    final part = long == 0
        ? 0.0
        : (-(ax * dx + ay * dy) / long).clamp(0.0, 1.0);
    final there = sqrt(pow(ax + part * dx, 2) + pow(ay + part * dy, 2));
    if (away != null && there >= away) continue;
    away = there;
    pk = before.pk + part * (after.pk - before.pk);
  }
  if (away == null) return null;
  final mark = marksOf(
    line,
  ).reduce((a, b) => (b - pk).abs() < (a - pk).abs() ? b : a);
  return NearLine(line, mark, away, pk.round().clamp(line.from, line.to));
}

/// The step this phone said last on each line.
final lastStepsProvider = Provider<Map<String, String>>((ref) {
  final steps = <String, String>{};
  for (final e in ref.watch(myEntriesProvider).value ?? const <Entry>[]) {
    final place = e.draft.place;
    if (e.draft.kind != EntryKind.work || place?.lineId == null) continue;
    if (place!.step case final step?) {
      steps.putIfAbsent(place.lineId!, () => step);
    }
  }
  return steps;
});

/// « Jusqu'ici »: the step of the last time, from where it stopped to where the
/// person stands. Null when the work already passed here, or when no step is
/// known on this line.
EntryPlace? upToHere(
  NearLine near,
  Map<String, String> lastSteps,
  List<EntryPlace> said,
) {
  final step = near.line.step(lastSteps[near.line.id]);
  if (step == null) return null;
  final next = nextOn(step, near.line.id, said);
  if (near.mark <= next) return null;
  return EntryPlace(
    name: near.line.name,
    lineId: near.line.id,
    step: step.label,
  ).between(next, near.mark);
}
