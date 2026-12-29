import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/start_answer.dart';
import '../../core/entries/arrival_facts.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_form.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// « C'est arrivé » (T372): the order awaited here is proposed, then one
/// picture out of three. Nothing is compulsory: a truck never waits.
class ArrivalFields extends ConsumerWidget {
  const ArrivalFields({super.key});

  static final _form = entryFormProvider(EntryKind.delivery);

  /// More are read in a list.
  static const _pictures = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final draft = ref.watch(_form).requireValue.draft;
    final site = ref.watch(startProvider).value?.site(draft.siteId);
    final awaited = site?.awaited ?? const <Awaited>[];
    final arrival = draft.arrival;
    final order = awaited.where((o) => o.id == arrival.orderId).firstOrNull;
    final wrong = arrival.arrived != null && arrival.arrived != Arrived.all;
    void change(EntryDraft Function(EntryDraft) edit) =>
        ref.read(_form.notifier).change(edit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        if (awaited.isNotEmpty) _orders(context, words, awaited, order, change),
        if (order != null && order.lines.isNotEmpty)
          Text(
            words.arrivedAwaited(
              words.own(
                [for (final l in order.lines) _line(words, l)].join(', '),
              ),
            ),
          ),
        PicChoice<Arrived?>(
          choices: {
            Arrived.all: PicWord.good(Pic.allthere, words.deliveryAll),
            Arrived.missing: PicWord.bad(Pic.lack, words.deliveryMissing),
            Arrived.damaged: PicWord.bad(Pic.damaged, words.arrivedDamaged),
          },
          value: arrival.arrived,
          onChanged: (a) =>
              change((d) => d.copyWith(arrival: d.arrival.inState(a))),
        ),
        if (wrong) Text(words.arrivedSay),
        if (order == null)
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

  Widget _orders(
    BuildContext context,
    L10n words,
    List<Awaited> awaited,
    Awaited? order,
    void Function(EntryDraft Function(EntryDraft)) change,
  ) {
    void take(String? id) =>
        change((d) => d.copyWith(arrival: d.arrival.ofOrder(id)));
    if (awaited.length > 1 && awaited.length <= _pictures) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s3,
        children: [
          Text(words.arrivedOrder),
          PicChoice<String?>(
            columns: 2,
            choices: {
              for (final o in awaited)
                o.id: PicWord(Pic.delivery, words.own(o.name)),
            },
            value: order?.id,
            // Touched again, it is taken back.
            onChanged: (id) => take(id == order?.id ? null : id),
          ),
        ],
      );
    }
    return PickCard(
      pic: Pic.delivery,
      label: awaited.length == 1 ? words.arrivedOne : words.arrivedOrder,
      value: order == null ? null : words.own(order.name),
      hint: order == null ? words.choose : words.change,
      onTap: () async {
        final chosen = await pickOne<(String?,)>(
          context,
          title: words.arrivedOrder,
          searchLabel: words.search,
          choices: [
            for (final o in awaited)
              Choice(
                (o.id,),
                words.own(o.name),
                words.own(
                  [for (final l in o.lines) _line(words, l)].join(', '),
                ),
                Pic.delivery,
              ),
            Choice((null,), words.arrivedNoOrder, null, Pic.other),
          ],
        );
        if (chosen != null) take(chosen.$1);
      },
    );
  }

  /// « 60 ML Tuyau »: what is left to come, to compare with the truck.
  static String _line(L10n words, AwaitedLine l) =>
      [words.number(l.left), ?l.unit, l.item].join('\u00A0');
}
