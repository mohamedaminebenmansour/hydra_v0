import 'package:material_ui/material_ui.dart';

import '../api/models/start_answer.dart';
import '../entries/machine_line.dart';
import '../l10n/app_localizations.dart';
import '../l10n/languages.dart';
import '../ui/add_button.dart';
import '../ui/cards.dart';
import '../ui/pick_sheet.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';

/// The machines of the day, ours or of a subcontractor: one touch says that a
/// machine worked, or why it did not. A machine not touched is not said.
class MachineFields extends StatelessWidget {
  const MachineFields({
    required this.site,
    required this.names,
    required this.machines,
    required this.hours,
    required this.onChanged,
    this.free = true,
    super.key,
  });

  final Site site;

  /// The machines of the company.
  final List<String> names;
  final List<MachineLine> machines;

  /// Hours of a machine that worked, the same as those of the people.
  final num hours;
  final ValueChanged<List<MachineLine>> onChanged;

  /// A machine that is not in the list may be typed.
  final bool free;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final rows = _rows();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s3,
      children: [
        Text(words.machines, style: Theme.of(context).textTheme.titleMedium),
        for (final row in rows)
          _MachineCard(
            name: words.own(row.name),
            company: switch (site.companyName(row.contractId)) {
              final name? => words.own(name),
              null => null,
            },
            said: machines.where(row.isSame).firstOrNull,
            onTouched: (idle) => onChanged(machines.touched(_as(row, idle))),
          ),
        AddButton(
          label: words.machineAdd,
          onPressed: () async {
            final chosen = await _askMachine(context, words, rows);
            if (chosen != null) onChanged([...machines, chosen]);
          },
        ),
      ],
    );
  }

  MachineLine _as(MachineLine row, Idle? idle) => MachineLine(
    name: row.name,
    count: row.count,
    hours: idle == null ? hours : 0,
    idle: idle,
    contractId: row.contractId,
  );

  /// The machines of the last sheet, then those that were added.
  List<MachineLine> _rows() {
    final last = [
      for (final m in site.machines)
        MachineLine(
          name: m.name,
          count: m.count,
          hours: hours,
          contractId: m.contractId,
        ),
    ];
    return [
      ...last,
      for (final m in machines)
        if (!last.any(m.isSame)) m,
    ];
  }

  Future<MachineLine?> _askMachine(
    BuildContext context,
    L10n words,
    List<MachineLine> rows,
  ) {
    final his = {for (final c in site.companies) ...c.machines};
    final known = [
      for (final n in names)
        if (!his.contains(n)) MachineLine(name: n, hours: hours),
      for (final c in site.companies)
        for (final n in c.machines)
          MachineLine(name: n, hours: hours, contractId: c.contractId),
    ];
    return pickOne(
      context,
      title: words.machineAdd,
      searchLabel: words.machine,
      create: free
          ? (typed) => Choice(
              MachineLine(name: typed, hours: hours),
              words.teamNew(typed),
            )
          : null,
      choices: [
        for (final m in known)
          if (!rows.any(m.isSame))
            Choice(
              m,
              words.own(m.name),
              site.companyName(m.contractId),
              Pic.digger,
            ),
      ],
    );
  }
}

class _MachineCard extends StatelessWidget {
  const _MachineCard({
    required this.name,
    required this.company,
    required this.said,
    required this.onTouched,
  });

  final String name;
  final String? company;

  /// Null: nothing said of this machine today.
  final MachineLine? said;
  final ValueChanged<Idle?> onTouched;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final answers = [
      (null, Pic.work, words.machineWorks),
      (Idle.breakdown, Pic.broken, words.machineBroken),
      (Idle.waiting, Pic.clock, words.machineWaits),
      (Idle.rain, Pic.rain, words.machineRain),
    ];
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Hy.s2,
        children: [
          Text(name, style: text.titleMedium),
          if (company != null) Text(company!, style: text.bodySmall),
          Wrap(
            spacing: Hy.s2,
            runSpacing: Hy.s2,
            children: [
              for (final (idle, pic, word) in answers)
                _Answer(
                  key: ValueKey('$name $word'),
                  pic: pic,
                  word: word,
                  machine: name,
                  chosen: said != null && said!.idle == idle,
                  onTap: () => onTouched(idle),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A picture and its word, high enough for a glove. Chosen: colour and mark.
class _Answer extends StatelessWidget {
  const _Answer({
    required this.pic,
    required this.word,
    required this.machine,
    required this.chosen,
    required this.onTap,
    super.key,
  });

  final Pic pic;
  final String word;
  final String machine;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: chosen,
    label: '$machine : $word',
    button: true,
    excludeSemantics: true,
    child: OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, Hy.touch),
        padding: const EdgeInsets.symmetric(horizontal: Hy.s3),
        backgroundColor: chosen ? Hy.brandSoft : Hy.surface,
        foregroundColor: Hy.ink,
        side: BorderSide(
          color: chosen ? Hy.brand : Hy.fieldLine,
          width: chosen ? Hy.s1 : 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Hy.radius),
        ),
        textStyle: const TextStyle(
          fontFamily: Hy.font,
          fontSize: Hy.textSmall,
          fontWeight: FontWeight.w700,
        ),
      ),
      icon: chosen
          ? const Icon(Icons.check_circle, size: Hy.icon, color: Hy.brand)
          : Picture(pic, size: Hy.icon),
      label: Text(word),
    ),
  );
}
