import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/api/models/entry_answers.dart';
import 'package:hydra_v0/core/capture/captured.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/entry_state.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/session/providers.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/backoff.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/sync/providers.dart';
import 'package:hydra_v0/core/sync/reminder.dart';
import 'package:hydra_v0/core/sync/sync_engine.dart';

import '../../../testing/drafts.dart';
import '../../../testing/phone.dart';

void main() {
  late FakePhone phone;
  late EntryRepository entries;

  setUp(() {
    phone = FakePhone();
    entries = phone.container.read(entryRepositoryProvider);
  });
  tearDown(() => phone.close());

  Future<SyncResult?> send({bool byPerson = false}) =>
      phone.container.read(syncProvider.notifier).now(byPerson: byPerson);
  Future<List<Entry>> mine() => entries.watchMine().first;
  void afterUndo() => phone.clock.add(EntryRepository.undoTime);

  test(
    'nothing leaves during « Annuler », even when the person insists',
    () async {
      await entries.save(workDraft());
      await send(byPerson: true);
      expect(phone.server.entries, isEmpty);
      afterUndo();
      await send();
      expect(phone.server.entries, hasLength(1));
      expect(phone.server.files, hasLength(1));
      expect((await mine()).single.state, EntryState.sent);
    },
  );

  test('one bad entry never stops the others', () async {
    final bad = workDraft();
    final good = workDraft();
    await entries.save(bad);
    await entries.save(good);
    afterUndo();
    phone.server.judge = (e) => e['id'] == bad.id
        ? EntryResult(
            id: bad.id,
            state: 'rejected',
            message: 'Choisissez un chantier.',
          )
        : null;
    await send();
    final states = {for (final e in await mine()) e.draft.id: e};
    expect(states[good.id]!.state, EntryState.sent);
    expect(states[bad.id]!.state, EntryState.stopped);
    expect(states[bad.id]!.reason, 'Choisissez un chantier.');
    // Its photo does not leave without its entry, and nothing blocks.
    expect(phone.server.files.keys, [good.files.single.id]);
  });

  test('voices leave before photos', () async {
    final draft = workDraft(photos: 2);
    const voice = CapturedFile(
      id: 'voice',
      kind: MediaKind.voice,
      path: 'media/voice.m4a',
      sha256: 'x',
    );
    await entries.save(draft.copyWith(files: [...draft.files, voice]));
    afterUndo();
    await send();
    expect(phone.server.files.keys.first, 'voice');
    expect(phone.server.files['voice']!.kind, 'VOICE');
  });

  test('photos wait for the Wi-Fi when the company says so', () async {
    phone.server.pages[HydraPage.start] = Fetched(
      example(
        'start-response',
      ).replaceFirst('"photosOnWifi": false', '"photosOnWifi": true'),
      'v2',
    );
    phone.network.link = Network.mobile;
    phone.container.listen(startProvider, (_, _) {});
    await send();
    await pumpEventQueue();
    await entries.save(workDraft());
    afterUndo();
    await send();
    expect(phone.server.entries, hasLength(1));
    expect(phone.server.files, isEmpty);
    // « Envoyer » is the person's choice.
    await send(byPerson: true);
    expect(phone.server.files, hasLength(1));
  });

  test('a photo refused five times is « À revoir » and holds nobody', () async {
    final bad = workDraft();
    await entries.save(bad);
    phone.server.refusedFiles.add(bad.files.single.id);
    afterUndo();
    for (var i = 0; i < 5; i++) {
      await send();
      phone.clock.add(const Duration(hours: 1));
    }
    expect((await mine()).single.hasStuckFile, isTrue);
    final good = workDraft();
    await entries.save(good);
    afterUndo();
    await send();
    expect(phone.server.files.keys, [good.files.single.id]);

    phone.server.refusedFiles.clear();
    await phone.container.read(outboxProvider).retryFiles(bad.id);
    await send();
    expect(phone.server.files, hasLength(2));
  });

  test('no network never counts as a refused photo', () async {
    await entries.save(workDraft());
    afterUndo();
    phone.server.onCall = (call) {
      if (call > 1) throw const HydraUnreachable('cut');
    };
    for (var i = 0; i < 8; i++) {
      expect(await send(), SyncResult.offline);
      phone.clock.add(const Duration(hours: 1));
    }
    expect((await mine()).single.hasStuckFile, isFalse);
    expect((await mine()).single.filesWaiting, 1);
  });

  test('a stopped phone keeps its entries and asks to sign in', () async {
    await entries.save(workDraft());
    afterUndo();
    phone.server.stoppedToken = 'token';
    expect(await send(), SyncResult.mustSignIn);
    expect(phone.container.read(sessionProvider)!.ended, isTrue);
    expect((await mine()).single.state, EntryState.saved);

    phone.server.stoppedToken = null;
    await phone.container.read(sessionProvider.notifier).signIn('a', 'b', null);
    await send();
    expect(phone.server.entries, hasLength(1));
  });

  test('another person on the phone neither sees nor sends them', () async {
    await entries.save(workDraft());
    afterUndo();
    final other = EntryRepository(
      phone.db,
      phone.files,
      phone.clock.now,
      'somebody else',
    );
    expect(await other.watchMine().first, isEmpty);
    await phone.container.read(sessionProvider.notifier).signOut();
    expect(await send(), isNull);
    expect(phone.server.entries, isEmpty);
  });

  test(
    'the answer of the office arrives, with the entries of another phone',
    () async {
      phone.server.pages[HydraPage.mine] = Fetched(
        example('mine-response'),
        '1',
      );
      await send();
      final byState = {for (final e in await mine()) e.state: e};
      expect(byState[EntryState.accepted]!.result, '38 ML');
      expect(byState[EntryState.accepted]!.articleLabel, contains("Tuyau"));
      expect(byState[EntryState.sent]!.stateLabel, 'Ouvert');
    },
  );

  test('photos leave the phone after seven days, only when received', () async {
    final sent = workDraft();
    await entries.save(sent);
    phone.files.kept.add(sent.files.single.path);
    afterUndo();
    await send();
    phone.clock.add(const Duration(days: 8));
    final waiting = workDraft();
    await entries.save(waiting);
    phone.files.kept.add(waiting.files.single.path);
    await send();
    expect(phone.files.kept, {waiting.files.single.path});
  });

  test('the reminder is set while something waits, then removed', () async {
    await chooseLanguage(phone.db, 'fr');
    await entries.save(workDraft());
    afterUndo();
    phone.network.link = Network.none;
    await send();
    expect(phone.reminder.at, DateTime(2026, 12, 24, 18));
    expect(phone.reminder.body, startsWith('2 envois'));
    phone.network.link = Network.wifi;
    await send();
    expect(phone.reminder.at, isNull);
  });

  test('30 s, 1 min, 2 min … 30 min', () {
    expect(waitAfter(1), const Duration(seconds: 30));
    expect(waitAfter(2), const Duration(minutes: 1));
    expect(waitAfter(3), const Duration(minutes: 2));
    expect(waitAfter(7), const Duration(minutes: 30));
    expect(waitAfter(99), const Duration(minutes: 30));
    expect(nextHour(DateTime(2026, 12, 31, 18), 18), DateTime(2027, 1, 1, 18));
  });
}
