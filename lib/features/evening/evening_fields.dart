import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/evening_answer.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/providers.dart';
import '../../core/form/entry_form.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/sync/evening.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'said_here.dart';

/// What the office holds today, else what this phone recorded, and it says
/// which of the two.
class EveningFields extends ConsumerWidget {
  const EveningFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final draft = ref
        .watch(entryFormProvider(EntryKind.day))
        .requireValue
        .draft;
    final asked = (siteId: draft.siteId, day: dayOf(draft.capturedAt));
    final answer = ref.watch(eveningProvider(asked));
    final office = answer.value;
    final mine = ref.watch(myEntriesProvider).value ?? const [];
    final said = office ?? saidHere(mine, asked.siteId, asked.day);
    final waiting = ref.watch(waitingProvider).value?.total ?? 0;
    Future<void> send() async {
      await ref.read(syncProvider.notifier).now(byPerson: true);
      if (context.mounted) ref.invalidate(eveningProvider(asked));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(
          words.dayOnly(draft.capturedAt.toLocal()),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (said.closed case final closed?)
          NoticeBar(
            tone: StatusTone.ok,
            text: words.eveningClosed(
              words.own(closed.by),
              words.hour(closed.at.toLocal()),
            ),
          )
        else if (office == null)
          NoticeBar(
            tone: StatusTone.wait,
            busy: answer.isLoading,
            text: answer.isLoading ? words.eveningAsking : words.eveningPhone,
          ),
        if (waiting > 0)
          NoticeBar(
            tone: StatusTone.wait,
            text: words.eveningStays(waiting),
            action: words.send,
            onAction: send,
          ),
        // While it is asked, nothing is said to be missing.
        if (office != null || !answer.isLoading)
          for (final gap in said.missing)
            // This phone already says its own photos above.
            if (gap != EveningGap.files || waiting == 0)
              _gap(context, words, gap),
        _Said(
          said: said,
          byOffice: office != null,
          asking: office == null && answer.isLoading,
        ),
      ],
    );
  }

  Widget _gap(BuildContext context, L10n words, EveningGap gap) {
    final (text, path) = switch (gap) {
      EveningGap.people => (words.eveningNoTeam, '/team'),
      EveningGap.machines => (words.eveningNoMachine, '/team'),
      EveningGap.work => (words.eveningNoWork, '/work'),
      EveningGap.files => (words.eveningNoFile, null),
    };
    return NoticeBar(
      tone: StatusTone.bad,
      text: text,
      action: path == null ? null : words.eveningSay,
      onAction: path == null ? null : () => context.push(path),
    );
  }
}

class _Said extends StatelessWidget {
  const _Said({
    required this.said,
    required this.byOffice,
    required this.asking,
  });

  final Evening said;
  final bool byOffice;

  /// Not known yet: « Pas dit » would be false.
  final bool asking;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final rows = [
      (Pic.team, words.team, _people(words, said.people)),
      if (said.machines != null || said.missing.contains(EveningGap.machines))
        (Pic.digger, words.machines, _people(words, said.machines)),
      for (final w in said.works)
        (
          Pic.work,
          w.what.isEmpty ? words.work : words.own(w.what),
          _quantity(words, w),
        ),
      (Pic.cam, words.eveningPhotos, words.number(said.photos)),
      (Pic.delivery, words.eveningDeliveries, words.number(said.deliveries)),
      (Pic.problem, words.eveningProblems, words.number(said.problems)),
      (Pic.need, words.eveningNeeds, words.number(said.needs)),
    ];
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s3,
        children: [
          if (byOffice)
            Text(
              words.eveningGot,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          for (final (pic, label, value) in rows)
            Row(
              spacing: Hy.s3,
              children: [
                Picture(pic, size: Hy.icon),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: Hy.s3,
                    children: [
                      Text(label),
                      Text(
                        value,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// Nobody said it: never a zero.
  String _people(L10n words, num? count) => switch (count) {
    final n? => words.number(n),
    null => asking ? '…' : words.eveningNobody,
  };

  static String _quantity(L10n words, EveningWork work) {
    final quantity = work.quantity;
    if (quantity == null) return '';
    final value = words.own([words.number(quantity), ?work.unit].join(' '));
    return work.exact ? value : words.eveningAbout(value);
  }
}
