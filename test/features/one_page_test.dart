import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/drafts.dart';
import '../../testing/fakes.dart';
import '../../testing/phone.dart';

final words = L10nFr();

/// T370: « Travail » on one page. The place is proposed where the person
/// stands, and the button says what it sends.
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

  /// Yesterday, on the first line: Pose, up to P1 + 60 m.
  Future<FakePhone> afterYesterday(
    WidgetTester tester, {
    double textScale = 1,
    String language = 'fr',
    bool twoLines = false,
    String step = 'Pose',
  }) async {
    final phone = FakePhone(places: true);
    if (twoLines) {
      final all = jsonDecode(example('places-response')) as Map;
      final lines = ((all['sites'] as List).single as Map)['lines'] as List;
      final second = jsonDecode(jsonEncode(lines.single)) as Map
        ..['id'] = '00000000-0000-4000-8000-0000000000d2'
        ..['name'] = 'Conduite 2';
      for (final p in second['points'] as List) {
        (p as Map)['lng'] = 10.18005;
      }
      lines.add(second);
      phone.server.pages[HydraPage.places] = Fetched(jsonEncode(all), 'v2');
    }
    await tester.runAsync(() async {
      await chooseLanguage(phone.db, language);
      await phone.container
          .read(entryRepositoryProvider)
          .save(placedDraft(step: step, to: 60));
    });
    phone.location.stands = FakeLocation.at(36.8009, 10.18);
    // The places of the morning, then no network all day.
    phone.clock.add(EntryRepository.undoTime);
    await openApp(tester, phone: phone, textScale: textScale);
    phone.network.link = Network.none;
    return phone;
  }

  Future<Map<String, dynamic>?> place(
    WidgetTester tester,
    FakePhone phone,
  ) async =>
      (await tester.runAsync(
            () =>
                phone.container.read(entryRepositoryProvider).watchMine().first,
          ))!.first.draft.toServer()['place']
          as Map<String, dynamic>?;

  testWidgets('the same line and step as yesterday: 3 touches', (tester) async {
    final phone = await afterYesterday(tester);
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    expect(find.text(words.hereSend('40 m')), findsOneWidget);
    expect(find.text(words.hereFound), findsOneWidget);
    await touch(tester, find.text(words.hereSend('40 m')));
    expect(touches, 3);
    expect(find.text(words.saved), findsOneWidget);
    expect(await place(tester, phone), {
      'lineId': lineId,
      'step': 'Pose',
      'fromPk': 60,
      'toPk': 100,
      'pictured': true,
    });
    await closeApp(tester, phone);
  });

  testWidgets('near two lines it asks: 4 touches', (tester) async {
    final phone = await afterYesterday(tester, twoLines: true);
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    expect(find.text(words.hereMany), findsOneWidget);
    expect(find.text(words.send), findsOneWidget, reason: 'nothing proposed');
    await touch(tester, find.text('Conduite 1'));
    await touch(tester, find.text(words.hereSend('40 m')));
    expect(touches, 4);
    expect((await place(tester, phone))!['lineId'], lineId);
    await closeApp(tester, phone);
  });

  testWidgets('« Sans endroit » is respected; another choice changes the '
      'button', (tester) async {
    final phone = await afterYesterday(tester);
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeHowFar));
    await touch(tester, find.widgetWithText(ListTile, 'P1 + 80 m'));
    expect(find.text(words.send), findsOneWidget);
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, find.widgetWithText(ListTile, words.placeNone));
    expect(find.text(words.send), findsOneWidget);
    expect(find.text(words.hereOne), findsNothing);
    await touch(tester, find.text(words.send));
    expect(await place(tester, phone), isNull);
    await closeApp(tester, phone);
  });

  testWidgets('no position: like before, it is asked', (tester) async {
    final phone = await afterYesterday(tester);
    phone.location.stands = FakeLocation.at(36.8009, 10.18, accuracyM: 80);
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    expect(find.text(words.placeAgain), findsOneWidget);
    expect(find.text(words.send), findsOneWidget);
    await closeApp(tester, phone);
  });

  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = await afterYesterday(
        tester,
        textScale: 1.5,
        language: language,
        step: 'Tranchée',
      );
      final said = lookupL10n(Locale(language));
      await touch(tester, find.text(said.work));
      await touch(tester, shutter());
      expect(find.text(said.hereSend(said.placeMetres(40))), findsOneWidget);
      await touch(tester, find.text(said.groundBoth));
      await touch(
        tester,
        find.text(said.groundPiece(said.placeMetres(60), said.placeMetres(68))),
      );
      await touch(tester, find.text(said.groundSandRock));
      expect(find.text(said.hereSend(said.placeMetres(40))), findsOneWidget);
      await closeApp(tester, phone);
    });
  }
}
