import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/his_answer.dart';
import '../../core/api/models/start_answer.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/machine_line.dart';
import '../../core/entries/providers.dart';
import '../../core/entries/team_line.dart';
import '../../core/form/hours_card.dart';
import '../../core/form/looks.dart';
import '../../core/form/machine_fields.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/ui/add_button.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'his_send.dart';

/// « Mon équipe aujourd'hui » of a subcontractor (T384): his people by trade
/// and his machines, from lists. Our foreman confirms.
class HisDayPage extends ConsumerStatefulWidget {
  const HisDayPage({required this.contractId, super.key});

  final String contractId;

  @override
  ConsumerState<HisDayPage> createState() => _HisDayPageState();
}

class _HisDayPageState extends ConsumerState<HisDayPage> {
  static const _usualHours = 8;
  static const _firstTrades = 5;

  List<TeamLine> _team = const [];
  List<MachineLine> _machines = const [];
  num _hours = _usualHours;

  /// What he sent the last time, proposed again with zero.
  late final EntryDraft? _last = (ref.read(myEntriesProvider).value ?? const [])
      .map((e) => e.draft)
      .where(
        (d) =>
            d.kind == EntryKind.team && d.sub?.contractId == widget.contractId,
      )
      .firstOrNull;

  void _setHours(num hours) => setState(() {
    _hours = hours;
    _team = [for (final l in _team) l.copyWith(hours: hours)];
    _machines = [for (final m in _machines) m.withHours(hours)];
  });

  TeamLine _line(String trade, num count) =>
      TeamLine(trade: trade, count: count, hours: _hours);

  List<TeamLine> _rows(HisWords his) {
    final last = [for (final l in _last?.team ?? const <TeamLine>[]) l.trade];
    final names = last.isEmpty ? his.trades.keys.take(_firstTrades) : last;
    return [
      for (final n in names)
        _team.where((l) => l.trade == n).firstOrNull ?? _line(n, 0),
      for (final l in _team)
        if (!names.contains(l.trade)) l,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final his = ref.watch(hisAnswerProvider).value;
    final contract = his?.contracts
        .where((c) => c.id == widget.contractId)
        .firstOrNull;
    final lists = his?.words;
    if (contract == null || lists == null || contract.siteId == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(text: words.hisNoContract, pic: Pic.team),
      );
    }
    final said = _team.isNotEmpty || _machines.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: PicTitle(pic: Pic.team, label: words.hisDay),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Hy.s4),
        children: [
          for (final part in _parts(words, contract, lists))
            Padding(
              padding: const EdgeInsets.only(bottom: Hy.s3),
              child: part,
            ),
        ],
      ),
      bottomNavigationBar: HisSendBar(
        help: said ? null : words.teamNobody,
        onSend: () => unawaited(
          sendHis(
            context,
            ref,
            contract,
            (d) => d.copyWith(team: _team, machines: _machines),
          ),
        ),
      ),
    );
  }

  List<Widget> _parts(L10n words, HisContract contract, HisWords lists) {
    final rows = _rows(lists);
    return [
      Text(
        words.own(contract.site),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      Text(words.hisDayHelp),
      for (final row in rows)
        StepCard(
          pic: tradeLookPic(lists.trades[row.trade]),
          label: words.tradeSaid(lists.trades[row.trade], row.trade),
          value: words.number(row.count),
          lessLabel: words.less,
          moreLabel: words.more,
          onLess: row.count == 0 ? null : () => _step(row, -1),
          onMore: () => _step(row, 1),
        ),
      if (lists.trades.length > rows.length)
        AddButton(
          label: words.teamAdd,
          onPressed: () => unawaited(_askTrade(words, rows, lists)),
        ),
      MachineFields(
        site: Site(
          id: contract.siteId!,
          name: contract.site,
          articles: const [],
          machines: [
            for (final m in _last?.machines ?? const <MachineLine>[])
              LastMachine(name: m.name, count: m.count),
          ],
        ),
        names: lists.machines,
        machines: _machines,
        hours: _hours,
        free: false,
        onChanged: (now) => setState(() => _machines = now),
      ),
      if (_team.isNotEmpty || _machines.any((m) => m.idle == null))
        HoursCard(team: _team, hours: _hours, onChanged: _setHours),
    ];
  }

  void _step(TeamLine row, int by) => setState(
    () => _team = _team.withLine(row.copyWith(count: row.count + by)),
  );

  Future<void> _askTrade(
    L10n words,
    List<TeamLine> rows,
    HisWords lists,
  ) async {
    final trade = await pickOne(
      context,
      title: words.teamAdd,
      searchLabel: words.teamTrade,
      choices: [
        for (final MapEntry(key: name, value: look) in lists.trades.entries)
          if (!rows.any((r) => r.trade == name))
            Choice(name, words.tradeSaid(look, name), null, tradeLookPic(look)),
      ],
    );
    if (trade != null && mounted) {
      setState(() => _team = _team.withLine(_line(trade, 1)));
    }
  }
}
