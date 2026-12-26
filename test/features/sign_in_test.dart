import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/capture/ports.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

/// The code shown by the office (T142 of HYDRA): no e-mail, nothing to write.
void main() {
  final fr = lookupL10n(const Locale('fr'));
  final ar = lookupL10n(const Locale('ar'));

  Future<void> touch(WidgetTester tester, String word) async {
    await tester.ensureVisible(find.text(word));
    await settle(tester);
    await tester.tap(find.text(word));
    await settle(tester);
  }

  testWidgets('the camera sees the image: one touch, and the app opens', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(person: null));
    await touch(tester, fr.scanCode);
    phone.scanner.see!('https://example.com');
    await settle(tester);
    expect(find.text(fr.scanHelp), findsOneWidget, reason: 'not our code');
    phone.scanner.see!('HYDRA-48271935');
    await settle(tester);
    expect(find.text(fr.work), findsOneWidget);
    expect(phone.scanner.see, isNull, reason: 'the camera is closed');
    expect(phone.tokens.person!.token, 'token');
    await closeApp(tester, phone);
  });

  testWidgets('the digits: the last one sends, a wrong code begins again', (
    tester,
  ) async {
    final phone = FakePhone(person: null);
    await openApp(tester, phone: phone);
    await tester.tap(find.text('العربية'));
    await settle(tester);
    await touch(tester, ar.typeCode);
    await typeNumber(tester, '00000000');
    expect(find.text(ar.codeOver), findsOneWidget);
    await typeNumber(tester, '48271935');
    expect(find.text(ar.work), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('no camera, no internet: the page says what to do', (
    tester,
  ) async {
    final phone = FakePhone(person: null);
    phone.scanner.answer = CameraAnswer.refused;
    phone.server.signInError = const HydraUnreachable('no network');
    await openApp(tester, phone: phone);
    await touch(tester, fr.scanCode);
    expect(find.text(fr.scanNoCamera), findsOneWidget);
    await touch(tester, fr.typeCode);
    await typeNumber(tester, '48271935');
    expect(find.text(fr.offlineSignIn), findsOneWidget);
    await goBack(tester);
    expect(find.text(fr.scanCode), findsOneWidget);
    expect(find.text(fr.offlineSignIn), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('no internet: the code is not typed twice', (tester) async {
    final phone = FakePhone(person: null);
    phone.server.signInError = const HydraUnreachable('no network');
    await openApp(tester, phone: phone);
    await touch(tester, fr.typeCode);
    await typeNumber(tester, '48271935');
    phone.server.signInError = null;
    await touch(tester, fr.retry);
    expect(find.text(fr.work), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('the second step is asked after the image too', (tester) async {
    final phone = FakePhone(person: null);
    phone.server.needsCode = true;
    await openApp(tester, phone: phone);
    await touch(tester, fr.scanCode);
    phone.scanner.see!('HYDRA-48271935');
    await settle(tester);
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tester.tap(find.widgetWithText(FilledButton, fr.signIn));
    await settle(tester);
    expect(find.text(fr.work), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('the camera closes alone after a minute', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(person: null));
    await touch(tester, fr.scanCode);
    await tester.pump(const Duration(seconds: 61));
    await settle(tester);
    expect(phone.scanner.see, isNull);
    expect(find.text(fr.scanCode), findsOneWidget);
    await closeApp(tester, phone);
  });

  // An overflow is an error for the test.
  for (final (language, scale) in [('fr', 1.5), ('ar', 1.5), ('en', 1.5)]) {
    testWidgets('the ways to sign in hold on a small phone: $language', (
      tester,
    ) async {
      final phone = FakePhone(person: null);
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: scale);
      final said = lookupL10n(Locale(language));
      for (final way in [said.scanCode, said.typeCode, said.withPassword]) {
        await tester.scrollUntilVisible(find.text(way), 80);
        await touch(tester, way);
        await goBack(tester);
      }
      await closeApp(tester, phone);
    });
  }
}
