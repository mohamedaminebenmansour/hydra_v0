import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/app/actions.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/capture/ports.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// The list « before saying finished » of DESIGN.md §6: no dead end.
void main() {
  Finder shutter() => find.byKey(const Key('shutter'));
  Finder send() => find.widgetWithText(FilledButton, words.send);

  testWidgets('C5: camera refused, no position, no network: it still ends', (
    tester,
  ) async {
    final phone = FakePhone();
    phone.camera.answer = CameraAnswer.refused;
    await openApp(tester, phone: phone);
    phone.network.link = Network.none;
    await tester.tap(find.text(words.work));
    await settle(tester);
    expect(find.text(words.cameraRefused), findsOneWidget);
    await tester.tap(find.text(words.withoutPhoto));
    await settle(tester);
    // Nothing said yet: the button explains instead of refusing after.
    expect(find.text(words.nothingYet), findsOneWidget);
    await typeNumber(tester, '12');
    await tester.tap(send());
    await settle(tester);
    expect(find.text(words.saved), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(find.text(words.waitingCount(1)), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('phone full: it is said, and nothing is lost after', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await tester.tap(find.text(words.work));
    await settle(tester);
    phone.files.full = true;
    await tester.tap(shutter());
    await settle(tester);
    expect(find.text(words.phoneFull), findsOneWidget);
    await tester.tap(find.text(words.withoutPhoto));
    await settle(tester);
    // The database cannot grow either.
    await tester.runAsync(
      () => phone.db.customStatement('PRAGMA query_only = ON'),
    );
    await typeNumber(tester, '12');
    await tester.tap(send());
    await settle(tester);
    expect(find.text(words.phoneFull), findsOneWidget);
    expect(find.text(words.saved), findsNothing);

    // Space again: the same page, the same number, the same button.
    phone.files.full = false;
    await tester.runAsync(
      () => phone.db.customStatement('PRAGMA query_only = OFF'),
    );
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tester.tap(send());
    await settle(tester);
    expect(find.text(words.saved), findsOneWidget);
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(phone.server.entries.values.single['quantity'], 12);
    await closeApp(tester, phone);
  });

  testWidgets('U4: leaving keeps the draft, and « Recommencer » drops it', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await tester.tap(find.text(words.work));
    await settle(tester);
    await tester.tap(shutter());
    await settle(tester);
    await typeNumber(tester, '7');
    await goBack(tester);
    await tester.tap(find.text(words.work));
    await settle(tester);
    expect(find.text('7'), findsNWidgets(2), reason: 'the number, the key');
    expect(find.text(words.draftOf('08:00')), findsOneWidget);
    await tester.tap(find.text(words.startAgain));
    await settle(tester);
    expect(shutter(), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('« Annuler » opens the same entry again', (tester) async {
    final phone = await openApp(tester);
    await tester.tap(find.text(words.problem));
    await settle(tester);
    await tester.tap(shutter());
    await settle(tester);
    await tester.tap(send());
    await settle(tester);
    await tester.tap(find.text(words.undo));
    await settle(tester);
    expect(find.text(words.problemKind), findsOneWidget);
    final mine = await tester.runAsync(
      () => phone.container.read(entryRepositoryProvider).watchMine().first,
    );
    expect(mine, isEmpty);
    await closeApp(tester, phone);
  });

  testWidgets('the camera closes after a minute without a touch', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await tester.tap(find.text(words.work));
    await settle(tester);
    expect(phone.camera.isOpen, isTrue);
    await tester.pump(const Duration(seconds: 61));
    expect(phone.camera.isOpen, isFalse);
    await tester.tap(find.text(words.cameraSleeping));
    await settle(tester);
    expect(phone.camera.isOpen, isTrue);
    await closeApp(tester, phone);
  });

  testWidgets('a button without its right is not shown', (tester) async {
    final phone = FakePhone();
    phone.server.pages[HydraPage.start] = Fetched(
      example('start-response').replaceFirst(',\n    "TICKET_WRITE"', ''),
      'v3',
    );
    await openApp(tester, phone: phone);
    expect(find.text(words.work), findsOneWidget);
    expect(find.text(words.problem), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('sign-in: offline, then the code, then the home page', (
    tester,
  ) async {
    final phone = FakePhone(person: null);
    await openApp(tester, phone: phone);
    await tester.tap(find.text(words.withPassword));
    await settle(tester);
    Finder button() => find.widgetWithText(FilledButton, words.signIn);
    await tester.enterText(find.byKey(const Key('email')), 'chef@exemple.tn');
    await tester.enterText(find.byKey(const Key('password')), 'secret');

    phone.server.signInError = const HydraUnreachable('no network');
    await tester.tap(button());
    await settle(tester);
    expect(find.text(words.offlineSignIn), findsOneWidget);

    phone.server
      ..signInError = null
      ..needsCode = true;
    await tester.tap(button());
    await settle(tester);
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tester.tap(button());
    await settle(tester);
    expect(find.text(words.hello('Chef')), findsOneWidget);
    expect(find.text(words.work), findsOneWidget);
    expect(phone.tokens.person!.token, 'token');
    await closeApp(tester, phone);
  });

  // An overflow is an error for the test: nothing may leave the screen.
  for (final (name, scale, language) in [
    ('French, larger text', 1.5, 'fr'),
    ('Arabic', 1.0, 'ar'),
    ('Arabic, larger text', 1.5, 'ar'),
    ('English', 1.0, 'en'),
    ('English, larger text', 1.5, 'en'),
  ]) {
    testWidgets('every page holds on a small phone: $name', (tester) async {
      final phone = FakePhone();
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: scale);
      final said = lookupL10n(Locale(language));
      for (final action in entryActions.where((a) => a.onHome)) {
        await tester.tap(find.text(action.label(said)));
        await settle(tester);
        if (action.camera) await tester.tap(shutter());
        await settle(tester);
        expect(find.text(said.send), findsOneWidget);
        await goBack(tester);
      }
      await tester.tap(find.byIcon(Icons.account_circle_outlined));
      await settle(tester);
      // Lower than the screen with a large text: it scrolls.
      await tester.scrollUntilVisible(find.text(said.signOut), 80);
      await goBack(tester);
      await tester.tap(find.text(said.tabMine));
      await settle(tester);
      expect(find.text(said.noEntries), findsOneWidget);
      await tester.tap(find.text(said.tabMoney));
      await settle(tester);
      await tester.ensureVisible(find.text(said.ask));
      await settle(tester);
      await tester.tap(find.text(said.ask));
      await settle(tester);
      expect(find.text(said.askMoneyAmount), findsOneWidget);
      await goBack(tester);
      await closeApp(tester, phone);
    });
  }
}
