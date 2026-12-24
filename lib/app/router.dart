import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/form/entry_action.dart';
import '../core/form/form_page.dart';
import '../core/l10n/app_localizations.dart';
import '../core/session/providers.dart';
import '../features/home/home_page.dart';
import '../features/me/me_page.dart';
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
        ],
      ),
    ],
  );
  ref
    ..onDispose(router.dispose)
    ..onDispose(person.dispose);
  return router;
});

class _Tabs extends StatelessWidget {
  const _Tabs({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: shell.goBranch,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: words.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.outbox_outlined),
            label: words.tabMine,
          ),
        ],
      ),
    );
  }
}
