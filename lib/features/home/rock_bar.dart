import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/form/place_choice.dart';
import '../../core/form/rock_field.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/ui/status.dart';

/// A rock begun and not ended, today or another day: nothing is counted before
/// somebody says where it ends (T398).
class RockBar extends ConsumerWidget {
  const RockBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final site = ref
        .watch(placesProvider.select((p) => p.value))
        ?.site(ref.watch(siteProvider)?.id ?? '');
    if (site == null || !site.says) return const SizedBox.shrink();
    final rock = ref.watch(openRocksProvider(site.id)).firstOrNull;
    final line = site.line(rock?.lineId);
    if (rock == null || line == null) return const SizedBox.shrink();
    return NoticeBar(
      tone: StatusTone.wait,
      text: words.rockOpen(
        words.dayOnly(rock.day.toLocal()),
        '${words.own(line.name)}, ${rockSpot(words, line, rock.pk)}',
      ),
      action: words.rockEnds,
      onAction: () {
        ref.read(rockToEndProvider.notifier).ask(rock);
        context.push('/work');
      },
    );
  }
}
