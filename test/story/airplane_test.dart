import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/db/app_database.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/entry_state.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/sync/providers.dart';
import 'package:hydra_v0/core/sync/sync_engine.dart';

import '../../testing/drafts.dart';
import '../../testing/phone.dart';

/// The story of every day (PERFORMANCE.md §5): a day without network, then a
/// network that cuts, answers that are lost, an app closed in the middle. All
/// arrives, once.
void main() {
  test(
    '40 entries and 60 photos arrive once',
    () => _oneDay([
      for (var i = 0; i < 40; i++)
        workDraft(photos: i.isEven ? 2 : 1, at: DateTime(2026, 12, 24, 8, i)),
    ]),
  );

  test(
    'the places of the day arrive once, with their metres and their ground',
    () async {
      final sent = await _oneDay([
        for (var i = 0; i < 12; i++)
          placedDraft(
            step: 'Tranchée',
            from: i * 10,
            to: i * 10 + 10,
            at: DateTime(2026, 12, 24, 8, i),
            rock: i.isEven,
          ),
      ]);
      final metres = [
        for (final e in sent.values)
          for (final g in (e['place'] as Map)['grounds'] as List)
            (g as Map)['to'] as num,
      ];
      expect(metres..sort(), [for (var i = 1; i <= 12; i++) i * 10]);
    },
  );

  test(
    'what was asked, taken and brought arrives once (T371, T372)',
    () => _oneDay([
      for (var i = 0; i < 20; i++)
        needDraft(taken: i % 4 == 0, at: DateTime(2026, 12, 24, 8, i)),
      for (var i = 0; i < 6; i++)
        arrivalDraft(at: DateTime(2026, 12, 24, 9, i)),
    ]),
  );

  test('each day is closed once, after what was said (T374)', () async {
    final sent = await _oneDay([
      teamDraft(at: DateTime(2026, 12, 24, 7)),
      placedDraft(at: DateTime(2026, 12, 24, 9)),
      dayDraft(at: DateTime(2026, 12, 24, 17)),
    ]);
    expect(sent.values.last['day'], '2026-12-24');
  });

  test(
    '20 messages said without network arrive once',
    () => _oneDay([
      for (var i = 0; i < 20; i++)
        sayDraft(
          kind: i % 5 == 0 ? EntryKind.shared : EntryKind.message,
          at: DateTime(2026, 12, 24, 8, i),
        ),
    ]),
  );
}

/// What the server has at the end, by id.
Future<Map<String, Map<String, dynamic>>> _oneDay(
  List<EntryDraft> drafts,
) async {
  final folder = await Directory.systemTemp.createTemp('airplane');
  addTearDown(() => folder.delete(recursive: true));
  final file = File('${folder.path}/phone.db');
  FakePhone open() => FakePhone(database: AppDatabase(NativeDatabase(file)));

  var phone = open();
  phone.network.link = Network.none;
  final files = drafts.expand((d) => d.files).length;
  for (final draft in drafts) {
    await phone.container.read(entryRepositoryProvider).save(draft);
  }
  expect(
    await phone.container.read(syncProvider.notifier).now(),
    SyncResult.offline,
  );

  // The same chance each time: a failure can be played again.
  final chance = Random(7);
  final server = phone.server;
  server.onCall = (_) {
    server.loseAnswer = chance.nextInt(4) == 0;
    if (chance.nextInt(5) == 0) throw const HydraUnreachable('cut');
  };
  var openings = 0;
  while (server.files.length < files || openings < 3) {
    expect(++openings, lessThan(200), reason: 'it never ends');
    // The app is closed, then opened again: only the file remains.
    final time = phone.clock.time;
    await phone.close();
    phone = open()..clock.time = time.add(const Duration(minutes: 31));
    phone.server
      ..entries.addAll(server.entries)
      ..files.addAll(server.files)
      ..onCall = (call) {
        phone.server.loseAnswer = chance.nextInt(4) == 0;
        if (chance.nextInt(5) == 0) throw const HydraUnreachable('cut');
      };
    await phone.container.read(syncProvider.notifier).now();
    server.entries.addAll(phone.server.entries);
    server.files.addAll(phone.server.files);
  }

  phone.server
    ..onCall = ((_) {})
    ..loseAnswer = false;
  phone.clock.add(const Duration(hours: 1));
  await phone.container.read(syncProvider.notifier).now();

  expect(server.entries.keys.toSet(), {for (final d in drafts) d.id});
  expect(server.files.keys.toSet(), {
    for (final d in drafts)
      for (final f in d.files) f.id,
  });
  final mine = await phone.container
      .read(entryRepositoryProvider)
      .watchMine()
      .first;
  expect(mine, hasLength(drafts.length));
  // The office answers nothing to a day closed: received, it is finished.
  expect(
    mine.every(
      (e) =>
          e.state ==
          (e.draft.kind.isEnd ? EntryState.accepted : EntryState.sent),
    ),
    isTrue,
  );
  expect(mine.every((e) => e.filesWaiting == 0), isTrue);
  await phone.close();
  return server.entries;
}
