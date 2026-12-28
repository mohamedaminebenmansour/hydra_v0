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
import 'add_button.dart';
import 'machine_fields.dart';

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
    final site = start?.site(draft.siteId);
    final last = site?.team ?? const <LastTeam>[];
    final team = draft.team;
    final hours = _hoursSaid(draft) ?? last.firstOrNull?.hours;
    final rows = _rows(team, last, start?.trades ?? const [], hours);
    final form = ref.read(entryFormProvider(_form).notifier);
    void set(List<TeamLine> now) => form.change((d) => d.copyWith(team: now));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s3,
      children: [
        Text(
          words.dayOnly(draft.capturedAt.toLocal()),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (team.isEmpty && last.isNotEmpty)
          _LastTeam(lines: _lines(last), onTake: set),
        for (final row in rows)
          StepCard(
            pic: tradePic(start, row.trade),
            label: words.tradeName(start, row.trade),
            detail: _company(site, row, words),
            value: words.number(row.count),
            lessLabel: words.less,
            moreLabel: words.more,
            onLess: row.count == 0 ? null : () => set(_changed(team, row, -1)),
            onMore: () => set(_changed(team, row, 1)),
          ),
        AddButton(
          label: words.teamAdd,
          onPressed: () async {
            final trade = await _askTrade(context, words, rows, start);
            if (trade != null) set(team.withLine(_one(trade, hours)));
          },
        ),
        if (site != null && site.companies.isNotEmpty)
          AddButton(
            label: words.teamOther,
            onPressed: () async {
              final his = await _askOther(context, words, rows, start!, site);
              if (his != null) set(team.withLine(_one(his.$2, hours, his.$1)));
            },
          ),
        if (site != null && start!.machines != null)
          MachineFields(
            site: site,
            names: start.machines!,
            machines: draft.machines,
            hours: hours ?? _usualHours,
            onChanged: (now) => form.change((d) => d.copyWith(machines: now)),
          ),
        if (team.isNotEmpty || draft.machines.any((m) => m.idle == null))
          _Hours(
            team: team,
            hours: hours ?? _usualHours,
            onChanged: (to) => form.change((d) => _withHours(d, to)),
          ),
      ],
    );
  }

  static List<TeamLine> _changed(List<TeamLine> team, TeamLine row, int by) =>
      team.withLine(row.copyWith(count: row.count + by));

  static num? _hoursSaid(EntryDraft draft) =>
      draft.team.firstOrNull?.hours ??
      draft.machines.where((m) => m.idle == null).firstOrNull?.hours;

  /// The same hours for the people and for the machines that worked.
  static EntryDraft _withHours(EntryDraft draft, num hours) => draft.copyWith(
    team: [for (final l in draft.team) l.copyWith(hours: hours)],
    machines: [for (final m in draft.machines) m.withHours(hours)],
  );

  static String? _company(Site? site, TeamLine row, L10n words) {
    final name = site?.companyName(row.contractId);
    return name == null ? null : words.own(name);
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

  static TeamLine _one(String trade, num? hours, [String? contractId]) =>
      TeamLine(
        trade: trade,
        count: 1,
        hours: hours ?? _usualHours,
        contractId: contractId,
      );

  static List<TeamLine> _lines(List<LastTeam> last) => [
    for (final l in last)
      TeamLine(
        trade: l.trade,
        count: l.count,
        hours: l.hours,
        contractId: l.contractId,
      ),
  ];

  /// People of a subcontractor who were not on the last sheet: first the
  /// trades that he already had here, then the others. Two touches (T354).
  Future<(String, String)?> _askOther(
    BuildContext context,
    L10n words,
    List<TeamLine> rows,
    StartAnswer start,
    Site site,
  ) {
    final known = [
      for (final c in site.companies)
        for (final t in c.trades) (c, t),
    ];
    final others = [
      for (final c in site.companies)
        for (final t in start.trades)
          if (!c.trades.contains(t)) (c, t),
    ];
    return pickOne(
      context,
      title: words.teamOther,
      searchLabel: words.teamOtherSearch,
      choices: [
        for (final (c, t) in [...known, ...others])
          if (!rows.any((r) => r.trade == t && r.contractId == c.contractId))
            Choice(
              (c.contractId, t),
              words.own(c.name),
              words.tradeName(start, t),
              tradePic(start, t),
            ),
      ],
    );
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

/// « Comme la dernière fois », in one touch.
class _LastTeam extends StatelessWidget {
  const _LastTeam({required this.lines, required this.onTake});

  final List<TeamLine> lines;
  final ValueChanged<List<TeamLine>> onTake;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return PickCard(
      pic: Pic.team,
      label: words.teamLast,
      value: words.people(lines.people.round()),
      hint: words.teamTake,
      onTap: () => onTake(lines),
    );
  }
}

/// The same hours for all, the usual case. Other hours are kept until touched.
class _Hours extends StatelessWidget {
  const _Hours({
    required this.team,
    required this.hours,
    required this.onChanged,
  });

  final List<TeamLine> team;
  final num hours;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final mixed = team.any((l) => l.hours != hours);
    return StepCard(
      pic: Pic.clock,
      label: words.teamHours,
      detail: mixed ? words.teamHoursMixed : null,
      value: words.number(hours),
      lessLabel: words.less,
      moreLabel: words.more,
      onLess: hours <= 1 ? null : () => onChanged(hours - 1),
      onMore: hours >= 24 ? null : () => onChanged(hours + 1),
    );
  }
}
