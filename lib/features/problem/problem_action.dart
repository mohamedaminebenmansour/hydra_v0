import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/session/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/tokens.dart';

/// Problème: becomes a « Problème chantier » at the office, with who must act.
final problemAction = EntryAction(
  kind: EntryKind.problem,
  path: '/problem',
  icon: Icons.warning_amber_rounded,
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
    final kind = kinds.where((k) => k.code == draft.category).firstOrNull;
    return Column(
      spacing: Hy.s3,
      children: [
        PickCard(
          label: words.problemKind,
          value: kind?.label,
          hint: kind == null ? words.choose : words.change,
          onTap: () async {
            final chosen = await pickOne(
              context,
              title: words.problemKind,
              searchLabel: words.search,
              choices: [for (final k in kinds) Choice(k.code, k.label)],
            );
            if (chosen != null) {
              change((d) => d.copyWith(category: () => chosen));
            }
          },
        ),
        SwitchCard(
          label: words.blocking,
          value: draft.blocking,
          onChanged: (v) => change((d) => d.copyWith(blocking: v)),
        ),
      ],
    );
  }
}
