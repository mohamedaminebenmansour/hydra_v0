import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/l10n/languages.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/ui/buttons.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();
const thing = "Tuyau d'essai";

/// T371: « Matériel », one button with three pictures.
void main() {
  var touches = 0;
  setUp(() => touches = 0);

  Future<void> touch(WidgetTester tester, Finder finder) async {
    touches++;
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
  }

  Finder send() => find.widgetWithText(FilledButton, words.send);

  Future<Map<String, dynamic>> saved(
    WidgetTester tester,
    FakePhone phone,
  ) async => (await tester.runAsync(
    () => phone.container.read(entryRepositoryProvider).watchMine().first,
  ))!.first.draft.toServer();

  testWidgets('five buttons, « Matériel » in the place of « Livraison »', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    expect(find.byType(BigTile), findsNWidgets(5));
    expect(find.text(words.delivery), findsNothing);
    await touch(tester, find.text(words.material));
    expect(find.byType(BigTile), findsNWidgets(3));
    await closeApp(tester, phone);
  });

  testWidgets('a server of before keeps « Livraison »', (tester) async {
    final phone = await openApp(tester);
    expect(find.byType(BigTile), findsNWidgets(5));
    expect(find.text(words.delivery), findsOneWidget);
    expect(find.text(words.material), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('« Il me faut » in 4 touches and a number, without network; the '
      'answer of the office in « Mes envois »', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    phone.network.link = Network.none;
    await touch(tester, find.text(words.material));
    await touch(tester, find.text(words.need));
    expect(find.text(words.needNothing), findsOneWidget);
    await touch(tester, find.text(thing));
    await typeNumber(tester, '100');
    await touch(tester, send());
    expect(touches, 4);
    expect(find.text(words.saved), findsOneWidget);
    // The network comes back; the answer of the first sending is lost.
    phone.network.link = Network.wifi;
    phone.server.loseAnswer = true;
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    phone.server.loseAnswer = false;
    final entry = phone.server.entries.values.single;
    expect(entry['kind'], 'NEED');
    expect((entry['quantity'], entry['uom']), (100, 'ML'));
    expect((entry['need'] as Map)['kind'], 'MATERIAL');
    expect((entry['need'] as Map)['words'], thing);
    expect(entry['position'], isNotNull);
    phone.clock.add(const Duration(minutes: 31));
    phone.server.pages[HydraPage.mine] = Fetched(
      jsonEncode({
        'items': [
          {
            'id': entry['id'],
            'kind': 'NEED',
            'projectId': siteId,
            'state': 'ACCEPTED',
            'stateLabel': 'Magasinier Exemple prépare',
            'step': 'SERVE',
            'capturedAt': entry['capturedAt'],
            'article': thing,
            'quantity': 100,
            'uom': 'ML',
            'files': <String>[],
          },
        ],
      }),
      'm1',
    );
    await touch(tester, find.text(words.sendNow));
    expect(phone.server.entries, hasLength(1));
    await touch(tester, find.text(words.tabMine));
    expect(find.text('Magasinier Exemple prépare'), findsOneWidget);
    expect(find.textContaining('${words.need} · $thing'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('people, urgent, for tomorrow', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    await touch(tester, find.text(words.material));
    await touch(tester, find.text(words.need));
    await touch(tester, find.text(words.needPeople));
    await touch(tester, find.text(words.needWhich));
    await touch(tester, find.widgetWithText(ListTile, 'Maçon'));
    await typeNumber(tester, '2');
    await touch(tester, find.text(words.needTomorrow));
    await touch(tester, find.text(words.needUrgent));
    await touch(tester, send());
    final entry = await saved(tester, phone);
    expect(entry['need'], {
      'kind': 'PEOPLE',
      'words': 'Maçon',
      'neededOn': '2026-12-25',
      'urgent': true,
    });
    await closeApp(tester, phone);
  });

  testWidgets('« J\'ai pris »: the same, already served', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    await touch(tester, find.text(words.material));
    await touch(tester, find.text(words.needTook));
    expect(find.text(words.needPeople), findsNothing);
    await touch(tester, find.text(thing));
    expect(find.text(words.needUrgent), findsNothing);
    await typeNumber(tester, '12');
    await touch(tester, send());
    expect(touches, 4);
    final entry = await saved(tester, phone);
    expect(entry['kind'], 'NEED');
    expect((entry['need'] as Map)['taken'], isTrue);
    await closeApp(tester, phone);
  });

  testWidgets('« Autre chose » said with the voice', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    await touch(tester, find.text(words.material));
    await touch(tester, find.text(words.need));
    await touch(tester, find.text(words.needOther));
    expect(tester.widget<FilledButton>(send()).onPressed, isNull);
    await tester.scrollUntilVisible(find.text(words.voiceAdd), 80);
    await touch(tester, find.text(words.voiceAdd));
    await touch(tester, send());
    expect(find.text(words.saved), findsOneWidget);
    expect((await saved(tester, phone))['files'], 1);
    await closeApp(tester, phone);
  });

  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = FakePhone(site: true);
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: 1.5);
      final said = lookupL10n(Locale(language));
      for (final page in [said.need, said.needTook]) {
        await seeOnHome(tester, said.material);
        await touch(tester, find.text(said.material));
        await touch(tester, find.text(page));
        await touch(tester, find.text(said.own(thing)));
        expect(find.text(said.needHowMany), findsOneWidget);
        await goBack(tester);
      }
      await closeApp(tester, phone);
    });
  }
}
