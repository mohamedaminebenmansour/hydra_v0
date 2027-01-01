import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/his_answer.dart';
import '../../core/api/models/his_work.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/language.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/language_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'his_work_page.dart';

final _hisProvider = StreamProvider<HisAnswer?>(
  (ref) => ref.watch(keptAnswersProvider)?.watchHis() ?? Stream.value(null),
);

/// The home of a subcontractor (T381): his contracts. One press opens his
/// work and his money (T383).
class HisPage extends ConsumerWidget {
  const HisPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final name = ref.watch(sessionProvider)?.personName ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(words.hello(words.own(name.split(' ').first))),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(syncProvider.notifier).now(byPerson: true),
          child: ListView(
            padding: const EdgeInsets.all(Hy.s4),
            children: [
              const _Network(),
              // Stopped by the office: nothing of it is shown any more.
              if (!(ref.watch(sessionProvider)?.ended ?? false))
                ..._contracts(
                  context,
                  ref.watch(_hisProvider).value,
                  ref.watch(hisWorkProvider).value ?? const [],
                ),
              const SizedBox(height: Hy.s5),
              LanguageChoice(onChanged: ref.read(chooseLanguageProvider)),
              const SizedBox(height: Hy.s4),
              TextButton.icon(
                label: Text(words.signOut),
                icon: const Icon(Icons.logout),
                onPressed: () =>
                    unawaited(ref.read(sessionProvider.notifier).signOut()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<Widget> _contracts(
    BuildContext context,
    HisAnswer? his,
    List<HisWork> work,
  ) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final read = {for (final w in work) w.id};
    if (his == null) return const [];
    return [
      Text(words.own(his.firm), style: text.titleLarge),
      Text(words.hisFor(words.own(his.company))),
      const SizedBox(height: Hy.s5),
      Semantics(
        header: true,
        child: Text(words.hisContracts, style: text.titleMedium),
      ),
      const SizedBox(height: Hy.s3),
      if (his.contracts.isEmpty) Text(words.hisNoContract),
      for (final c in his.contracts) ...[
        HyCard(
          onTap: read.contains(c.id)
              ? () => unawaited(context.push('/his/work/${c.id}'))
              : null,
          child: Row(
            spacing: Hy.s3,
            children: [
              const Picture(Pic.site, size: Hy.bigIcon),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(words.own(c.site), style: text.titleMedium),
                    if (c.title case final title?) Text(words.own(title)),
                    Text(words.own(c.reference), style: text.bodySmall),
                  ],
                ),
              ),
              if (read.contains(c.id)) const Picture(Pic.money, size: Hy.icon),
            ],
          ),
        ),
        const SizedBox(height: Hy.s3),
      ],
    ];
  }
}

/// Stopped by the office, no internet, or the first reading.
class _Network extends ConsumerWidget {
  const _Network();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final sync = ref.watch(syncProvider);
    final read = ref.watch(_hisProvider).value != null;
    final ended = ref.watch(sessionProvider)?.ended ?? false;
    final bar = ended
        ? NoticeBar(
            tone: StatusTone.bad,
            text: words.hisEnded,
            action: words.signIn,
            onAction: () => context.push('/sign-in'),
          )
        : sync.offline
        ? NoticeBar(
            tone: StatusTone.wait,
            icon: Icons.wifi_off,
            text: read ? words.hisOffline : words.hisFirst,
          )
        : sync.sending && !read
        ? const Center(child: CircularProgressIndicator())
        : null;
    return bar == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: Hy.s4),
            child: bar,
          );
  }
}
