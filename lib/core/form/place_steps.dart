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
import '../ui/status.dart';
import '../ui/tokens.dart';
import 'entry_form.dart';
import 'ground_field.dart';
import 'place_choice.dart';

final _form = entryFormProvider(EntryKind.work);

void _set(WidgetRef ref, EntryPlace place) =>
    ref.read(_form.notifier).change((d) => d.copyWith(place: () => place));

/// « Jusqu'où ? »: the work begins where it stopped, so one answer is enough.
Future<void> askHowFar(
  BuildContext context,
  WidgetRef ref,
  WorkLine line,
  EntryPlace place,
) async {
  final words = L10n.of(context);
  final step = line.step(place.step);
  if (step == null) return;
  final next = nextOn(step, line.id, ref.read(saidHereProvider));
  final choices = howFar(line, step, next);
  if (choices.isEmpty) return sayShort(context, words.placeFinished);
  final chosen = await pickOne<HowFar>(
    context,
    title: '${words.placeHowFar} ${words.placeFrom(_at(words, line, next))}',
    searchLabel: words.search,
    choices: [
      for (final c in choices)
        Choice(
          c,
          c.hole
              ? words.placeHole(
                  _at(words, line, c.from),
                  _at(words, line, c.to),
                )
              : _at(words, line, c.to),
          words.placeMetres((c.to - c.from).round()),
        ),
    ],
  );
  if (chosen != null) _set(ref, place.between(chosen.from, chosen.to));
}

String _at(L10n words, WorkLine line, num pk) => words.own(placeOn(line, pk));

/// Which step, then how far.
class LineSteps extends ConsumerWidget {
  const LineSteps({required this.line, required this.place, super.key});

  final WorkLine line;
  final EntryPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final form = ref.watch(_form).requireValue;
    final (photo, here) = (form.draft.photos.isNotEmpty, form.here);
    final step = line.step(place.step);
    final (from, to) = (place.fromPk, place.toPk);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(words.placeStep),
        PicChoice<String?>(
          choices: {
            for (final s in line.steps)
              s.label: PicWord(stepPic(s), words.own(s.label)),
          },
          value: place.step,
          onChanged: (s) {
            final next = place.onStep(s!);
            _set(ref, next);
            askHowFar(context, ref, line, next);
          },
        ),
        if (step != null)
          PickCard(
            label: words.placeHowFar,
            value: to == null ? null : _at(words, line, to),
            detail: from == null || to == null
                ? null
                : '${words.placeFrom(_at(words, line, from))} · '
                      '${words.placeMetres((to - from).round())}',
            hint: to == null ? words.choose : words.change,
            onTap: () => askHowFar(context, ref, line, place),
          ),
        if (here)
          Text(words.hereFound, style: Theme.of(context).textTheme.bodySmall),
        if ((step?.asksGround ?? false) && from != null && to != null)
          GroundField(place: place),
        if (step?.nature == 'COVER' && !photo)
          NoticeBar(text: words.placeCover, tone: StatusTone.wait),
      ],
    );
  }
}

/// The steps of a big work without a plan (T395): one touch, no metre.
class FreeSteps extends ConsumerWidget {
  const FreeSteps({required this.steps, required this.place, super.key});

  final List<FreeStep> steps;
  final EntryPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(words.placeStep),
        PicChoice<String?>(
          choices: {
            for (final s in steps)
              s.label: PicWord(
                Pic.named(s.picture, otherwise: Pic.work),
                words.own(s.label),
              ),
          },
          value: place.step,
          onChanged: (s) => _set(ref, place.onStep(s!)),
        ),
      ],
    );
  }
}

/// Each step has its own picture (T394). A server of before names none.
Pic stepPic(LineStep step) => Pic.named(
  step.picture,
  otherwise: switch (step.nature) {
    'PROOF' => Pic.test,
    'COVER' => Pic.backfill,
    _ => step.asksGround ? Pic.dig : Pic.work,
  },
);

/// The step finished on a piece; those already said are no longer proposed.
class PieceSteps extends ConsumerWidget {
  const PieceSteps({required this.piece, required this.place, super.key});

  final Piece piece;
  final EntryPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final done = doneOn(piece, ref.watch(saidHereProvider));
    final left = [...Piece.steps.where((s) => !done.contains(s))];
    if (left.isEmpty) {
      return NoticeBar(text: words.placePieceDone, tone: StatusTone.ok);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(words.placeFinishedWhat),
        PicChoice<String?>(
          choices: {for (final s in left) s: _said(words, s)},
          value: place.step,
          onChanged: (s) => _set(ref, place.onStep(s!)),
        ),
        if (place.step == 'POUR')
          for (final b in piece.beforePour)
            NoticeBar(
              text: b == 'BELOW' ? words.placeBelow : words.placeSteelPhoto,
              tone: StatusTone.wait,
            ),
      ],
    );
  }

  static PicWord _said(L10n words, String step) => switch (step) {
    'STEEL' => PicWord(Pic.mason, words.stepSteel),
    'FORM' => PicWord(Pic.plan, words.stepForm),
    'POUR' => PicWord(Pic.concrete, words.stepPour),
    _ => PicWord(Pic.yes, words.stepDone),
  };
}
