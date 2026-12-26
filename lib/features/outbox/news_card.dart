import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry.dart';
import '../../core/entries/entry_state.dart';
import '../../core/entries/providers.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/session/news_choice.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// Asked once, on « Mes envois » where the answers are read, while the last
/// entry waits at the office: the question never hides an answer (T184).
/// « Moi » changes the choice.
final newsAskedProvider = Provider<bool>((ref) {
  final choice = ref.watch(newsChoiceProvider);
  if (!choice.hasValue || choice.value != null) return false;
  if (ref.watch(startProvider).value?.news == null) return false;
  final mine = ref.watch(myEntriesProvider).value ?? const <Entry>[];
  return mine.isNotEmpty && mine.first.state == EntryState.sent;
});

class NewsCard extends ConsumerWidget {
  const NewsCard({super.key});

  static final _size = ButtonStyle(
    minimumSize: WidgetStateProperty.all(const Size.fromHeight(Hy.touch)),
  );

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref, {
    required bool yes,
  }) async {
    final blocked = L10n.of(context).newsBlocked;
    final kept = await ref.read(syncProvider.notifier).chooseNews(yes: yes);
    if (!kept && context.mounted) sayShort(context, blocked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(newsAskedProvider)) return const SizedBox.shrink();
    final words = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Hy.s3),
      child: HyCard(
        lineColor: Hy.brand,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Hy.s2,
          children: [
            Row(
              spacing: Hy.s3,
              children: [
                const Icon(
                  Icons.notifications_active_outlined,
                  size: Hy.icon,
                  color: Hy.brand,
                ),
                Expanded(
                  child: Text(
                    words.newsAsk,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            Row(
              spacing: Hy.s3,
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: _size,
                    onPressed: () => _choose(context, ref, yes: false),
                    child: Text(words.newsNo),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    style: _size,
                    onPressed: () => _choose(context, ref, yes: true),
                    child: Text(words.newsYes),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
