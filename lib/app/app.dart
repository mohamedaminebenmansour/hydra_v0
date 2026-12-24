import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_localizations.dart';
import '../core/session/language.dart';
import '../core/sync/network_port.dart';
import '../core/sync/providers.dart';
import '../core/ui/theme.dart';
import 'router.dart';

class HydraApp extends ConsumerStatefulWidget {
  const HydraApp({super.key});

  @override
  ConsumerState<HydraApp> createState() => _HydraAppState();
}

/// Sends when the app opens, comes back, or finds the network again.
class _HydraAppState extends ConsumerState<HydraApp> {
  late final AppLifecycleListener _life;
  StreamSubscription<Network>? _network;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _sync);
    _network = ref.read(networkProvider).changes().listen((network) {
      if (network != Network.none) _sync();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  void _sync() => unawaited(ref.read(syncProvider.notifier).now());

  @override
  void dispose() {
    _life.dispose();
    unawaited(_network?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider).value;
    return MaterialApp.router(
      onGenerateTitle: (context) => L10n.of(context).appName,
      theme: hydraTheme(),
      routerConfig: ref.watch(routerProvider),
      locale: language == null ? null : Locale(language),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: L10n.localizationsDelegates,
      debugShowCheckedModeBanner: false,
    );
  }
}
