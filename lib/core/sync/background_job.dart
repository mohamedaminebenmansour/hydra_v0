import 'package:workmanager/workmanager.dart';

/// Asks Android to send later, once, when there is network. Kept by the system
/// after the app closes.
abstract interface class BackgroundJob {
  Future<void> askOnce();

  /// For who wants to be told of the answers of the office, and only while one
  /// is awaited (T184): about every half hour, with network.
  Future<void> lookOften({required bool on});
}

class PhoneBackgroundJob implements BackgroundJob {
  static const name = 'send';
  static const news = 'news';

  /// [entryPoint] is the function that Android calls without the app.
  static Future<void> prepare(Function entryPoint) =>
      Workmanager().initialize(entryPoint);

  /// To call inside the entry point. [work] says false to be called again.
  static void answer(Future<bool> Function({required bool looking}) work) =>
      Workmanager().executeTask((task, _) => work(looking: task == news));

  @override
  Future<void> askOnce() => Workmanager().registerOneOffTask(
    name,
    name,
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingWorkPolicy.keep,
    backoffPolicy: BackoffPolicy.exponential,
    initialDelay: const Duration(minutes: 1),
  );

  @override
  Future<void> lookOften({required bool on}) => on
      ? Workmanager().registerPeriodicTask(
          news,
          news,
          frequency: const Duration(minutes: 30),
          initialDelay: const Duration(minutes: 15),
          constraints: Constraints(networkType: NetworkType.connected),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        )
      : Workmanager().cancelByUniqueName(news);
}
