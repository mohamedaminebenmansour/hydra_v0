import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_state.dart';
import '../../core/entries/providers.dart';
import '../../core/form/entry_action.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/status.dart';

/// The first minute (T375): one sentence, one button, one real result. No tour
/// and no film. It leaves by itself with the second thing sent.
class FirstMinute extends ConsumerWidget {
  const FirstMinute({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final start = ref.watch(startProvider).value;
    final mine = ref.watch(myEntriesProvider).value;
    // A new phone of a person who already works: his list is still coming.
    final coming = ref.watch(syncProvider.select((s) => s.sending));
    final work = ref
        .watch(actionsProvider)
        .where((a) => a.kind == EntryKind.work)
        .firstOrNull;
    if (start?.things == null || mine == null || work == null) {
      return const SizedBox.shrink();
    }
    if (mine.isEmpty && !coming && start!.rights.contains(work.right)) {
      return NoticeBar(
        tone: StatusTone.ok,
        icon: Icons.photo_camera,
        text: words.firstMinute,
        action: words.firstPhoto,
        onAction: () => context.push(work.path),
      );
    }
    final first = mine.length == 1 ? mine.single : null;
    // Said only when the office has all of it, with its photos.
    return first == null ||
            first.state != EntryState.sent ||
            first.filesWaiting > 0 ||
            first.hasStuckFile
        ? const SizedBox.shrink()
        : NoticeBar(
            tone: StatusTone.ok,
            text: words.firstArrived(
              words.hour(first.draft.capturedAt.toLocal()),
            ),
            action: words.see,
            onAction: () => context.go('/mine'),
          );
  }
}
