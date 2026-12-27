import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// T259, T276, T277: how far the work came, a problem at its place, and the
/// voice of the owner, all without internet.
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

  Finder shutter() => find.byKey(const Key('shutter'));
  Finder send() => find.widgetWithText(FilledButton, words.send);
  Finder row(String text) => find.widgetWithText(ListTile, text);

  Future<Entry> saved(WidgetTester tester, FakePhone phone) async =>
      (await tester.runAsync(
        () => phone.container.read(entryRepositoryProvider).watchMine().first,
      ))!.first;

  testWidgets('« Jusqu\'où ? »: 7 touches, then 5 like the last time', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    phone.network.link = Network.none;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, row('Conduite 1'));
    // The step asks « jusqu'où » by itself.
    await touch(tester, find.text('Pose'));
    expect(find.text(words.placeHole('P1 + 20 m', 'P1 + 40 m')), findsOne);
    await touch(tester, row('P2'));
    await touch(tester, send());
    expect(touches, 7);
    var place = (await saved(tester, phone)).draft.toServer()['place'];
    expect(place, {
      'lineId': lineId,
      'step': 'Pose',
      'fromPk': 60,
      'toPk': 100,
      'pictured': true,
    });

    touches = 0;
    phone.clock.add(const Duration(hours: 3));
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeAgain));
    expect(find.textContaining(words.placeFrom('P2')), findsOneWidget);
    await touch(tester, row('P2 + 20 m'));
    // The road is there: said before leaving.
    expect(find.textContaining('Traversée de route'), findsOneWidget);
    await touch(tester, send());
    expect(touches, 5);
    place = (await saved(tester, phone)).draft.toServer()['place'];
    expect((place as Map)['fromPk'], 100);
    expect(place['toPk'], 120);
    await closeApp(tester, phone);
  });

  testWidgets('a place begun and not finished says what is missing', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, row('Conduite 1'));
    expect(find.text(words.placeNeeds), findsOneWidget);
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, row(words.placeNone));
    expect(find.text(words.placeNeeds), findsNothing);
    await touch(tester, send());
    expect((await saved(tester, phone)).draft.place, isNull);
    await closeApp(tester, phone);
  });

  testWidgets('a step of a piece: 6, and what is missing before the concrete', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    phone.network.link = Network.none;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, row('Réservoir exemple — Radier'));
    expect(find.text(words.stepSteel), findsNothing, reason: 'already done');
    await touch(tester, find.text(words.stepPour));
    expect(find.text(words.placeSteelPhoto), findsOneWidget);
    await touch(tester, send());
    expect(touches, 6);
    final draft = (await saved(tester, phone)).draft;
    expect(draft.toServer()['place'], {
      'pieceId': pieceId,
      'step': 'POUR',
      'pictured': true,
    });
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    await touch(tester, find.text(words.tabMine));
    expect(find.textContaining('Radier, ${words.stepPour}'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('a problem at its place: on a line where the work is, or on a '
      'piece', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    phone.network.link = Network.none;
    await touch(tester, find.text(words.problem));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeOfProblem));
    await touch(tester, row('Conduite 1'));
    expect(find.text('P1 + 60 m'), findsOneWidget);
    expect(find.textContaining('Eau au fond'), findsOneWidget);
    await touch(tester, send());
    expect(touches, 5);
    expect((await saved(tester, phone)).draft.toServer()['place'], {
      'lineId': lineId,
      'fromPk': 60,
      'toPk': 60,
    });

    phone.clock.add(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    await touch(tester, find.text(words.problem));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeOfProblem));
    await touch(tester, row('Réservoir exemple — Voile 1'));
    expect(find.textContaining('Eau dans le sol'), findsOneWidget);
    await touch(tester, send());
    final place = (await saved(tester, phone)).draft.toServer()['place'];
    expect((place as Map).keys, ['pieceId']);
    await closeApp(tester, phone);
  });

  testWidgets('the voice of the owner plays without internet, then the bar '
      'goes', (tester) async {
    final phone = FakePhone(places: true);
    phone.server.voices[messageId] = [1];
    await openApp(tester, phone: phone);
    expect(find.text(words.leftWaits(1)), findsOneWidget);
    // The sound comes just after the words.
    await settle(tester);
    phone.network.link = Network.none;
    phone.server.voices.clear();
    await touch(tester, find.text(words.leftWaits(1)));
    expect(find.text('Gérant Exemple'), findsOneWidget);
    expect(find.text(words.leftNew), findsOneWidget);
    await touch(tester, find.text(words.leftListen));
    expect(phone.speaker.played, hasLength(1));
    expect(find.text(words.messageHeard), findsOneWidget);
    await goBack(tester);
    expect(find.text(words.leftWaits(1)), findsNothing);
    await touch(tester, find.text(words.tabMine));
    await touch(tester, find.text(words.leftShort));
    expect(find.text('Gérant Exemple'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('a server of before: no question about the place', (
    tester,
  ) async {
    final phone = FakePhone();
    phone.server.unknownPages.add(HydraPage.places);
    await openApp(tester, phone: phone);
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    expect(find.text(words.placeTitle), findsNothing);
    await touch(tester, send());
    expect(touches, 3);
    await closeApp(tester, phone);
  });

  // An overflow is an error for the test.
  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = FakePhone(places: true);
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: 1.5);
      final said = lookupL10n(Locale(language));
      await touch(tester, find.text(said.leftWaits(1)));
      expect(find.text(said.leftListen), findsOneWidget);
      await goBack(tester);
      await touch(tester, find.text(said.work));
      await touch(tester, shutter());
      await touch(tester, find.text(said.placeTitle));
      await touch(tester, find.byType(ListTile));
      await touch(tester, find.textContaining('Remblai'));
      await touch(tester, find.byType(ListTile));
      expect(find.text(said.placeNeeds), findsNothing);
      await closeApp(tester, phone);
    });
  }
}
