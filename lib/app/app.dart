import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_localizations.dart';
import '../core/session/language.dart';
import '../core/sync/network_port.dart';
import '../core/sync/providers.dart';
import '../core/ui/theme.dart';
import 'router.dart';
import 'shared_sounds.dart';
import 'test_strip.dart';

class HydraApp extends ConsumerStatefulWidget {
  const HydraApp({super.key});

  @override
  ConsumerState<HydraApp> createState() => _HydraAppState();
}

/// Sends when the app opens, comes back, or finds the network again.
class _HydraAppState extends ConsumerState<HydraApp> {
  late final AppLifecycleListener _life;
  StreamSubscription<Network>? _network;
  final _messages = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _sync);
    _network = ref.read(networkProvider).changes().listen((network) {
      if (network != Network.none) _sync();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sync();
      unawaited(
        ref
            .read(reminderProvider)
            .listen(() => ref.read(routerProvider).go('/mine')),
      );
    });
  }

  void _sync() {
    unawaited(ref.read(sharedSoundsProvider.notifier).look());
    unawaited(ref.read(syncProvider.notifier).now());
  }

  /// « Partager » gave something that cannot be sent: said once.
  void _sayProblem(SharedProblem problem) {
    final messages = _messages.currentState;
    if (messages == null) return;
    final words = L10n.of(messages.context);
    messages.showSnackBar(
      SnackBar(
        content: Text(switch (problem) {
          SharedProblem.tooLong => words.sharedTooLong,
          SharedProblem.notASound => words.sharedNotASound,
          SharedProblem.tooMany => words.sharedTooMany,
        }),
      ),
    );
    ref.read(sharedSoundsProvider.notifier).said();
  }

  @override
  void dispose() {
    _life.dispose();
    unawaited(_network?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sharedSoundsProvider, (_, problem) {
      if (problem != null) _sayProblem(problem);
    });
    final language = ref.watch(languageProvider).value;
    return MaterialApp.router(
      onGenerateTitle: (context) => L10n.of(context).appName,
      theme: hydraTheme(),
      scaffoldMessengerKey: _messages,
      routerConfig: ref.watch(routerProvider),
      locale: language == null ? null : Locale(language),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: L10n.localizationsDelegates,
      builder: (_, page) => TestStrip(child: page ?? const SizedBox.shrink()),
      debugShowCheckedModeBanner: false,
    );
  }
}
