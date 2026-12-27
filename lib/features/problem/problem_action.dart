import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/places_answer.dart';
import '../../core/api/models/start_answer.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/form/place_field.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Problème: becomes a « Problème chantier » at the office, with who must act.
final problemAction = EntryAction(
  kind: EntryKind.problem,
  path: '/problem',
  pic: Pic.problem,
  tone: Tone.problem,
  right: 'TICKET_WRITE',
  touches: 3,
  label: (words) => words.problem,
  photoHint: (words) => words.hintProblem,
  fields: const ProblemFields(),
);

class ProblemFields extends ConsumerWidget {
  const ProblemFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final form = entryFormProvider(EntryKind.problem);
    final draft = ref.watch(form).requireValue.draft;
    final change = ref.read(form.notifier).change;
    final kinds = ref.watch(startProvider).value?.problems ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s3,
      children: [
        SwitchCard(
          pic: Pic.stop,
          label: words.blocking,
          value: draft.blocking,
          onChanged: (v) => change((d) => d.copyWith(blocking: v)),
        ),
        Text(words.problemKind),
        PicChoice<String?>(
          choices: {for (final k in kinds) k.code: _said(words, k)},
          value: draft.category,
          onChanged: (code) => change((d) => d.copyWith(category: () => code)),
        ),
        for (final s in _solved(ref, draft, kinds))
          HyCard(
            color: Hy.okSoft,
            child: Text(
              words.placeSolved(words.own(s.where), words.own(s.solution!)),
            ),
          ),
        const PlaceField(form: EntryKind.problem),
      ],
    );
  }

  /// « Déjà vu »: how the same kind was solved here, two at most.
  static Iterable<Solved> _solved(
    WidgetRef ref,
    EntryDraft draft,
    List<ProblemKind> kinds,
  ) {
    final site = ref.watch(placesProvider).value?.site(draft.siteId);
    final kind = kinds.where((k) => k.code == draft.category).firstOrNull;
    return (site?.solved ?? const <Solved>[])
        .where((s) => s.kind == kind?.label && s.solution != null)
        .take(2);
  }

  /// The kinds of HYDRA in the language of the phone. A kind that this version
  /// does not know keeps the words of the office.
  static PicWord _said(L10n words, ProblemKind kind) => switch (kind.code) {
    'MATERIEL_MANQUANT' => PicWord(Pic.missing, words.problemMaterial),
    'PANNE_ENGIN' => PicWord(Pic.broken, words.problemMachine),
    'EQUIPE_ABSENTE' => PicWord(Pic.absent, words.problemTeam),
    'METEO' => PicWord(Pic.rain, words.problemWeather),
    'ACCES_TERRAIN' => PicWord(Pic.access, words.problemAccess),
    'ERREUR_PLAN' => PicWord(Pic.plan, words.problemPlan),
    'AUTRE' => PicWord(Pic.other, words.problemOther),
    _ => PicWord(Pic.other, words.own(kind.label)),
  };
}
