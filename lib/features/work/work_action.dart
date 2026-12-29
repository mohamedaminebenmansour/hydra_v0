import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/form/place_field.dart';
import '../../core/form/proposals.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Travail: what was done, on which article, how much when it was measured.
final workAction = EntryAction(
  kind: EntryKind.work,
  path: '/work',
  pic: Pic.work,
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
    final draft = ref
        .watch(entryFormProvider(EntryKind.work))
        .requireValue
        .draft;
    return Column(
      spacing: Hy.s3,
      children: [
        const PlaceField(form: EntryKind.work),
        // Where the rock begins or ends is a place, never a quantity (T398).
        if (draft.place?.rock == null) ...[
          const ArticleField(form: EntryKind.work),
          NumberField(
            form: EntryKind.work,
            label: L10n.of(context).quantity,
            unit: draft.unit,
            value: (d) => d.quantity,
            onChanged: (d, v) => d.copyWith(quantity: () => v),
          ),
        ],
      ],
    );
  }
}
