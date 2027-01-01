import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models/places_answer.dart';
import '../entries/entry.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../entries/providers.dart';
import '../l10n/app_localizations.dart';
import '../session/providers.dart';
import '../ui/pic_choice.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';
import 'entry_form.dart';
import 'place_choice.dart';
import 'place_here.dart';

/// The big works of a chantier (T393): what the person chooses first, so that
/// a step of a pipe is never shown on a reservoir.
extension BigWorks on SitePlaces {
  /// In the order of the squares. One = there is nothing to ask.
  List<WorkKind> get kinds => [
    for (final k in WorkKind.values)
      if (k == WorkKind.pipe && lines.isNotEmpty ||
          pieces.any((p) => p.kind == k) ||
          works.any((w) => w.kind == k))
        k,
  ];

  WorkKind? kindOf(EntryPlace? place) => place == null
      ? null
      : place.workKind != null
      ? WorkKind.of(place.workKind)
      : place.lineId != null
      ? WorkKind.pipe
      : piece(place.pieceId)?.kind;
}

/// The big work of the last time on this site.
final lastKindProvider = Provider.family<WorkKind?, String>((ref, siteId) {
  final site = ref.watch(placesProvider).value?.site(siteId);
  for (final e in ref.watch(myEntriesProvider).value ?? const <Entry>[]) {
    if (e.draft.kind != EntryKind.work || e.draft.siteId != siteId) continue;
    if (site?.kindOf(e.draft.place) case final kind?) return kind;
  }
  return null;
});

/// The one touched, else the one of the place, of the last time, or the pipe
/// where the person stands. Null: nothing says it.
WorkKind? bigWork(WidgetRef ref, SitePlaces site, EntryForm form) {
  final kinds = site.kinds;
  if (kinds.length == 1) return kinds.single;
  final near = form.draft.position;
  return site.kindOf(form.draft.place) ??
      form.big ??
      ref.watch(lastKindProvider(site.id)) ??
      (near != null && linesNear(site.lines, near).isNotEmpty
          ? WorkKind.pipe
          : null);
}

/// « Conduite », « Réservoir », « Station », « Autre ouvrage »: shown only
/// when the chantier has several.
class BigWorkChoice extends ConsumerWidget {
  const BigWorkChoice({
    required this.site,
    required this.value,
    required this.onChoose,
    super.key,
  });

  final SitePlaces site;
  final WorkKind? value;

  /// Several places of this kind: the page asks which one.
  final void Function(WorkKind kind) onChoose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final kinds = site.kinds;
    if (kinds.length < 2) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(words.bigWork),
        PicChoice<WorkKind?>(
          columns: kinds.length == 2 ? 2 : 3,
          choices: {for (final k in kinds) k: words.big(k)},
          value: value,
          onChanged: (k) => _take(ref, k!),
        ),
      ],
    );
  }

  /// One place of this kind: it is that one, the step comes next.
  void _take(WidgetRef ref, WorkKind kind) {
    final form = ref.read(entryFormProvider(EntryKind.work).notifier);
    final here = ref.read(entryFormProvider(EntryKind.work)).requireValue;
    if (site.kindOf(here.draft.place) == kind) return;
    form.chooseBig(kind, _only(ref, kind, here));
    if (ref.read(entryFormProvider(EntryKind.work)).requireValue.draft.place ==
        null) {
      onChoose(kind);
    }
  }

  EntryPlace? _only(WidgetRef ref, WorkKind kind, EntryForm form) {
    final works = [...site.works.where((w) => w.kind == kind)];
    if (kind != WorkKind.pipe || site.lines.isEmpty) {
      final pieces = [...site.pieces.where((p) => p.kind == kind)];
      return pieces.length + works.length != 1
          ? null
          : works.isEmpty
          ? EntryPlace(name: pieces.single.name, pieceId: pieces.single.id)
          : onWork(works.single);
    }
    final at = form.draft.position;
    final near = at == null ? const <NearLine>[] : linesNear(site.lines, at);
    if (near.length == 1) {
      final found = upToHere(
        near.single,
        ref.read(lastStepsProvider),
        ref.read(saidHereProvider),
      );
      if (found != null) return found;
    }
    final line = near.length == 1
        ? near.single.line
        : site.lines.length == 1
        ? site.lines.single
        : null;
    return line == null ? null : EntryPlace(name: line.name, lineId: line.id);
  }
}

/// A work of the chantier, without a plan (T395).
EntryPlace onWork(FreeWork work) =>
    EntryPlace(name: work.name, workKind: work.kind.code, ouvrageId: work.id);

extension BigWords on L10n {
  PicWord big(WorkKind kind) => switch (kind) {
    WorkKind.pipe => PicWord(Pic.layPipe, bigPipe),
    WorkKind.tank => PicWord(Pic.tank, bigTank),
    WorkKind.station => PicWord(Pic.pump, bigStation),
    WorkKind.other => PicWord(Pic.other, bigOther),
  };
}
