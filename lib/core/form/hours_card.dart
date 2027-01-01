import 'package:material_ui/material_ui.dart';

import '../entries/team_line.dart';
import '../l10n/app_localizations.dart';
import '../l10n/dates.dart';
import '../ui/cards.dart';
import '../ui/pictures.dart';

/// The same hours for all, the usual case. Other hours are kept until touched.
class HoursCard extends StatelessWidget {
  const HoursCard({
    required this.team,
    required this.hours,
    required this.onChanged,
    super.key,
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
