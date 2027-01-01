import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/form/entry_action.dart';
import '../core/form/form_page.dart';
import '../core/l10n/app_localizations.dart';
import '../core/session/providers.dart';
import '../core/ui/pictures.dart';
import '../core/ui/tokens.dart';
import '../features/his/his_day_page.dart';
import '../features/his/his_page.dart';
import '../features/his/his_problem_page.dart';
import '../features/his/his_work_page.dart';
import '../features/home/home_page.dart';
import '../features/left/left_page.dart';
import '../features/material/material_page.dart';
import '../features/manage/manage_page.dart';
import '../features/me/me_page.dart';
import '../features/money/money_page.dart';
import '../features/outbox/mine_page.dart';
import '../features/sign_in/sign_in_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final person = ValueNotifier(ref.read(personIdProvider));
  ref.listen(personIdProvider, (_, next) => person.value = next);
  // A subcontractor has his pages, and nobody of the company opens them.
  String? his(String place) => ref.read(hisProvider)
      ? (place.startsWith('/his') || place == '/sign-in' ? null : '/his')
      : (place.startsWith('/his') ? '/' : null);
  final router = GoRouter(
    refreshListenable: person,
    redirect: (_, state) {
      final signIn = state.matchedLocation == '/sign-in';
      return person.value == null
          ? (signIn ? null : '/sign-in')
          : his(state.matchedLocation);
    },
    routes: [
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInPage()),
      GoRoute(
        path: '/his',
        builder: (_, _) => const HisPage(),
        routes: [
          GoRoute(
            path: 'work/:id',
            builder: (_, state) =>
                HisWorkPage(contractId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'day/:id',
            builder: (_, state) =>
                HisDayPage(contractId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'problem/:id',
            builder: (_, state) =>
                HisProblemPage(contractId: state.pathParameters['id']!),
          ),
        ],
      ),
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
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/manage', builder: (_, _) => const ManagePage()),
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

/// « Mon argent » is shown to who holds a box, « Gestion » to who decides: one
/// touch goes from one face of the app to the other.
class _Tabs extends ConsumerWidget {
  const _Tabs({required this.shell});

  static const _money = 2;
  static const _manage = 3;
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final boxes = ref.watch(moneyProvider).value?.boxes ?? const [];
    final manages = ref.watch(startProvider).value?.manages ?? false;
    final here = shell.currentIndex;
    final tabs = [
      (0, Pic.home, words.tabHome),
      (1, Pic.sent, words.tabMine),
      if (boxes.isNotEmpty || here == _money)
        (_money, Pic.money, words.tabMoney),
      if (manages || here == _manage) (_manage, Pic.office, words.manageTitle),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabs.indexWhere((t) => t.$1 == here),
        onDestinationSelected: (i) => shell.goBranch(tabs[i].$1),
        destinations: [
          for (final (_, pic, label) in tabs)
            NavigationDestination(
              icon: _tab(pic, Hy.ink2),
              selectedIcon: _tab(pic, Hy.brand),
              label: label,
            ),
        ],
      ),
    );
  }

  static Widget _tab(Pic pic, Color color) =>
      Picture(pic, size: Hy.number, color: color);
}
