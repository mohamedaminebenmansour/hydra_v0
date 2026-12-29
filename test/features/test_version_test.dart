import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/session/test_version.dart';

import '../../testing/phone.dart';

/// T368: a version for a server with invented data says so, everywhere.
void main() {
  const test = TestVersion(number: '12', server: 'essai.example');
  final fr = lookupL10n(const Locale('fr'));

  testWidgets('says on every page that the data is invented', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(test: test));
    expect(find.text(fr.testStrip), findsOneWidget);
    await tester.tap(find.text(fr.work));
    await settle(tester);
    expect(find.text(fr.testStrip), findsOneWidget, reason: 'camera page');
    await goBack(tester);
    await tester.tap(find.byTooltip(fr.me));
    await settle(tester);
    expect(find.text(fr.testStrip), findsOneWidget);
    // What to tell with a problem, at the end of the page.
    await tester.scrollUntilVisible(find.textContaining('essai.example'), 80);
    expect(find.textContaining('12, serveur'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('says it before the sign-in, and in Arabic', (tester) async {
    final phone = await openApp(
      tester,
      phone: FakePhone(person: null, test: test),
    );
    expect(find.text(fr.testStrip), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await settle(tester);
    final ar = lookupL10n(const Locale('ar'));
    expect(find.text(ar.testStrip), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('large text on a small phone: nothing overflows', (tester) async {
    final phone = await openApp(
      tester,
      phone: FakePhone(test: test),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(find.text(fr.testStrip), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('the real app shows nothing of this', (tester) async {
    final phone = await openApp(tester);
    expect(find.text(fr.testStrip), findsNothing);
    await tester.tap(find.byTooltip(fr.me));
    await settle(tester);
    expect(find.textContaining("Version d'essai"), findsNothing);
    await closeApp(tester, phone);
  });
}
