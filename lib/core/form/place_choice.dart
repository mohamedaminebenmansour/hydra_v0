import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models/places_answer.dart';
import '../entries/entry.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../entries/entry_state.dart';
import '../entries/providers.dart';
import '../session/providers.dart';

/// One answer to « Jusqu'où ? ».
@immutable
class HowFar {
  const HowFar(this.from, this.to, {this.hole = false});
  final num from;
  final num to;

  /// It fills what was jumped.
  final bool hole;
}

/// Between the points of the plan, a mark every ten metres: near enough to
/// see. Who pays measures.
const _mark = 10;

/// The holes first, then every point and mark after [next].
List<HowFar> howFar(WorkLine line, LineStep step, num next) {
  final ahead = <num>{
    for (final p in line.points) p.pk,
    for (var m = (next ~/ _mark + 1) * _mark; m < line.to; m += _mark) m,
    line.to,
  }.where((m) => m > next && m <= line.to).toList()..sort();
  return [
    for (final h in step.holes) HowFar(h.from, h.to, hole: true),
    for (final m in ahead) HowFar(next, m),
  ];
}

/// Every point and mark, for a problem.
List<num> marksOf(WorkLine line) => <num>{
  line.from,
  for (final p in line.points) p.pk,
  for (var m = (line.from ~/ _mark + 1) * _mark; m < line.to; m += _mark) m,
  line.to,
}.where((m) => m >= line.from && m <= line.to).toList()..sort();

/// « P2 + 20 m », as the plan and the office say it.
String placeOn(WorkLine line, num pk) {
  final before = [...line.points.where((p) => p.pk <= pk)]
    ..sort((a, b) => a.pk.compareTo(b.pk));
  if (before.isEmpty) return '${_metres(pk)} m';
  final rest = pk - before.last.pk;
  return rest < 1
      ? before.last.label
      : '${before.last.label} + ${_metres(rest)} m';
}

String _metres(num value) => value.round().toString();

/// What this phone said and the server has not counted yet: without internet,
/// the second entry of the day begins where the first one ended.
final saidHereProvider = Provider<List<EntryPlace>>((ref) {
  final seen = ref.watch(placesSeenProvider).value;
  final mine = ref.watch(myEntriesProvider).value ?? const <Entry>[];
  return [
    for (final e in mine)
      if (e.draft.kind == EntryKind.work && _counts(e, seen))
        // The end of a rock is not « jusqu'où »: the server counts it.
        if (e.draft.place case final place? when place.rock == null) place,
  ];
});

bool _counts(Entry e, DateTime? seen) => switch (e.state) {
  EntryState.saved => true,
  EntryState.sent ||
  EntryState.accepted => seen == null || e.draft.capturedAt.isAfter(seen),
  EntryState.refused || EntryState.stopped => false,
};

/// The rocks begun on this site and not ended: those of the server, and those
/// that this phone says without internet.
final openRocksProvider = Provider.family<List<OpenRock>, String>((ref, id) {
  final known = ref.watch(placesProvider).value?.site(id)?.rocks;
  if (known == null) return const [];
  final seen = ref.watch(placesSeenProvider).value;
  final mine = [
    for (final e in ref.watch(myEntriesProvider).value ?? const <Entry>[])
      if (e.draft.siteId == id && _counts(e, seen)) e,
  ];
  final gone = {
    for (final e in mine) ?e.draft.correctsId,
    for (final e in mine) ?e.draft.place?.rockId,
  };
  return [
    for (final r in known)
      if (!gone.contains(r.id)) r,
    for (final e in mine)
      if (e.draft.place
          case EntryPlace(rock: RockSide.begin, :final lineId?, :final toPk?)
          when !gone.contains(e.draft.id) &&
              known.every((r) => r.id != e.draft.id))
        OpenRock(e.draft.id, lineId, toPk, e.draft.capturedAt),
  ];
});

/// Where [step] goes on, with what this phone already said.
num nextOn(LineStep step, String lineId, List<EntryPlace> said) => said
    .where((p) => p.lineId == lineId && p.step == step.label)
    .fold(step.next, (far, p) => (p.toPk ?? 0) > far ? p.toPk! : far);

/// The steps of [piece] already finished, here or at the office.
Set<String> doneOn(Piece piece, List<EntryPlace> said) => {
  ...piece.done,
  for (final p in said)
    if (p.pieceId == piece.id) ?p.step,
};

/// The line and the step of the last work said on this site.
final lastLineProvider = Provider.family<EntryPlace?, String>((ref, siteId) {
  final site = ref.watch(placesProvider).value?.site(siteId);
  final mine = ref.watch(myEntriesProvider).value ?? const <Entry>[];
  for (final e in mine) {
    final place = e.draft.place;
    if (e.draft.kind != EntryKind.work || e.draft.siteId != siteId) continue;
    if (site?.line(place?.lineId)?.step(place?.step) != null) return place;
  }
  return null;
});

/// The last work said on this site, when it had no plan (T395).
final lastFreeProvider = Provider.family<EntryPlace?, String>((ref, siteId) {
  final mine = ref.watch(myEntriesProvider).value ?? const <Entry>[];
  final last = mine
      .where((e) => e.draft.kind == EntryKind.work && e.draft.siteId == siteId)
      .firstOrNull
      ?.draft
      .place;
  return last?.workKind == null ? null : last;
});

/// What to know at this place: 20 metres around on a line.
List<KnownThing> knownAt(List<KnownThing> all, EntryPlace place) => [
  for (final k in all)
    if (place.pieceId != null
        ? k.pieceId == place.pieceId
        : k.lineId == place.lineId && _near(k, place))
      k,
];

const _around = 20;

bool _near(KnownThing k, EntryPlace place) {
  final to = place.toPk;
  if (to == null) return true;
  return (k.from ?? 0) <= to + _around &&
      (k.to ?? k.from ?? 0) >= (place.fromPk ?? to) - _around;
}
