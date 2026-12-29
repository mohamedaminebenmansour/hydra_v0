import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/session/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';
import 'arrival_fields.dart';

/// Livraison: the material or its paper, and what is missing.
final deliveryAction = EntryAction(
  kind: EntryKind.delivery,
  path: '/delivery',
  pic: Pic.delivery,
  tone: Tone.delivery,
  right: 'FIELD_CREATE',
  touches: 3,
  label: (words) => words.delivery,
  photoHint: (words) => words.hintDelivery,
  fields: const DeliveryFields(),
);

class DeliveryFields extends ConsumerWidget {
  const DeliveryFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A server of before does not read which order, nor « Abîmé ».
    if (ref.watch(startProvider).value?.things != null) {
      return const ArrivalFields();
    }
    final words = L10n.of(context);
    final form = entryFormProvider(EntryKind.delivery);
    final draft = ref.watch(form).requireValue.draft;
    final change = ref.read(form.notifier).change;
    return Column(
      spacing: Hy.s3,
      children: [
        PicChoice<bool>(
          columns: 2,
          choices: {
            false: PicWord.good(Pic.allthere, words.deliveryAll),
            true: PicWord.bad(Pic.lack, words.deliveryMissing),
          },
          value: draft.missing != null,
          onChanged: (value) =>
              change((d) => d.copyWith(missing: () => value ? '' : null)),
        ),
        if (draft.missing case final missing?)
          WordsCard(
            key: ValueKey('missing-${draft.id}'),
            label: words.deliveryWhat,
            value: missing,
            onChanged: (v) => change((d) => d.copyWith(missing: () => v ?? '')),
          ),
        WordsCard(
          key: ValueKey('supplier-${draft.id}'),
          label: words.supplier,
          value: draft.partyName,
          onChanged: (v) => change((d) => d.copyWith(partyName: () => v)),
        ),
        WordsCard(
          key: ValueKey('ref-${draft.id}'),
          label: words.deliveryRef,
          value: draft.paperRef,
          onChanged: (v) => change((d) => d.copyWith(paperRef: () => v)),
        ),
      ],
    );
  }
}
