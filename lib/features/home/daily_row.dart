import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/form/entry_action.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// What is said once a day, under the five: « Équipe » in the morning, « Fin de
/// journée » in the evening. One row; with a large text, one under the other.
class DailyRow extends StatelessWidget {
  const DailyRow({required this.actions, super.key});

  final List<EntryAction> actions;

  static const _largeText = 1.2;
  static bool isLarge(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) > _largeText;

  @override
  Widget build(BuildContext context) {
    return actions.length == 1 || isLarge(context)
        ? Column(
            spacing: Hy.s3,
            children: [for (final a in actions) _DailyLine(action: a)],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Hy.s3,
              children: [
                for (final a in actions)
                  Expanded(child: _DailyLine(action: a, half: true)),
              ],
            ),
          );
  }
}

class _DailyLine extends StatelessWidget {
  const _DailyLine({required this.action, this.half = false});

  final EntryAction action;
  final bool half;

  @override
  Widget build(BuildContext context) => HyCard(
    lineColor: Hy.fieldLine,
    onTap: () => context.push(action.path),
    child: Row(
      spacing: half ? Hy.s2 : Hy.s3,
      children: [
        Picture(action.pic, size: Hy.icon, color: action.tone.color),
        Expanded(
          child: Text(
            action.label(L10n.of(context)),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (!half)
          const Icon(Icons.chevron_right, size: Hy.icon, color: Hy.ink2),
      ],
    ),
  );
}
