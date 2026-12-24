import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/form/proposals.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Demander de l'argent: opens from « Mon argent », not from the home page. It
/// moves no money: the office sends a transfer, or refuses with a reason.
final askMoneyAction = EntryAction(
  kind: EntryKind.money,
  path: '/ask-money',
  pic: Pic.money,
  tone: Tone.paper,
  right: 'FIELD_CREATE',
  touches: 4,
  camera: false,
  position: false,
  onHome: false,
  after: '/money',
  label: (words) => words.askMoney,
  nothingYet: (words) => words.askMoneyAmount,
  fields: const AskMoneyFields(),
);

/// The box whose « Demander » was touched.
final askedBoxProvider = NotifierProvider<AskedBox, String?>(AskedBox.new);

class AskedBox extends Notifier<String?> {
  @override
  String? build() => null;

  void choose(String boxId) => state = boxId;
}

class AskMoneyFields extends ConsumerWidget {
  const AskMoneyFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final form = entryFormProvider(EntryKind.money);
    final draft = ref.watch(form).requireValue.draft;
    final change = ref.read(form.notifier).change;
    final boxes = ref.watch(moneyProvider).value?.boxes ?? const [];
    final id = draft.boxId ?? ref.watch(askedBoxProvider);
    final box = boxes.where((b) => b.id == id).firstOrNull ?? boxes.firstOrNull;
    return Column(
      spacing: Hy.s3,
      children: [
        if (boxes.length > 1)
          PickCard(
            label: words.box,
            value: box == null ? null : words.own(box.name),
            hint: words.change,
            onTap: () async {
              final chosen = await pickOne(
                context,
                title: words.box,
                searchLabel: words.search,
                choices: [
                  for (final b in boxes) Choice(b.id, words.own(b.name)),
                ],
              );
              if (chosen != null) {
                change((d) => d.copyWith(boxId: () => chosen));
              }
            },
          ),
        NumberField(
          form: EntryKind.money,
          label: words.amount,
          unit: words.currency,
          value: (d) => d.amount,
          onChanged: (d, v) =>
              d.copyWith(amount: () => v, boxId: () => d.boxId ?? box?.id),
        ),
      ],
    );
  }
}
