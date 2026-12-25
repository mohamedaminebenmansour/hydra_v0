import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/session/news_choice.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/drafts.dart';
import '../../testing/phone.dart';

/// « Être prévenu quand le bureau répond ? » (T184): one touch, once.
void main() {
  Future<FakePhone> open(WidgetTester tester, String language) async {
    final phone = FakePhone();
    await tester.runAsync(() async {
      await chooseLanguage(phone.db, language);
      await phone.container.read(entryRepositoryProvider).save(sayDraft());
      await phone.db.customStatement("update entry_rows set state = 'sent'");
    });
    return openApp(tester, phone: phone);
  }

  for (final language in ['fr', 'ar', 'en']) {
    final words = lookupL10n(Locale(language));
    testWidgets('asked on « Mes envois », then never again ($language)', (
      tester,
    ) async {
      final phone = await open(tester, language);
      expect(find.text(words.newsAsk), findsNothing, reason: 'home is full');
      await tester.tap(find.text(words.tabMine));
      await settle(tester);
      await tester.tap(find.text(words.newsYes));
      await settle(tester);
      expect(phone.reminder.askedAndroid, 1);
      expect(find.text(words.newsAsk), findsNothing);
      expect(
        await tester.runAsync(() => wantsNews(phone.db, 'person')),
        isTrue,
      );
      await closeApp(tester, phone);
    });
  }

  final fr = lookupL10n(const Locale('fr'));

  testWidgets('Android refuses: he is told how, and « Moi » stays off', (
    tester,
  ) async {
    final phone = await open(tester, 'fr');
    phone.reminder.allows = false;
    await tester.tap(find.byTooltip(fr.me));
    await settle(tester);
    await tester.tap(find.byType(Switch));
    await settle(tester);
    expect(find.text(fr.newsBlocked), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    phone.reminder.allows = true;
    await tester.tap(find.byType(Switch));
    await settle(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await closeApp(tester, phone);
  });

  testWidgets('a touch on the news opens « Mes envois »', (tester) async {
    final phone = await open(tester, 'fr');
    phone.reminder.touch();
    await settle(tester);
    expect(find.text(fr.newsAsk), findsOneWidget);
    await closeApp(tester, phone);
  });
}
