import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/providers.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/session/language.dart';
import '../../core/session/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// Moi: language, what is sent and who sees it (rule C6), leaving.
class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final waiting = ref.watch(waitingProvider).value?.total ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(ref.watch(sessionProvider)?.personName ?? words.me),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Hy.s4),
        children: [
          Text(words.language),
          const SizedBox(height: Hy.s2),
          ChoiceRow<String>(
            choices: languages,
            value: Localizations.localeOf(context).languageCode,
            onChanged: ref.read(chooseLanguageProvider),
          ),
          const SizedBox(height: Hy.s5),
          HyCard(child: Text(words.whoSees)),
          const SizedBox(height: Hy.s5),
          if (waiting > 0) ...[
            NoticeBar(
              tone: StatusTone.wait,
              text: words.signOutWaiting(waiting),
            ),
            const SizedBox(height: Hy.s3),
          ],
          MainButton(
            label: words.signOut,
            icon: Icons.logout,
            onPressed: () => ref.read(sessionProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }
}
