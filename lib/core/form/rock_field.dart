import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models/places_answer.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../l10n/app_localizations.dart';
import '../l10n/languages.dart';
import '../ui/cards.dart';
import '../ui/pic_choice.dart';
import '../ui/pick_sheet.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';
import 'entry_form.dart';
import 'place_choice.dart';
import 'place_here.dart';

final _form = entryFormProvider(EntryKind.work);

/// « Le rocher finit ici » touched on the home page: the camera first, then the
/// place is proposed.
final rockToEndProvider = NotifierProvider<RockToEnd, OpenRock?>(RockToEnd.new);

class RockToEnd extends Notifier<OpenRock?> {
  @override
  OpenRock? build() => null;

  void ask(OpenRock rock) => state = rock;

  /// Once: the next « Travail » is an ordinary one.
  OpenRock? take() {
    final asked = state;
    state = null;
    return asked;
  }
}

/// « entre P4 et P5, à 12 m de P4 »: as the office says it.
String rockSpot(L10n words, WorkLine line, num pk) {
  final points = [...line.points]..sort((a, b) => a.pk.compareTo(b.pk));
  final before = points.where((p) => p.pk <= pk + 0.5).lastOrNull;
  final after = points.where((p) => p.pk > pk + 0.5).firstOrNull;
  if (before == null) return words.placeMetres(pk.round());
  final metres = (pk - before.pk).round();
  final here = words.own(before.label);
  if (metres < 1) return words.rockAt(here);
  final far = words.placeMetres(metres);
  return after == null
      ? words.rockAfter(here, far)
      : words.rockBetween(here, words.own(after.label), far);
}

extension RockWords on L10n {
  String rock(RockSide side) => side == RockSide.begin ? rockBegins : rockEnds;
}

/// Where the rock begins, where it ends: one touch and one photo each (T398).
/// Hidden while the server does not know it, or when no trench is dug here.
class RockField extends ConsumerWidget {
  const RockField({required this.site, super.key});

  final SitePlaces site;

  static String? _trench(WorkLine line) =>
      line.steps.where((s) => s.asksGround).firstOrNull?.label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final lines = [...site.lines.where((l) => _trench(l) != null)];
    if (site.rocks == null || lines.isEmpty) return const SizedBox.shrink();
    final form = ref.watch(_form).requireValue;
    final place = form.draft.place;
    if (place?.rock != null) {
      final line = site.line(place!.lineId);
      return line == null
          ? const SizedBox.shrink()
          : _RockCard(line: line, place: place, onChange: _change);
    }
    final open = [
      for (final r in ref.watch(openRocksProvider(site.id)))
        if (place?.lineId == null || place!.lineId == r.lineId) r,
    ];
    _propose(context, ref, form);
    return SquareGrid(
      columns: 2,
      children: [
        PicTile(
          pic: Pic.rockBegin,
          label: words.rockBegins,
          size: Hy.picture,
          onTap: () => _begin(context, ref, lines),
        ),
        if (open.isNotEmpty)
          PicTile(
            pic: Pic.rockEnd,
            label: words.rockEnds,
            size: Hy.picture,
            onTap: () => _end(context, ref, open),
          ),
      ],
    );
  }

  /// Asked from the home page: said as soon as the phone knows where it is.
  void _propose(BuildContext context, WidgetRef ref, EntryForm form) {
    if (ref.watch(rockToEndProvider) == null) return;
    if (form.mayProposePlace &&
        form.draft.position == null &&
        form.position != PositionSearch.done) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final rock = ref.read(rockToEndProvider.notifier).take();
      // A « Travail » begun before keeps its place: the button is there.
      if (rock == null || !form.mayProposePlace) return;
      _say(ref, site.line(rock.lineId), RockSide.end, rock);
    });
  }

  Future<void> _begin(
    BuildContext context,
    WidgetRef ref,
    List<WorkLine> lines,
  ) async {
    final draft = ref.read(_form).requireValue.draft;
    final near = draft.position == null
        ? const <NearLine>[]
        : linesNear(lines, draft.position!);
    final line =
        site.line(draft.place?.lineId) ??
        (near.length == 1 ? near.single.line : null) ??
        (lines.length == 1 ? lines.single : null) ??
        await _which(context, lines);
    _say(ref, line, RockSide.begin);
  }

  Future<WorkLine?> _which(BuildContext context, List<WorkLine> lines) =>
      _pick(context, {for (final l in lines) l: L10n.of(context).own(l.name)});

  Future<void> _end(
    BuildContext context,
    WidgetRef ref,
    List<OpenRock> open,
  ) async {
    final words = L10n.of(context);
    final rock = open.length == 1
        ? open.single
        : await _pick(context, {
            for (final r in open)
              if (site.line(r.lineId) case final line?)
                r: '${words.own(line.name)}, ${rockSpot(words, line, r.pk)}',
          });
    if (rock != null) _say(ref, site.line(rock.lineId), RockSide.end, rock);
  }

  Future<T?> _pick<T>(BuildContext context, Map<T, String> all) {
    final words = L10n.of(context);
    return pickOne<T>(
      context,
      title: words.rockWhere,
      searchLabel: words.search,
      choices: [
        for (final MapEntry(:key, :value) in all.entries)
          Choice(key, value, null, Pic.layPipe),
      ],
    );
  }

  /// At the metre where the phone stands. Without a position, the person says
  /// the place: nothing is guessed.
  void _say(WidgetRef ref, WorkLine? line, RockSide side, [OpenRock? closes]) {
    if (line == null) return;
    final at = ref.read(_form).requireValue.draft.position;
    final near = at == null
        ? null
        : linesNear([line], at).where((n) => n.pk != closes?.pk).firstOrNull;
    _change(
      ref,
      EntryPlace(
        name: line.name,
        lineId: line.id,
        step: _trench(line),
        toPk: near?.pk,
        rock: side,
        rockId: closes?.id,
        found: near != null,
      ),
    );
  }

  static void _change(WidgetRef ref, EntryPlace? place) =>
      ref.read(_form.notifier).change((d) => d.copyWith(place: () => place));
}

class _RockCard extends ConsumerWidget {
  const _RockCard({
    required this.line,
    required this.place,
    required this.onChange,
  });

  final WorkLine line;
  final EntryPlace place;
  final void Function(WidgetRef ref, EntryPlace? place) onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final pk = place.toPk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        PickCard(
          pic: place.rock == RockSide.begin ? Pic.rockBegin : Pic.rockEnd,
          label: words.rock(place.rock!),
          value: pk == null
              ? null
              : '${words.own(line.name)}, ${rockSpot(words, line, pk)}',
          hint: pk == null ? words.rockWhere : words.change,
          onTap: () => _where(context, ref),
        ),
        if (place.found) Text(words.hereFound, style: small),
        if (pk != null)
          StepCard(
            pic: Pic.count,
            lessLabel: words.rockLess,
            moreLabel: words.rockMore,
            label: words.rockMetre,
            value: words.placeMetres(pk.round()),
            onLess: pk <= line.from
                ? null
                : () => onChange(ref, place.rockAt(pk - 1)),
            onMore: pk >= line.to
                ? null
                : () => onChange(ref, place.rockAt(pk + 1)),
          ),
        if (place.rock == RockSide.begin)
          Text(words.rockNoMetres, style: small),
        TextButton(
          onPressed: () => onChange(ref, null),
          child: Text(words.rockNot),
        ),
      ],
    );
  }

  /// The points and a mark every ten metres; then one metre more or less.
  Future<void> _where(BuildContext context, WidgetRef ref) async {
    final words = L10n.of(context);
    final pk = await pickOne<num>(
      context,
      title: words.rockWhere,
      searchLabel: words.search,
      choices: [
        for (final m in marksOf(line)) Choice(m, words.own(placeOn(line, m))),
      ],
    );
    if (pk != null) onChange(ref, place.rockAt(pk));
  }
}
