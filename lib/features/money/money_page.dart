import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/money_answer.dart';
import '../../core/entries/entry.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_state.dart';
import '../../core/entries/providers.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/phone_lock.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/status.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';
import 'ask_money_action.dart';

/// Mon argent: behind the lock of the phone, closed again when the app leaves
/// the screen.
class MoneyPage extends ConsumerStatefulWidget {
  const MoneyPage({super.key});

  @override
  ConsumerState<MoneyPage> createState() => _MoneyPageState();
}

class _MoneyPageState extends ConsumerState<MoneyPage> {
  late final AppLifecycleListener _life;
  bool _open = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    // The window of the lock itself also hides the app: it closes nothing.
    _life = AppLifecycleListener(
      onHide: () {
        if (!_asking && mounted) setState(() => _open = false);
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_unlock()));
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    if (_asking || !mounted) return;
    _asking = true;
    final reason = L10n.of(context).moneyLock;
    final open = await ref.read(phoneLockProvider).open(reason);
    _asking = false;
    if (mounted) setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return Scaffold(
      appBar: AppBar(
        title: PicTitle(pic: Pic.money, label: words.tabMoney),
      ),
      body: _open ? const _Boxes() : _Locked(onOpen: _unlock),
    );
  }
}

class _Locked extends StatelessWidget {
  const _Locked({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return Column(
      children: [
        Expanded(
          child: EmptyState(icon: Icons.lock_outline, text: words.moneyLock),
        ),
        Padding(
          padding: const EdgeInsets.all(Hy.s4),
          child: MainButton(
            label: words.see,
            icon: Icons.lock_open,
            onPressed: onOpen,
          ),
        ),
      ],
    );
  }
}

class _Boxes extends ConsumerWidget {
  const _Boxes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boxes = ref.watch(moneyProvider).value?.boxes ?? const [];
    final seen = ref.watch(moneySeenProvider).value;
    final words = L10n.of(context);
    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider.notifier).now(byPerson: true),
      child: ListView(
        padding: const EdgeInsets.all(Hy.s4),
        children: [
          for (final box in boxes) ...[
            _BoxCard(box: box),
            for (final line in box.lines) _LineRow(line: line),
            const SizedBox(height: Hy.s5),
          ],
          if (seen != null)
            Text(
              words.moneySeen(words.dayAndHour(seen.toLocal())),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _BoxCard extends ConsumerWidget {
  const _BoxCard({required this.box});

  final BoxMoney box;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final asked = (ref.watch(myEntriesProvider).value ?? const <Entry>[])
        .where((e) => e.draft.boxId == box.id && _waits(e))
        .firstOrNull;
    final waiting = box.waiting ?? 0;
    final toReceive = box.toReceive ?? 0;
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Hy.s2,
        children: [
          Text(words.own(box.name), style: text.bodySmall),
          if (box.left case final left?)
            Text(
              words.money(left),
              style: const TextStyle(
                fontSize: Hy.number,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            Text(words.moneyCount),
          if (waiting > 0) Text(words.moneyWaiting(words.money(waiting))),
          if (toReceive > 0)
            StatusChip(
              label: words.moneyToReceive(words.money(toReceive)),
              tone: StatusTone.wait,
              icon: Icons.move_to_inbox,
            ),
          if (asked != null)
            StatusChip(
              label: words.moneyAsked(words.money(asked.draft.amount ?? 0)),
              tone: StatusTone.wait,
            )
          else if (ref.watch(siteProvider) != null)
            MainButton(
              label: words.ask,
              pic: Pic.money,
              onPressed: () {
                ref.read(askedBoxProvider.notifier).choose(box.id);
                unawaited(context.push(askMoneyAction.path));
              },
            ),
        ],
      ),
    );
  }

  static bool _waits(Entry e) =>
      e.draft.kind == EntryKind.money &&
      (e.state == EntryState.saved || e.state == EntryState.sent);
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line});

  final MoneyLine line;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final title = words.own(line.who ?? line.label ?? words.moneyMove);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Hy.s3),
      child: Row(
        spacing: Hy.s3,
        children: [
          Icon(
            line.amount < 0 ? Icons.north_east : Icons.south_west,
            color: line.amount < 0 ? Hy.ink2 : Hy.ok,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                Text(
                  [
                    words.dayOnly(line.date),
                    if (line.who != null && line.label != null)
                      words.own(line.label!),
                    if (line.onTheWay) words.moneyOnTheWay,
                  ].join(' · '),
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Text(words.money(line.amount, sign: true), style: text.titleMedium),
        ],
      ),
    );
  }
}
