import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/providers.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/language.dart';
import '../../core/session/news_choice.dart';
import '../../core/session/providers.dart';
import '../../core/session/test_version.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/language_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'phone_state_card.dart';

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
          LanguageChoice(onChanged: ref.read(chooseLanguageProvider)),
          const SizedBox(height: Hy.s5),
          if (ref.watch(startProvider).value?.news != null) ...[
            SwitchCard(
              pic: Pic.office,
              label: words.newsSwitch,
              warns: false,
              value: ref.watch(newsChoiceProvider).value ?? false,
              onChanged: (yes) async {
                final kept = await ref
                    .read(syncProvider.notifier)
                    .chooseNews(yes: yes);
                if (!kept && context.mounted) {
                  sayShort(context, words.newsBlocked);
                }
              },
            ),
            const SizedBox(height: Hy.s5),
          ],
          HyCard(child: Text(words.whoSees)),
          const SizedBox(height: Hy.s5),
          const PhoneStateCard(),
          const SizedBox(height: Hy.s5),
          if (ref.watch(testVersionProvider) case final test?) ...[
            HyCard(
              child: Text(
                words.testNumber(test.number, words.own(test.server)),
              ),
            ),
            const SizedBox(height: Hy.s5),
          ],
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
