import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/form/entry_action.dart';
import '../core/form/form_page.dart';
import '../core/l10n/app_localizations.dart';
import '../core/session/providers.dart';
import '../core/ui/pictures.dart';
import '../core/ui/tokens.dart';
import '../features/home/home_page.dart';
import '../features/left/left_page.dart';
import '../features/material/material_page.dart';
import '../features/me/me_page.dart';
import '../features/money/money_page.dart';
import '../features/outbox/mine_page.dart';
import '../features/sign_in/sign_in_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final person = ValueNotifier(ref.read(personIdProvider));
  ref.listen(personIdProvider, (_, next) => person.value = next);
  final router = GoRouter(
    refreshListenable: person,
    redirect: (_, state) {
      final signIn = state.matchedLocation == '/sign-in';
      return person.value == null && !signIn ? '/sign-in' : null;
    },
    routes: [
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInPage()),
      GoRoute(path: '/me', builder: (_, _) => const MePage()),
      GoRoute(path: '/left', builder: (_, _) => const LeftPage()),
      GoRoute(path: '/material', builder: (_, _) => const MaterialChoicePage()),
      for (final action in ref.read(actionsProvider))
        GoRoute(
          path: action.path,
          builder: (_, _) => FormPage(action: action),
        ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _Tabs(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomePage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/mine', builder: (_, _) => const MinePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/money', builder: (_, _) => const MoneyPage()),
            ],
          ),
        ],
      ),
    ],
  );
  ref
    ..onDispose(router.dispose)
    ..onDispose(person.dispose);
  return router;
});

/// « Mon argent » is shown to who holds a box, and is always the last tab.
class _Tabs extends ConsumerWidget {
  const _Tabs({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final boxes = ref.watch(moneyProvider).value?.boxes ?? const [];
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: shell.goBranch,
        destinations: [
          NavigationDestination(
            icon: _tab(Pic.home, Hy.ink2),
            selectedIcon: _tab(Pic.home, Hy.brand),
            label: words.tabHome,
          ),
          NavigationDestination(
            icon: _tab(Pic.sent, Hy.ink2),
            selectedIcon: _tab(Pic.sent, Hy.brand),
            label: words.tabMine,
          ),
          if (boxes.isNotEmpty || shell.currentIndex == 2)
            NavigationDestination(
              icon: _tab(Pic.money, Hy.ink2),
              selectedIcon: _tab(Pic.money, Hy.brand),
              label: words.tabMoney,
            ),
        ],
      ),
    );
  }

  static Widget _tab(Pic pic, Color color) =>
      Picture(pic, size: Hy.number, color: color);
}
