import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models/places_answer.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../l10n/app_localizations.dart';
import '../l10n/languages.dart';
import '../session/providers.dart';
import '../ui/cards.dart';
import '../ui/pick_sheet.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';
import 'big_work.dart';
import 'entry_form.dart';
import 'here_card.dart';
import 'place_choice.dart';
import 'place_known.dart';
import 'place_seen.dart';
import 'place_steps.dart';
import 'rock_field.dart';
import 'rock_over.dart';

/// The place of the fact, if the person wants: a line and « jusqu'où », or a
/// piece of a structure. Hidden while the phone knows no place of this site.
class PlaceField extends ConsumerWidget {
  const PlaceField({required this.form, super.key});

  final EntryKind form;

  bool get _isWork => form == EntryKind.work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(entryFormProvider(form)).requireValue.draft;
    final site = ref.watch(placesProvider).value?.site(draft.siteId);
    final free = _isWork
        ? ref.watch(placesProvider).value?.bigWorks ??
              const <WorkKind, List<FreeStep>>{}
        : const <WorkKind, List<FreeStep>>{};
    if (site == null ||
        (site.isEmpty && free.isEmpty) ||
        (_isWork && !site.says)) {
      return const SizedBox.shrink();
    }
    final place = draft.place;
    final big = _isWork
        ? bigWork(ref, site, ref.watch(entryFormProvider(form)).requireValue)
        : null;
    final onPipe = big == null || big == WorkKind.pipe;
    final line = site.line(place?.lineId);
    final piece = site.piece(place?.pieceId);
    final choice = BigWorkChoice(
      site: site,
      value: big,
      onChoose: (kind) => _askWhere(context, ref, site, null, kind, free.keys),
    );
    if (place?.rock != null) return RockField(site: site);
    final rock = _isWork && onPipe;
    // The phone found the place: it is said first, another work comes after.
    final found = ref.watch(entryFormProvider(form)).requireValue.here;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        if (_isWork && !found) choice,
        if (_isWork && onPipe) HereCard(site: site),
        if (rock && place == null) RockField(site: site),
        if (place == null && _isWork && onPipe) _LikeLast(site: site),
        if (place == null && free.isNotEmpty)
          _LikeLastFree(siteId: site.id, big: big),
        _whereCard(context, ref, site, place, big, free.keys),
        if (line != null && _isWork) LineSteps(line: line, place: place!),
        if (line != null && _isWork)
          RockOver(site: site, line: line, place: place!),
        if (line != null && !_isWork) _metre(context, ref, line, place!),
        if (piece != null && _isWork) PieceSteps(piece: piece, place: place!),
        if (free[site.kindOf(place)] case final steps?
            when place?.workKind != null)
          FreeSteps(steps: steps, place: place!),
        if (place != null) PlaceKnown(site: site, place: place),
        const PlaceSeen(),
        if (rock && place != null) RockField(site: site),
        if (_isWork && found) choice,
      ],
    );
  }

  Widget _whereCard(
    BuildContext context,
    WidgetRef ref,
    SitePlaces site,
    EntryPlace? place,
    WorkKind? big,
    Iterable<WorkKind> free,
  ) {
    final words = L10n.of(context);
    return PickCard(
      pic: big != null
          ? words.big(big).pic
          : place?.pieceId == null
          ? Pic.layPipe
          : Pic.concrete,
      label: _isWork ? words.placeTitle : words.placeOfProblem,
      value: place == null ? null : words.own(place.name),
      hint: place == null ? words.placeChoose : words.change,
      onTap: () => _askWhere(context, ref, site, place, big, free),
    );
  }

  Future<void> _askWhere(
    BuildContext context,
    WidgetRef ref,
    SitePlaces site,
    EntryPlace? now,
    WorkKind? big,
    Iterable<WorkKind> free,
  ) async {
    final words = L10n.of(context);
    final chosen = await pickOne<EntryPlace>(
      context,
      title: words.placeChoose,
      searchLabel: words.search,
      choices: _choices(words, site, now, big, free),
    );
    if (chosen != null) _set(ref, chosen == _none ? null : chosen);
  }

  static const _none = EntryPlace(name: '');

  List<Choice<EntryPlace>> _choices(
    L10n words,
    SitePlaces site,
    EntryPlace? now,
    WorkKind? big,
    Iterable<WorkKind> free,
  ) => [
    if (now != null) Choice(_none, words.placeNone, null, Pic.no),
    for (final l in site.lines)
      if (big == null || big == WorkKind.pipe)
        Choice(
          _isWork ? EntryPlace(name: l.name, lineId: l.id) : _atWork(l),
          words.own(l.name),
          null,
          Pic.layPipe,
        ),
    for (final p in site.pieces)
      if (big == null || big == p.kind)
        Choice(
          EntryPlace(name: p.name, pieceId: p.id),
          words.own(p.name),
          null,
          Pic.concrete,
        ),
    if (_isWork)
      for (final w in site.works)
        if (big == null || big == w.kind)
          Choice(onWork(w), words.own(w.name), null, words.big(w.kind).pic),
    // Nothing waits for a plan (T395). A kind that the office
    // does not know here may be said too.
    for (final k in free)
      if (big == null || big == k || !site.kinds.contains(k))
        Choice(
          EntryPlace(name: words.big(k).word, workKind: k.code),
          words.big(k).word,
          words.workNoPlan,
          words.big(k).pic,
        ),
  ];

  /// A problem is most often where the work is.
  static EntryPlace _atWork(WorkLine line) {
    final at = line.steps
        .map((s) => s.next)
        .fold<num>(line.from, (far, n) => n > far ? n : far);
    return EntryPlace(name: line.name, lineId: line.id).between(at, at);
  }

  Widget _metre(
    BuildContext context,
    WidgetRef ref,
    WorkLine line,
    EntryPlace place,
  ) {
    final words = L10n.of(context);
    return PickCard(
      label: words.placeMetre,
      value: words.own(placeOn(line, place.toPk ?? line.from)),
      hint: words.change,
      onTap: () async {
        final pk = await pickOne<num>(
          context,
          title: words.placeMetre,
          searchLabel: words.search,
          choices: [
            for (final m in marksOf(line))
              Choice(m, words.own(placeOn(line, m))),
          ],
        );
        if (pk != null) _set(ref, place.between(pk, pk));
      },
    );
  }

  void _set(WidgetRef ref, EntryPlace? place) => ref
      .read(entryFormProvider(form).notifier)
      .change((d) => d.copyWith(place: () => place));
}

/// The work without a plan of the last time, with its step: one touch.
class _LikeLastFree extends ConsumerWidget {
  const _LikeLastFree({required this.siteId, required this.big});

  final String siteId;
  final WorkKind? big;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final last = ref.watch(lastFreeProvider(siteId));
    if (last == null || (big != null && big!.code != last.workKind)) {
      return const SizedBox.shrink();
    }
    return PickCard(
      pic: words.big(WorkKind.of(last.workKind)).pic,
      label: words.placeAgain,
      value: words.own('${last.name} · ${last.step}'),
      hint: words.choose,
      onTap: () => ref
          .read(entryFormProvider(EntryKind.work).notifier)
          .change((d) => d.copyWith(place: () => last)),
    );
  }
}

/// The line and the step of the last time: only « jusqu'où » is left to say.
class _LikeLast extends ConsumerWidget {
  const _LikeLast({required this.site});

  final SitePlaces site;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final last = ref.watch(lastLineProvider(site.id));
    final line = site.line(last?.lineId);
    if (last == null || line == null) return const SizedBox.shrink();
    return PickCard(
      pic: Pic.layPipe,
      label: words.placeAgain,
      value: words.own('${line.name} · ${last.step}'),
      hint: words.placeHowFar,
      onTap: () => askHowFar(
        context,
        ref,
        line,
        EntryPlace(name: line.name, lineId: line.id, step: last.step),
      ),
    );
  }
}
