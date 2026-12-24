import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

/// French, Arabic, English: one at a time, the page turned over in Arabic.
void main() {
  final fr = lookupL10n(const Locale('fr'));
  final ar = lookupL10n(const Locale('ar'));
  final en = lookupL10n(const Locale('en'));

  testWidgets('the switch of the home page changes every word at once', (
    tester,
  ) async {
    final phone = await openApp(tester);
    double x(String word) => tester.getCenter(find.text(word)).dx;
    expect(x(fr.work), lessThan(x(fr.delivery)));
    await changeLanguage(tester, 'العربية');
    expect(find.text(fr.work), findsNothing);
    expect(x(ar.work), greaterThan(x(ar.delivery)), reason: 'right to left');
    await changeLanguage(tester, 'English');
    expect(x(en.work), lessThan(x(en.delivery)));
    await closeApp(tester, phone);
  });

  testWidgets('in Arabic the number keys stay like those of a telephone', (
    tester,
  ) async {
    final phone = FakePhone();
    await tester.runAsync(() => chooseLanguage(phone.db, 'ar'));
    await openApp(tester, phone: phone);
    await tester.tap(find.text(ar.work));
    await settle(tester);
    await tester.tap(find.byKey(const Key('shutter')));
    await settle(tester);
    double x(String key) => tester.getCenter(find.byKey(Key('key-$key'))).dx;
    expect(x('1'), lessThan(x('3')));
    await typeNumber(tester, '48,5');
    expect(find.text('48,5'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('before the sign-in, a person finds their own language', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(person: null));
    await tester.tap(find.text('العربية'));
    await settle(tester);
    expect(find.widgetWithText(FilledButton, ar.signIn), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('the kinds of problem are in the language of the phone', (
    tester,
  ) async {
    final phone = FakePhone();
    await tester.runAsync(() => chooseLanguage(phone.db, 'en'));
    await openApp(tester, phone: phone);
    await tester.tap(find.text(en.problem));
    await settle(tester);
    await tester.tap(find.byKey(const Key('shutter')));
    await settle(tester);
    expect(find.text(en.problemMachine), findsOneWidget);
    await closeApp(tester, phone);
  });
}
