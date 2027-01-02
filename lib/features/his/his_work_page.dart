import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/his_work.dart';
import '../../core/form/behind_lock.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'his_disagree.dart';
import 'his_work_words.dart';

/// Null before the first reading, or with a server that has no such page.
final hisWorkProvider = StreamProvider<List<HisWork>?>(
  (ref) => ref.watch(keptAnswersProvider)?.watchHisWork() ?? Stream.value(null),
);

/// « Mon travail, mon argent » of one contract (T383): behind the lock.
class HisWorkPage extends ConsumerWidget {
  const HisWorkPage({required this.contractId, super.key});

  final String contractId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final ended = ref.watch(sessionProvider)?.ended ?? false;
    final work = (ref.watch(hisWorkProvider).value ?? const <HisWork>[])
        .where((w) => w.id == contractId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(work == null ? '' : words.own(work.site))),
      body: SafeArea(
        child: ended
            ? EmptyState(text: words.hisEnded, pic: Pic.money)
            : work == null
            ? EmptyState(text: words.hisNoContract, pic: Pic.money)
            : BehindLock(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.read(syncProvider.notifier).now(byPerson: true),
                  child: _Work(work: work),
                ),
              ),
      ),
    );
  }
}

class _Work extends StatelessWidget {
  const _Work({required this.work});

  final HisWork work;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return ListView(
      padding: const EdgeInsets.all(Hy.s4),
      children: [
        _Left(work: work),
        const SizedBox(height: Hy.s3),
        NoticeBar(
          tone: work.nextHolder == 'HIM' ? StatusTone.ok : StatusTone.wait,
          text:
              '${words.hisNextSaid(work.nextCode)}\n'
              '${words.hisHolder(work.nextHolder)}',
        ),
        _Title(words.hisWork),
        if (work.works.isEmpty) Text(words.hisNoWork),
        for (final line in work.works) _LineCard(line: line),
        if (work.rock case final rock?) _RockCard(rock: rock),
        _Title(words.hisAccount),
        for (final row in work.rows)
          _Row(
            label: words.hisRow(row.code, pricesHt: work.pricesHt),
            amount: words.exactMoney(row.sign < 0 ? -row.amount : row.amount),
            strong: row.sign == 0,
          ),
        if (work.papers.isNotEmpty) _Title(words.hisPapers),
        for (final paper in work.papers)
          _Row(
            label: words.hisPaper('${paper.number}', words.dayOnly(paper.day)),
            detail: switch (paper.state) {
              'CHECKING' => words.hisPaperChecking,
              'BEFORE' => words.hisPaperBefore,
              _ => null,
            },
            amount: paper.amount == null
                ? null
                : words.exactMoney(paper.amount!),
            below: _no(
              HisSide.paper,
              paper.state == 'VALIDATED' ? paper.id : null,
              paper.said,
            ),
          ),
        if (work.taken.isNotEmpty) _Title(words.hisTaken),
        for (final taken in work.taken) _taken(words, taken),
        _Title(words.hisPaid),
        if (work.paid.isEmpty) Text(words.hisPaidNothing),
        for (final paid in work.paid)
          _Row(
            label: words.dayOnly(paid.day),
            detail: [
              ?words.hisPaidSaid(paid.state),
              if (paid.how case final how?) words.own(how),
              if ((paid.withheld, paid.received) case (
                final kept?,
                final received?,
              ))
                words.hisWithheld(
                  words.exactMoney(kept),
                  words.exactMoney(received),
                ),
            ].join(' · '),
            amount: words.exactMoney(paid.amount),
            below: _no(
              HisSide.paid,
              paid.state == 'PAID' ? paid.id : null,
              paid.said,
            ),
          ),
        const SizedBox(height: Hy.s5),
        Text(words.hisWrong, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  /// Nothing under a line that he cannot contest.
  Widget? _no(HisSide side, String? id, HisNo? said, {bool counted = true}) =>
      id == null && said == null
      ? null
      : HisDisagree(
          key: ValueKey('${side.code} $id'),
          contractId: work.id,
          side: side,
          lineId: id ?? '',
          said: said,
          counted: counted,
        );

  Widget _taken(L10n words, HisTaken taken) => _Row(
    label: words.hisTakenSaid(taken),
    below: _no(HisSide.taken, taken.id, taken.said, counted: taken.counted),
    detail: [
      // Paid for him: for what, never to whom.
      if (taken.kind == 'PAYMENT' && taken.what != null) words.own(taken.what!),
      if (taken.day case final day?) words.dayOnly(day),
      if (taken.quantity case final q?) words.measured(q, taken.unit),
    ].join(' · '),
    amount: words.exactMoney(taken.amount),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Hy.s5, bottom: Hy.s2),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// The one figure he opens the page for.
class _Left extends StatelessWidget {
  const _Left({required this.work});

  final HisWork work;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final ahead = work.left < 0;
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (work.title case final title?)
            Text(
              words.own(title),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          Text(ahead ? words.hisAhead : words.hisLeft),
          Text(
            words.exactMoney(work.left.abs()),
            style: const TextStyle(
              fontSize: Hy.number,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.line});

  final HisLine line;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final done = words.measured(line.done, line.unit);
    return Padding(
      padding: const EdgeInsets.only(bottom: Hy.s2),
      child: HyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Hy.s1,
          children: [
            Text(words.own(line.designation), style: text.titleMedium),
            Text(
              line.planned == null
                  ? words.hisDone(done)
                  : words.hisDoneOf(
                      done,
                      words.measured(line.planned!, line.unit),
                    ),
            ),
            if (line.accepted case final accepted?)
              StatusChip(
                tone: StatusTone.wait,
                label: words.hisAccepted(words.measured(accepted, line.unit)),
              ),
            if (line.price case final price?)
              Text(
                words.hisAmount(
                  words.exactMoney(price),
                  words.exactMoney(line.amount),
                ),
                style: text.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

class _RockCard extends StatelessWidget {
  const _RockCard({required this.rock});

  final HisRock rock;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    String metres(num m) => words.measured(m, 'm');
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Hy.s2,
        children: [
          Text(words.hisRock, style: Theme.of(context).textTheme.titleMedium),
          if (rock.accepted > 0)
            StatusChip(
              tone: StatusTone.ok,
              label: words.hisRockYes(metres(rock.accepted)),
            ),
          if (rock.waiting > 0)
            StatusChip(
              tone: StatusTone.wait,
              label: words.hisRockWait(metres(rock.waiting)),
            ),
          if (rock.refused > 0)
            StatusChip(
              tone: StatusTone.bad,
              label: words.hisRockNo(metres(rock.refused)),
            ),
          if (!rock.priced) Text(words.hisRockNoPrice),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.amount,
    this.detail,
    this.strong = false,
    this.below,
  });

  final Widget? below;
  final String label;
  final String? detail;
  final String? amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? const TextStyle(fontWeight: FontWeight.w700) : null;
    final row = MergeSemantics(
      child: Row(
        spacing: Hy.s3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: style),
                if (detail case final said? when said.isNotEmpty)
                  Text(said, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (amount case final said?) Text(said, style: style),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Hy.s2),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Hy.line)),
      ),
      child: below == null
          ? row
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [row, below!],
            ),
    );
  }
}
