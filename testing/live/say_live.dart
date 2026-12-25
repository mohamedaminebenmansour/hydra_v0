import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/app/start.dart';
import 'package:hydra_v0/core/api/http_hydra_api.dart';
import 'package:hydra_v0/core/api/providers.dart';
import 'package:hydra_v0/core/capture/captured.dart';
import 'package:hydra_v0/core/capture/providers.dart';
import 'package:hydra_v0/core/db/providers.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/entry_state.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/session/providers.dart';
import 'package:hydra_v0/core/session/token_store.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/sync/providers.dart';

import '../phone.dart';

/// The real outbox of the app against a real server: only the plugins of
/// Android are false. Played by `hydraManagmnet/frontend/e2e/stories/22-say-offline.mjs`,
/// never by GitHub: `HYDRA_URL`, `EMAIL`, `SECRET`, `SOUNDS` (a folder).
void main() {
  test('20 messages said without network, then the network', () async {
    final env = Platform.environment;
    final api = HttpHydraApi(Uri.parse(env['HYDRA_URL']!));
    final who = await api.signIn(
      email: env['EMAIL']!,
      password: env['SECRET']!,
      phoneName: 'Application',
    );
    final phone = FakePhone();
    final person = SignedIn(
      personId: who.personId,
      personName: who.personName,
      token: who.token,
    );
    final app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...appOverrides(person),
        databaseProvider.overrideWithValue(phone.db),
        hydraApiProvider.overrideWithValue(api),
        fileStoreProvider.overrideWithValue(phone.files),
        tokenStoreProvider.overrideWithValue(phone.tokens),
        networkProvider.overrideWithValue(phone.network),
        backgroundJobProvider.overrideWithValue(phone.job),
        reminderProvider.overrideWithValue(phone.reminder),
        phoneNameProvider.overrideWithValue(() async => 'Application'),
      ],
    );
    app.listen(siteProvider, (_, _) {});
    final sync = app.read(syncProvider.notifier);
    await sync.now();
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final site = app.read(siteProvider)!;

    phone.network.link = Network.none;
    final entries = app.read(entryRepositoryProvider);
    final sounds = Directory(env['SOUNDS']!).listSync().whereType<File>();
    final said = <String>{};
    for (final sound in sounds) {
      final id = EntryRepository.newId();
      said.add(id);
      await entries.save(
        EntryDraft(
          id: id,
          kind: EntryKind.message,
          siteId: site.id,
          capturedAt: DateTime.now(),
          files: [
            CapturedFile(
              id: EntryRepository.newId(),
              kind: MediaKind.voice,
              path: sound.path,
              sha256: '${sha256.convert(sound.readAsBytesSync())}',
            ),
          ],
        ),
      );
    }
    await sync.now();
    // This person has said other things today, on another phone.
    Future<Iterable<Entry>> read() async => (await entries.watchMine().first)
        .where((e) => said.contains(e.draft.id));
    var mine = await read();
    expect(mine.where((e) => e.state == EntryState.saved), hasLength(20));

    phone.network.link = Network.mobile;
    // « Annuler » stays five seconds.
    await Future<void>.delayed(const Duration(seconds: 6));
    await sync.now(byPerson: true);
    mine = await read();
    expect(
      mine.where((e) => e.state == EntryState.sent && e.filesWaiting == 0),
      hasLength(20),
    );
    app.dispose();
    await phone.db.close();
  });
}
