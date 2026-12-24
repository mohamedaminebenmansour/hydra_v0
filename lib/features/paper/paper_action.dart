import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/form/proposals.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Papier: a ticket paid with the cash of the site, or a paper for the office.
/// An invoice is never a payment by itself (LINKS.md §3).
final paperAction = EntryAction(
  kind: EntryKind.cash,
  path: '/paper',
  pic: Pic.paper,
  tone: Tone.paper,
  right: 'FIELD_CREATE',
  touches: 4,
  label: (words) => words.paper,
  photoHint: (words) => words.hintPaper,
  fields: const PaperFields(),
);

enum _Paper {
  ticket(EntryKind.cash, null),
  invoice(EntryKind.paper, 'INVOICE'),
  deliveryNote(EntryKind.paper, 'DELIVERY');

  const _Paper(this.kind, this.word);
  final EntryKind kind;
  final String? word;

  static _Paper of(EntryDraft d) => d.kind == EntryKind.cash
      ? ticket
      : values.firstWhere((p) => p.word == d.paperKind, orElse: () => invoice);
}

class PaperFields extends ConsumerWidget {
  const PaperFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final form = entryFormProvider(EntryKind.cash);
    final draft = ref.watch(form).requireValue.draft;
    final change = ref.read(form.notifier).change;
    return Column(
      spacing: Hy.s3,
      children: [
        PicChoice<_Paper>(
          choices: {
            _Paper.ticket: PicWord(Pic.receipt, words.ticket),
            _Paper.invoice: PicWord(Pic.invoice, words.invoice),
            _Paper.deliveryNote: PicWord(Pic.bl, words.deliveryNote),
          },
          value: _Paper.of(draft),
          onChanged: (paper) => change(
            (d) => d.copyWith(kind: paper.kind, paperKind: () => paper.word),
          ),
        ),
        NumberField(
          form: EntryKind.cash,
          label: words.amount,
          unit: words.currency,
          value: (d) => d.amount,
          onChanged: (d, v) => d.copyWith(amount: () => v),
        ),
        WordsCard(
          key: ValueKey('supplier-${draft.id}'),
          label: words.supplier,
          value: draft.partyName,
          onChanged: (v) => change((d) => d.copyWith(partyName: () => v)),
        ),
      ],
    );
  }
}
