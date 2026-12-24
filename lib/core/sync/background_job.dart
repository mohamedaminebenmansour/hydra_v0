import 'package:workmanager/workmanager.dart';

/// Asks Android to send later, once, when there is network. Kept by the system
/// after the app closes.
abstract interface class BackgroundJob {
  Future<void> askOnce();
}

class PhoneBackgroundJob implements BackgroundJob {
  static const name = 'send';

  /// [entryPoint] is the function that Android calls without the app.
  static Future<void> prepare(Function entryPoint) =>
      Workmanager().initialize(entryPoint);

  /// To call inside the entry point. [work] says false to be called again.
  static void answer(Future<bool> Function() work) =>
      Workmanager().executeTask((_, _) => work());

  @override
  Future<void> askOnce() => Workmanager().registerOneOffTask(
    name,
    name,
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingWorkPolicy.keep,
    backoffPolicy: BackoffPolicy.exponential,
    initialDelay: const Duration(minutes: 1),
  );
}
