import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/hydra_api.dart';
import '../api/providers.dart';
import '../capture/providers.dart';
import '../db/providers.dart';
import '../entries/entry.dart';
import '../entries/entry_repository.dart';
import '../entries/providers.dart';
import '../session/heard_voices.dart';
import '../session/kept_answers.dart';
import '../session/news_choice.dart';
import '../session/providers.dart';
import '../session/token_store.dart';
import 'background_job.dart';
import 'cleaning.dart';
import 'his_pages.dart';
import 'network_port.dart';
import 'office_news.dart';
import 'office_voices.dart';
import 'outbox.dart';
import 'phone_state.dart';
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

/// The same for the news of the office.
final newsWordsProvider =
    Provider<Future<ReminderWords> Function(OfficeNews news)>(
      (ref) => throw UnimplementedError('given by app/start.dart'),
    );

/// The person looks at the app: nothing to tell him, he sees it.
final appVisibleProvider = Provider<bool Function()>(
  (ref) =>
      () => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
);

final outboxProvider = Provider<Outbox>(
  (ref) => Outbox(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
    ref.watch(personIdProvider) ?? '',
  ),
);

final phoneStateProvider = Provider<PhoneStateTeller>(
  (ref) => PhoneStateTeller(
    db: ref.watch(databaseProvider),
    outbox: ref.watch(outboxProvider),
    api: ref.watch(hydraApiProvider),
    facts: ref.watch(factsProvider),
    now: ref.watch(clockProvider),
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
    if (person.his) return _readHis(person, kept);
    state = SyncStatus(sending: true, offline: state.offline);
    SyncResult? result;
    try {
      final engine = SyncEngine(
        api: ref.read(hydraApiProvider),
        outbox: ref.read(outboxProvider),
        kept: kept,
        voices: _voices(person.token),
        heard: ref.read(heardVoicesProvider),
        network: ref.read(networkProvider),
        state: ref.read(phoneStateProvider),
        token: person.token,
        now: ref.read(clockProvider),
        photosOnWifi: ref.read(settingProvider).photosOnWifi,
      );
      result = await engine.run(byPerson: byPerson);
      if (ref.mounted) await _tell(engine.news);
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

  /// The phone of a subcontractor asks his own page and nothing else (T381).
  Future<SyncResult> _readHis(SignedIn person, KeptAnswers kept) async {
    state = SyncStatus(sending: true, offline: state.offline);
    final result = await readHis(
      ref.read(hydraApiProvider),
      kept,
      person.token,
    );
    if (!ref.mounted) return result;
    if (result == SyncResult.mustSignIn) {
      await ref.read(sessionProvider.notifier).end();
    }
    if (ref.mounted) state = SyncStatus(offline: result == SyncResult.offline);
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

  /// « Une question du bureau vous attend. » (T184): never a name nor an
  /// amount, at the hours of the company, only for who said yes.
  Future<void> _tell(List<OfficeNews> news) async {
    final person = ref.read(personIdProvider);
    if (person == null) return;
    final hours = ref.read(startProvider).value?.news;
    final yes =
        hours != null && await wantsNews(ref.read(databaseProvider), person);
    if (!ref.mounted) return;
    final reminder = ref.read(reminderProvider);
    if (!yes || ref.read(appVisibleProvider)()) {
      await reminder.clearNews();
    } else if (news.isNotEmpty) {
      news.sort((a, b) => a.index.compareTo(b.index));
      final now = ref.read(clockProvider)();
      final at = openingAfter(now, hours);
      await reminder.news(
        at == now ? null : at,
        await ref.read(newsWordsProvider)(news.first),
      );
    }
    if (!ref.mounted) return;
    final waits = yes && await ref.read(outboxProvider).waitsForOffice();
    if (!ref.mounted) return;
    await ref.read(backgroundJobProvider).lookOften(on: waits);
  }

  /// The yes or the no of this person. False: Android refused.
  Future<bool> chooseNews({required bool yes}) async {
    final person = ref.read(personIdProvider);
    if (person == null) return false;
    final allowed = !yes || await ref.read(reminderProvider).allowed();
    await keepNewsChoice(
      ref.read(databaseProvider),
      person,
      yes: yes && allowed,
    );
    if (ref.mounted) await _tell(const []);
    return allowed;
  }

  /// Nobody is woken at night, so nothing is asked at night.
  bool get closedNow {
    final hours = ref.read(startProvider).value?.news;
    final now = ref.read(clockProvider)();
    return hours == null || openingAfter(now, hours) != now;
  }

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
