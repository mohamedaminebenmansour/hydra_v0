import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/hydra_api.dart';
import '../api/providers.dart';
import '../capture/providers.dart';
import '../db/providers.dart';
import '../entries/entry.dart';
import '../entries/entry_repository.dart';
import '../entries/providers.dart';
import '../session/providers.dart';
import 'background_job.dart';
import 'cleaning.dart';
import 'network_port.dart';
import 'office_voices.dart';
import 'outbox.dart';
import 'reminder.dart';
import 'sync_engine.dart';

final networkProvider = Provider<NetworkPort>((ref) => PhoneNetwork());
final backgroundJobProvider = Provider<BackgroundJob>(
  (ref) => PhoneBackgroundJob(),
);
final reminderProvider = Provider<Reminder>((ref) => PhoneReminder());

/// Given by `app/`: the words are in the language of the person.
final reminderWordsProvider =
    Provider<Future<ReminderWords> Function(int waiting)>(
      (ref) => throw UnimplementedError('given by app/start.dart'),
    );

final outboxProvider = Provider<Outbox>(
  (ref) => Outbox(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
    ref.watch(personIdProvider) ?? '',
  ),
);

final syncProvider = NotifierProvider<Sync, SyncStatus>(Sync.new);

@immutable
class SyncStatus {
  const SyncStatus({this.sending = false, this.offline = false});
  final bool sending;
  final bool offline;
}

/// Decides when to send. No timer that asks again and again: saving, opening,
/// network back, the background job, or the person (SYNC.md §3).
class Sync extends Notifier<SyncStatus> {
  Future<SyncResult?>? _running;
  Timer? _later;

  @override
  SyncStatus build() {
    ref.onDispose(() => _later?.cancel());
    return const SyncStatus();
  }

  /// After « Envoyer »: the sending waits for the end of « Annuler ».
  void afterSave() {
    _later?.cancel();
    _later = Timer(
      EntryRepository.undoTime + const Duration(milliseconds: 200),
      () => unawaited(now()),
    );
    unawaited(ref.read(backgroundJobProvider).askOnce());
  }

  /// One at a time: a second call joins the first.
  Future<SyncResult?> now({bool byPerson = false}) =>
      _running ??= _run(byPerson).whenComplete(() => _running = null);

  Future<SyncResult?> _run(bool byPerson) async {
    final person = ref.read(sessionProvider);
    final kept = ref.read(keptAnswersProvider);
    if (person == null || person.ended || kept == null) return null;
    state = SyncStatus(sending: true, offline: state.offline);
    SyncResult? result;
    try {
      result = await SyncEngine(
        api: ref.read(hydraApiProvider),
        outbox: ref.read(outboxProvider),
        kept: kept,
        voices: _voices(person.token),
        network: ref.read(networkProvider),
        token: person.token,
        now: ref.read(clockProvider),
        photosOnWifi: ref.read(settingProvider).photosOnWifi,
      ).run(byPerson: byPerson);
      if (!ref.mounted) return result;
      if (result == SyncResult.mustSignIn) {
        await ref.read(sessionProvider.notifier).end();
      }
      if (result == SyncResult.done) await _clean();
    } on Object catch (e, stack) {
      // Nothing is lost: the entries still wait and are tried again.
      FlutterError.reportError(
        FlutterErrorDetails(exception: e, stack: stack, library: 'sync'),
      );
    }
    if (!ref.mounted) return result;
    state = SyncStatus(offline: result == SyncResult.offline);
    await remind();
    return result;
  }

  OfficeVoices _voices(String token) => OfficeVoices(
    ref.read(hydraApiProvider),
    ref.read(fileStoreProvider),
    token,
  );

  /// The file to play, or null when it is not here and the server does not
  /// answer.
  Future<String?> officeVoice(String entryId) async {
    final person = ref.read(sessionProvider);
    if (person == null) return null;
    try {
      return await _voices(person.token).path(entryId);
    } on HydraUnreachable {
      return null;
    } on HydraRefusal {
      return null;
    }
  }

  Future<void> _clean() => Cleaning(
    ref.read(databaseProvider),
    ref.read(fileStoreProvider),
    ref.read(clockProvider),
  ).run();

  /// Sets or removes the message of the evening.
  Future<void> remind() async {
    final Waiting waiting = await ref
        .read(entryRepositoryProvider)
        .watchWaiting()
        .first;
    if (!ref.mounted) return;
    final hour = ref.read(settingProvider).reminderHour;
    final reminder = ref.read(reminderProvider);
    if (waiting.total == 0 || hour == null) return reminder.clear();
    await reminder.set(
      nextHour(ref.read(clockProvider)(), hour),
      await ref.read(reminderWordsProvider)(waiting.total),
    );
  }
}
