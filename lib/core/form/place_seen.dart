import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../capture/providers.dart';
import '../l10n/app_localizations.dart';
import '../l10n/dates.dart';
import '../session/providers.dart';
import '../ui/tokens.dart';

/// « À jour de 07:40 », always written; orange after three days.
class PlaceSeen extends ConsumerWidget {
  const PlaceSeen({super.key});

  static const _old = Duration(days: 3);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = ref.watch(placesSeenProvider).value?.toLocal();
    if (seen == null) return const SizedBox.shrink();
    final words = L10n.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateUtils.isSameDay(now, seen);
    final old = now.difference(seen) > _old;
    final color = old ? Hy.wait : Hy.ink2;
    return Row(
      spacing: Hy.s2,
      children: [
        Icon(
          old ? Icons.warning_amber : Icons.update,
          size: Hy.textSmall,
          color: color,
        ),
        Expanded(
          child: Text(
            words.placeSeen(today ? words.hour(seen) : words.dayAndHour(seen)),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
