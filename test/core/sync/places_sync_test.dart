import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry_place.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/form/place_choice.dart';
import 'package:hydra_v0/core/session/heard_voices.dart';
import 'package:hydra_v0/core/session/providers.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/sync/providers.dart';
import 'package:hydra_v0/core/sync/sync_engine.dart';

import '../../../testing/drafts.dart';
import '../../../testing/phone.dart';

/// Where the work is, and the voices of the map, without internet.
void main() {
  late FakePhone phone;

  setUp(() {
    phone = FakePhone(places: true);
    phone.server.voices[messageId] = [1];
  });
  tearDown(() => phone.close());

  Future<SyncResult?> sync() =>
      phone.container.read(syncProvider.notifier).now();
  HeardVoices heard() => phone.container.read(heardVoicesProvider);

  test('a voice left for me comes at once, and only once', () async {
    expect(await sync(), SyncResult.done);
    expect(phone.files.kept, contains('media/answer-$messageId'));
    phone.server.voices.clear();
    expect(await sync(), SyncResult.done);
  });

  test('played without internet: said to the server later, once', () async {
    await sync();
    phone.network.link = Network.none;
    await heard().played(messageId);
    await heard().played(messageId);
    expect(await sync(), SyncResult.offline);
    expect(phone.server.heard, isEmpty);
    phone.network.link = Network.wifi;
    await sync();
    await sync();
    expect(phone.server.heard, [messageId]);
    expect((await heard().read()).played, {messageId});
  });

  test('a server of before: no place, and everything else works', () async {
    phone.server.unknownPages.add(HydraPage.places);
    await heard().played(messageId);
    await phone.container.read(entryRepositoryProvider).save(workDraft());
    phone.clock.add(EntryRepository.undoTime);
    expect(await sync(), SyncResult.done);
    expect(phone.server.entries, hasLength(1));
    expect((await heard().read()).toSay, isEmpty);
    final kept = phone.container.read(keptAnswersProvider)!;
    expect(await kept.places(), isNull);
  });

  test('two entries on one line without internet follow each other', () async {
    await sync();
    phone.container
      ..listen(saidHereProvider, (_, _) {})
      ..listen(lastLineProvider(siteId), (_, _) {});
    phone.network.link = Network.none;
    const place = EntryPlace(name: 'Conduite 1', lineId: lineId, step: 'Pose');
    final entries = phone.container.read(entryRepositoryProvider);
    await entries.save(
      workDraft(
        at: phone.clock.time,
      ).copyWith(place: () => place.between(60, 90)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final said = phone.container.read(saidHereProvider);
    final places = await phone.container.read(placesProvider.future);
    final step = places!.site(siteId)!.line(lineId)!.step('Pose')!;
    expect(nextOn(step, lineId, said), 90);
    expect(phone.container.read(lastLineProvider(siteId))?.step, 'Pose');
  });
}
