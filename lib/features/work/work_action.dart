import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/form/proposals.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/tokens.dart';

/// Travail: what was done, on which article, how much when it was measured.
final workAction = EntryAction(
  kind: EntryKind.work,
  path: '/work',
  icon: Icons.construction,
  tone: Tone.work,
  right: 'FIELD_CREATE',
  touches: 3,
  label: (words) => words.work,
  photoHint: (words) => words.hintWork,
  fields: const WorkFields(),
);

class WorkFields extends ConsumerWidget {
  const WorkFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = entryFormProvider(EntryKind.work);
    final draft = ref.watch(form).requireValue.draft;
    return Column(
      spacing: Hy.s3,
      children: [
        const ArticleField(form: EntryKind.work),
        NumberCard(
          key: ValueKey(draft.id),
          label: L10n.of(context).quantity,
          value: draft.quantity,
          unit: draft.unit,
          onChanged: (v) => ref
              .read(form.notifier)
              .change((d) => d.copyWith(quantity: () => v)),
        ),
      ],
    );
  }
}
