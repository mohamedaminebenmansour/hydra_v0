import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/start_answer.dart';
import '../../core/capture/providers.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/need_facts.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/form/looks.dart';
import '../../core/form/proposals.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Il me faut: the request that exists (« Besoins »), from the phone. Its
/// progress is in « Mes envois ».
final needAction = EntryAction(
  kind: EntryKind.need,
  path: '/need',
  pic: Pic.need,
  tone: Tone.team,
  right: 'FIELD_CREATE',
  touches: 5,
  camera: false,
  squares: true,
  onHome: false,
  label: (words) => words.need,
  nothingYet: (words) => words.needNothing,
  fields: const NeedFields(EntryKind.need),
);

/// J'ai pris: nobody decides, the storekeeper writes the exit.
final tookAction = EntryAction(
  kind: EntryKind.took,
  path: '/took',
  pic: Pic.took,
  tone: Tone.paper,
  right: 'FIELD_CREATE',
  touches: 5,
  camera: false,
  squares: true,
  onHome: false,
  label: (words) => words.needTook,
  nothingYet: (words) => words.needTookNothing,
  fields: const NeedFields(EntryKind.took),
);

/// One picture, a number. The things asked here most often come first.
class NeedFields extends ConsumerWidget {
  const NeedFields(this.kind, {super.key});

  final EntryKind kind;

  static const _pictures = 5;

  void _set(WidgetRef ref, NeedFacts need, {String? unit}) => ref
      .read(entryFormProvider(kind).notifier)
      .change((d) => d.copyWith(need: () => need, unit: () => unit ?? d.unit));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final draft = ref.watch(entryFormProvider(kind)).requireValue.draft;
    final start = ref.watch(startProvider).value;
    final need = draft.need;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(words.needWhat),
        _pictureGrid(context, ref, words, start, draft),
        if (need?.kind == NeedKind.machine || need?.kind == NeedKind.people)
          _which(context, ref, words, start, need!),
        if (need?.kind == NeedKind.other) Text(words.needOtherSay),
        if (need != null && need.kind != NeedKind.other)
          NumberField(
            form: kind,
            label: words.needHowMany,
            unit: need.kind == NeedKind.material ? draft.unit : null,
            value: (d) => d.quantity,
            onChanged: (d, v) => d.copyWith(quantity: () => v),
          ),
        if (need != null && kind == EntryKind.need)
          _When(need: need, onChanged: (n) => _set(ref, n)),
      ],
    );
  }

  Widget _pictureGrid(
    BuildContext context,
    WidgetRef ref,
    L10n words,
    StartAnswer? start,
    EntryDraft draft,
  ) {
    final need = draft.need;
    final things = start?.things ?? const <Thing>[];
    final shown = _shown(things, start?.site(draft.siteId)?.usual, draft);
    final next = need ?? const NeedFacts(kind: NeedKind.other);
    void other(NeedKind k) => _set(ref, next.of(k), unit: '');
    return SquareGrid(
      children: [
        for (final t in shown)
          PicTile(
            pic: Pic.named(t.picture, otherwise: Pic.missing),
            label: words.own(t.name),
            chosen: need?.itemId == t.id,
            onTap: () => _take(ref, next, t),
          ),
        if (things.length > shown.length)
          PicTile(
            pic: Pic.count,
            label: words.needMore,
            onTap: () async {
              final chosen = await pickOne(
                context,
                title: words.needMore,
                searchLabel: words.search,
                choices: [
                  for (final t in things)
                    Choice(
                      t,
                      words.own(t.name),
                      t.unit,
                      Pic.named(t.picture, otherwise: Pic.missing),
                    ),
                ],
              );
              if (chosen != null) _take(ref, next, chosen);
            },
          ),
        if (kind == EntryKind.need) ...[
          PicTile(
            pic: Pic.digger,
            label: words.needMachine,
            chosen: need?.kind == NeedKind.machine,
            onTap: () => other(NeedKind.machine),
          ),
          PicTile(
            pic: Pic.labour,
            label: words.needPeople,
            chosen: need?.kind == NeedKind.people,
            onTap: () => other(NeedKind.people),
          ),
        ],
        PicTile(
          pic: Pic.other,
          label: words.needOther,
          chosen: need?.kind == NeedKind.other,
          onTap: () => other(NeedKind.other),
        ),
      ],
    );
  }

  void _take(WidgetRef ref, NeedFacts next, Thing t) => _set(
    ref,
    next.of(NeedKind.material, itemId: t.id, words: t.name),
    unit: t.unit ?? '',
  );

  /// Those asked here most often, else the first of the list; the one chosen in
  /// the list is always seen.
  static List<Thing> _shown(
    List<Thing> things,
    List<String>? usual,
    EntryDraft draft,
  ) {
    final need = draft.need;
    final byId = {for (final t in things) t.id: t};
    final often = [for (final id in usual ?? const <String>[]) ?byId[id]];
    final first = [...(often.isEmpty ? things : often).take(_pictures)];
    // A warning names a material that this list may not have yet (T385).
    final chosen =
        byId[need?.itemId] ??
        switch (need) {
          NeedFacts(itemId: final id?, words: final name?) => Thing(
            id: id,
            name: name,
            unit: draft.unit,
          ),
          _ => null,
        };
    return [...first, if (chosen != null && !first.contains(chosen)) chosen];
  }

  Widget _which(
    BuildContext context,
    WidgetRef ref,
    L10n words,
    StartAnswer? start,
    NeedFacts need,
  ) {
    final people = need.kind == NeedKind.people;
    final names = people
        ? start?.trades ?? const <String>[]
        : start?.machines ?? const <String>[];
    String said(String n) => people ? words.tradeName(start, n) : words.own(n);
    return PickCard(
      label: words.needWhich,
      value: need.words == null ? null : said(need.words!),
      hint: need.words == null ? words.choose : words.change,
      onTap: () async {
        final chosen = await pickOne<String>(
          context,
          title: words.needWhich,
          searchLabel: words.search,
          create: (typed) => Choice(typed, words.teamNew(typed)),
          choices: [
            for (final n in names)
              Choice(
                n,
                said(n),
                null,
                people ? tradePic(start, n) : Pic.digger,
              ),
          ],
        );
        if (chosen != null) _set(ref, need.of(need.kind, words: chosen));
      },
    );
  }
}

/// For which day, and « urgent ». Nothing said = as soon as possible.
class _When extends ConsumerWidget {
  const _When({required this.need, required this.onChanged});

  final NeedFacts need;
  final ValueChanged<NeedFacts> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final now = ref.watch(clockProvider)();
    String day(int later) => DateTime(
      now.year,
      now.month,
      now.day + later,
    ).toIso8601String().substring(0, 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(words.needWhen),
        ChoiceRow<String?>(
          choices: {
            day(0): words.needToday,
            day(1): words.needTomorrow,
            day(7): words.needWeek,
          },
          value: need.neededOn,
          // Touched again, it is taken back.
          onChanged: (d) => onChanged(
            need.when(
              neededOn: d == need.neededOn ? null : d,
              urgent: need.urgent,
            ),
          ),
        ),
        SwitchCard(
          pic: Pic.clock,
          label: words.needUrgent,
          value: need.urgent,
          onChanged: (v) =>
              onChanged(need.when(neededOn: need.neededOn, urgent: v)),
        ),
      ],
    );
  }
}
