import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/start_answer.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/team_line.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/form/looks.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Équipe: who is present today, by trade. At the office it is the sheet of
/// the day. Said again the same day, it replaces the people of the sheet.
final teamAction = EntryAction(
  kind: EntryKind.team,
  path: '/team',
  pic: Pic.team,
  tone: Tone.team,
  right: 'FIELD_CREATE',
  touches: 3,
  camera: false,
  daily: true,
  label: (words) => words.team,
  nothingYet: (words) => words.teamNobody,
  fields: const TeamFields(),
);

class TeamFields extends ConsumerWidget {
  const TeamFields({super.key});

  static const _form = EntryKind.team;
  static const _usualHours = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final draft = ref.watch(entryFormProvider(_form)).requireValue.draft;
    final start = ref.watch(startProvider).value;
    final last = start?.site(draft.siteId)?.team ?? const <LastTeam>[];
    final team = draft.team;
    final hours = team.firstOrNull?.hours ?? last.firstOrNull?.hours;
    final rows = _rows(team, last, start?.trades ?? const [], hours);
    void set(List<TeamLine> now) => ref
        .read(entryFormProvider(_form).notifier)
        .change((d) => d.copyWith(team: now));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s3,
      children: [
        Text(
          words.dayOnly(draft.capturedAt.toLocal()),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (team.isEmpty && last.isNotEmpty)
          PickCard(
            pic: Pic.team,
            label: words.teamLast,
            value: words.people(_lines(last).people.round()),
            hint: words.teamTake,
            onTap: () => set(_lines(last)),
          ),
        for (final row in rows)
          StepCard(
            pic: tradePic(start, row.trade),
            label: words.tradeName(start, row.trade),
            detail: _company(row, last, words),
            value: words.number(row.count),
            lessLabel: words.less,
            moreLabel: words.more,
            onLess: row.count == 0
                ? null
                : () => set(team.withLine(row.copyWith(count: row.count - 1))),
            onMore: () =>
                set(team.withLine(row.copyWith(count: row.count + 1))),
          ),
        TextButton.icon(
          onPressed: () async {
            final trade = await _askTrade(context, words, rows, start);
            if (trade == null) return;
            set(team.withLine(_one(trade, hours)));
          },
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(Hy.touch),
            textStyle: const TextStyle(
              fontFamily: Hy.font,
              fontSize: Hy.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: const Icon(Icons.add),
          label: Text(words.teamAdd),
        ),
        if (team.isNotEmpty) _Hours(team: team, onChanged: set),
      ],
    );
  }

  /// What is said, then the trades of the last time, then those of the company
  /// when nobody said a team here before.
  List<TeamLine> _rows(
    List<TeamLine> team,
    List<LastTeam> last,
    List<String> trades,
    num? hours,
  ) {
    final proposed = last.isNotEmpty
        ? _lines(last)
        : [for (final t in trades.take(6)) _one(t, hours)];
    return [
      for (final p in proposed)
        team.where(p.isSame).firstOrNull ?? p.copyWith(count: 0),
      for (final line in team)
        if (!proposed.any(line.isSame)) line,
    ];
  }

  static TeamLine _one(String trade, num? hours) =>
      TeamLine(trade: trade, count: 1, hours: hours ?? _usualHours);

  static List<TeamLine> _lines(List<LastTeam> last) => [
    for (final l in last)
      TeamLine(
        trade: l.trade,
        count: l.count,
        hours: l.hours,
        contractId: l.contractId,
      ),
  ];

  static String? _company(TeamLine row, List<LastTeam> last, L10n words) {
    final name = last
        .where((l) => l.contractId != null && l.contractId == row.contractId)
        .firstOrNull
        ?.company;
    return name == null ? null : words.own(name);
  }

  Future<String?> _askTrade(
    BuildContext context,
    L10n words,
    List<TeamLine> rows,
    StartAnswer? start,
  ) => pickOne(
    context,
    title: words.teamAdd,
    searchLabel: words.teamTrade,
    create: (typed) => Choice(typed, words.teamNew(typed)),
    choices: [
      for (final t in start?.trades ?? const <String>[])
        if (!rows.any((r) => r.trade == t && r.contractId == null))
          Choice(t, words.tradeName(start, t), null, tradePic(start, t)),
    ],
  );
}

/// The same hours for all, the usual case. Other hours are kept until touched.
class _Hours extends StatelessWidget {
  const _Hours({required this.team, required this.onChanged});

  final List<TeamLine> team;
  final ValueChanged<List<TeamLine>> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final hours = team.first.hours;
    final mixed = team.any((l) => l.hours != hours);
    void set(num to) =>
        onChanged([for (final l in team) l.copyWith(hours: to)]);
    return StepCard(
      pic: Pic.clock,
      label: words.teamHours,
      detail: mixed ? words.teamHoursMixed : null,
      value: words.number(hours),
      lessLabel: words.less,
      moreLabel: words.more,
      onLess: hours <= 1 ? null : () => set(hours - 1),
      onMore: hours >= 24 ? null : () => set(hours + 1),
    );
  }
}
