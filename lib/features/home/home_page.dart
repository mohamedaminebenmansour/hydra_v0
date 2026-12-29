import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/start_answer.dart';
import '../../core/entries/entry.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/providers.dart';
import '../../core/form/entry_action.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/heard_voices.dart';
import '../../core/session/language.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/language_choice.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// Five buttons at most (DESIGN.md §1): one touch opens the camera.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final person = ref.watch(sessionProvider);
    final start = ref.watch(startProvider).value;
    final site = ref.watch(siteProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          words.hello(words.own(person?.personName.split(' ').first ?? '')),
        ),
        actions: [
          LanguageButton(onChanged: ref.read(chooseLanguageProvider)),
          IconButton(
            onPressed: () => context.push('/me'),
            tooltip: words.me,
            iconSize: Hy.icon,
            constraints: const BoxConstraints.tightFor(
              width: Hy.touch,
              height: Hy.touch,
            ),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: _Fill(
        above: [
          const SyncBar(),
          if (ref.watch(sharedWaitsProvider).value ?? false)
            NoticeBar(
              tone: StatusTone.wait,
              text: words.sharedWaits,
              action: words.see,
              onAction: () => context.push('/shared'),
            ),
          const _LeftBar(),
          if (site != null) _SiteCard(site: site, sites: start!.sites),
        ],
        child: _body(ref, words, start, site),
      ),
    );
  }

  Widget _body(WidgetRef ref, L10n words, StartAnswer? start, Site? site) {
    if (start == null) return const _FirstContact();
    if (site == null) {
      return EmptyState(icon: Icons.location_off_outlined, text: words.noSite);
    }
    final actions = [
      for (final a in ref.watch(actionsProvider))
        if (a.onHome && start.rights.contains(a.right)) a,
    ];
    if (actions.isEmpty) {
      return EmptyState(icon: Icons.lock_outline, text: words.noAction);
    }
    // A server of before does not read « Il me faut »: « Livraison » stays.
    final material = start.things != null;
    return Column(
      spacing: Hy.s3,
      children: [
        Expanded(
          child: _Tiles(
            buttons: [
              for (final a in actions)
                if (!a.daily)
                  if (material && a.kind == EntryKind.delivery)
                    (
                      pic: a.pic,
                      label: words.material,
                      tone: a.tone,
                      path: '/material',
                      main: false,
                    )
                  else
                    (
                      pic: a.pic,
                      label: a.label(words),
                      tone: a.tone,
                      path: a.path,
                      main: a.main,
                    ),
            ],
          ),
        ),
        for (final a in actions)
          if (a.daily) _DailyLine(action: a),
        const SizedBox(height: Hy.s1),
      ],
    );
  }
}

/// What waits, then the buttons on all the height that is left. With several
/// messages and a large text the page scrolls: a button is never crushed.
class _Fill extends StatelessWidget {
  const _Fill({required this.above, required this.child});

  final List<Widget> above;
  final Widget child;

  static const _least = Hy.touch * 4.5;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    // The buttons under the fold are there too, for who listens to the screen.
    scrollCacheExtent: const ScrollCacheExtent.viewport(2),
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: Hy.s4),
        sliver: SliverToBoxAdapter(
          child: Column(
            spacing: Hy.s3,
            children: [...above, const SizedBox.shrink()],
          ),
        ),
      ),
      SliverLayoutBuilder(
        builder: (context, room) => SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Hy.s4),
          sliver: SliverToBoxAdapter(
            child: SizedBox(
              height: max(
                _least,
                room.viewportMainAxisExtent - room.precedingScrollExtent,
              ),
              child: child,
            ),
          ),
        ),
      ),
    ],
  );
}

/// The owner spoke on the map: seen before the work begins. Once all is heard,
/// « Mes envois » keeps the list.
class _LeftBar extends ConsumerWidget {
  const _LeftBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final unheard = ref.watch(unheardProvider).length;
    if (unheard == 0) return const SizedBox.shrink();
    return NoticeBar(
      tone: StatusTone.wait,
      text: words.leftWaits(unheard),
      action: words.see,
      onAction: () => context.push('/left'),
    );
  }
}

/// One of the five.
typedef _Button = ({Pic pic, String label, Tone tone, String path, bool main});

/// « Dire » first, the largest, alone on its line (T197). The others two by two;
/// the last one takes the whole line when it is alone.
class _Tiles extends StatelessWidget {
  const _Tiles({required this.buttons});

  final List<_Button> buttons;

  @override
  Widget build(BuildContext context) {
    final first = buttons.where((a) => a.main).firstOrNull;
    final others = [...buttons.where((a) => a != first)];
    Widget tile(_Button a, {bool wide = false}) => Expanded(
      child: BigTile(
        pic: a.pic,
        label: a.label,
        tone: a.tone,
        wide: wide,
        onTap: () => context.push(a.path),
      ),
    );
    return Column(
      spacing: Hy.s3,
      children: [
        if (first != null)
          Flexible(
            flex: 3,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: Hy.picture * 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [tile(first, wide: true)],
              ),
            ),
          ),
        for (var i = 0; i < others.length; i += 2)
          Flexible(
            flex: 2,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: Hy.picture * 1.6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Hy.s3,
                children: [
                  tile(others[i], wide: i + 1 == others.length),
                  if (i + 1 < others.length) tile(others[i + 1]),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// What is said once a day, under the five.
class _DailyLine extends StatelessWidget {
  const _DailyLine({required this.action});

  final EntryAction action;

  @override
  Widget build(BuildContext context) => HyCard(
    lineColor: Hy.fieldLine,
    onTap: () => context.push(action.path),
    child: Row(
      spacing: Hy.s3,
      children: [
        Picture(action.pic, size: Hy.icon, color: action.tone.color),
        Expanded(
          child: Text(
            action.label(L10n.of(context)),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const Icon(Icons.chevron_right, size: Hy.icon, color: Hy.ink2),
      ],
    ),
  );
}

class _SiteCard extends ConsumerWidget {
  const _SiteCard({required this.site, required this.sites});

  final Site site;
  final List<Site> sites;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    if (sites.length == 1) {
      return Row(
        spacing: Hy.s3,
        children: [
          const Picture(Pic.site, ground: Hy.ground),
          Expanded(
            child: Text(
              words.own(site.name),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      );
    }
    return PickCard(
      pic: Pic.site,
      label: words.site,
      value: words.own(site.name),
      hint: words.changeSite,
      onTap: () async {
        final chosen = await pickOne(
          context,
          title: words.site,
          searchLabel: words.search,
          choices: [for (final s in sites) Choice(s, words.own(s.name))],
        );
        if (chosen != null) {
          await ref.read(siteProvider.notifier).choose(chosen);
        }
      },
    );
  }
}

class _FirstContact extends ConsumerWidget {
  const _FirstContact();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final offline = ref.watch(syncProvider.select((s) => s.offline));
    if (!offline) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Hy.s4,
          children: [
            const CircularProgressIndicator(),
            Text(words.loadingSites),
          ],
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: EmptyState(icon: Icons.wifi_off, text: words.needsNetworkOnce),
        ),
        MainButton(
          label: words.retry,
          onPressed: () => ref.read(syncProvider.notifier).now(byPerson: true),
        ),
        const SizedBox(height: Hy.s4),
      ],
    );
  }
}

/// Always visible when something waits (SYNC.md §3): never a silent failure.
class SyncBar extends ConsumerWidget {
  const SyncBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final waiting = ref.watch(waitingProvider).value ?? const Waiting();
    final sync = ref.watch(syncProvider);
    if (ref.watch(sessionProvider)?.ended ?? false) {
      return NoticeBar(
        tone: StatusTone.bad,
        text: words.signInAgain,
        action: words.signIn,
        onAction: () => context.push('/sign-in'),
      );
    }
    if (waiting.toReview > 0) {
      return NoticeBar(
        tone: StatusTone.bad,
        text: words.toReviewCount(waiting.toReview),
        action: words.see,
        onAction: () => context.go('/mine'),
      );
    }
    if (waiting.total == 0) return const SizedBox.shrink();
    return NoticeBar(
      tone: StatusTone.wait,
      text: sync.sending ? words.sending : words.waitingCount(waiting.total),
      busy: sync.sending,
      action: words.sendNow,
      onAction: () => ref.read(syncProvider.notifier).now(byPerson: true),
    );
  }
}
