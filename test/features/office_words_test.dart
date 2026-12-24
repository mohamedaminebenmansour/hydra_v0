import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/ui/pictures.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

/// What the office writes, understood by a person who does not read French.
void main() {
  final fr = lookupL10n(const Locale('fr'));
  final ar = lookupL10n(const Locale('ar'));
  final en = lookupL10n(const Locale('en'));

  /// The entry of the example, refused by the office.
  Fetched refused(Map<String, dynamic> answer) {
    final page = jsonDecode(example('mine-response')) as Map<String, dynamic>;
    final line = (page['items'] as List).first as Map<String, dynamic>;
    page['items'] = [
      {...line, 'state': 'REFUSED', 'result': null, ...answer},
    ];
    return Fetched(jsonEncode(page), 'refused');
  }

  Future<FakePhone> open(
    WidgetTester tester,
    String language,
    Map<String, dynamic>? answer,
  ) async {
    final phone = FakePhone();
    phone.clock.time = DateTime.utc(2026, 12, 24, 12);
    if (answer != null) {
      phone.server.pages[HydraPage.mine] = refused(answer);
      phone.server.voices['00000000-0000-4000-8000-000000000011'] = [1];
    }
    await tester.runAsync(() => chooseLanguage(phone.db, language));
    return openApp(tester, phone: phone);
  }

  Finder picture(Pic pic) =>
      find.byWidgetPredicate((w) => w is Picture && w.pic == pic);

  const spoken = {
    'reason': 'Quantité à revoir : R1 fait 12 m',
    'reasonCode': 'QUANTITY',
    'reasonNote': 'R1 fait 12 m',
    'reasonVoice': true,
  };

  testWidgets('a refusal: picture, own language, and the voice without '
      'internet', (tester) async {
    final phone = await open(tester, 'ar', spoken);
    await tester.tap(find.text(ar.tabMine));
    await settle(tester);
    expect(find.text(ar.refuseQuantity), findsOneWidget);
    expect(find.textContaining('Quantité'), findsNothing);
    expect(find.textContaining('R1 fait 12 m'), findsOneWidget);
    expect(picture(Pic.count), findsOneWidget);

    phone.network.link = Network.none;
    phone.server.voices.clear();
    await tester.ensureVisible(find.text(ar.officeVoice));
    await tester.tap(find.text(ar.officeVoice));
    await settle(tester);
    expect(phone.speaker.played, hasLength(1));
    await closeApp(tester, phone);
  });

  testWidgets('a voice that did not come yet says it needs internet', (
    tester,
  ) async {
    final phone = await open(tester, 'fr', spoken);
    phone.files.kept.clear();
    phone.server.onCall = (_) => throw const HydraUnreachable('cut');
    await tester.tap(find.text(fr.tabMine));
    await settle(tester);
    await tester.ensureVisible(find.text(fr.officeVoice));
    await tester.tap(find.text(fr.officeVoice));
    await settle(tester);
    expect(find.text(fr.officeVoiceLater), findsOneWidget);
    expect(phone.speaker.played, isEmpty);
    await closeApp(tester, phone);
  });

  testWidgets('a reason of a newer server keeps the words of the office', (
    tester,
  ) async {
    final phone = await open(tester, 'en', {
      'reason': 'Nouvelle raison',
      'reasonCode': 'NEW_ONE',
    });
    await tester.tap(find.text(en.tabMine));
    await settle(tester);
    expect(find.textContaining('Nouvelle raison'), findsOneWidget);
    expect(find.text(en.officeVoice), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('trades have their picture and their name', (tester) async {
    final phone = await open(tester, 'en', null);
    await tester.tap(find.text(en.team));
    await settle(tester);
    expect(find.text('Mason'), findsOneWidget);
    expect(picture(Pic.mason), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('an article: the kind of work, and its exact name under it', (
    tester,
  ) async {
    final phone = await open(tester, 'ar', null);
    await tester.tap(find.text(ar.work));
    await settle(tester);
    await tester.tap(find.byKey(const Key('shutter')));
    await settle(tester);
    await tester.ensureVisible(find.text(ar.articleChoose));
    await tester.tap(find.text(ar.articleChoose));
    await settle(tester);
    expect(find.text(ar.workLayPipe), findsOneWidget);
    await tester.tap(find.text(ar.workLayPipe));
    await settle(tester);
    expect(find.text(ar.workLayPipe), findsOneWidget);
    expect(find.textContaining("Tuyau d'essai"), findsOneWidget);
    expect(picture(Pic.layPipe), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('the money on its way is said in the chosen language', (
    tester,
  ) async {
    final phone = FakePhone();
    phone.server.pages[HydraPage.mine] = Fetched(
      example('mine-response'),
      'v1',
    );
    await tester.runAsync(() => chooseLanguage(phone.db, 'en'));
    await openApp(tester, phone: phone);
    await tester.tap(find.text(en.tabMine));
    await settle(tester);
    await tester.scrollUntilVisible(find.text(en.moneyComing), 200);
    expect(find.text(en.moneyComing), findsOneWidget);
    await closeApp(tester, phone);
  });
}
