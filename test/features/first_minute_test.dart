import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/drafts.dart';
import '../../testing/phone.dart';

final words = L10nFr();

/// T375: something useful within one minute, without a tour.
void main() {
  Finder arrived() => find.textContaining('Le bureau a votre envoi');

  Future<void> touch(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
  }

  Future<void> photo(WidgetTester tester, FakePhone phone) async {
    await touch(tester, find.byKey(const Key('shutter')));
    await touch(tester, find.text(words.send));
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
  }

  testWidgets('one sentence, one button, then the office has it: 3 touches', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    expect(find.text(words.firstMinute), findsOneWidget);
    await touch(tester, find.text(words.firstPhoto));
    await photo(tester, phone);
    expect(phone.server.entries, hasLength(1));
    expect(find.text(words.firstMinute), findsNothing);
    expect(arrived(), findsOneWidget);
    // The second: the person knows, nothing more is said.
    await touch(tester, find.text(words.work));
    await photo(tester, phone);
    expect(arrived(), findsNothing);
    expect(find.text(words.firstMinute), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('without network, it never says that the office has it', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    phone.network.link = Network.none;
    await touch(tester, find.text(words.firstPhoto));
    await photo(tester, phone);
    expect(arrived(), findsNothing);
    expect(find.text(words.firstMinute), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('who already works sees nothing of it', (tester) async {
    final phone = FakePhone(site: true);
    await tester.runAsync(() async {
      final entries = phone.container.read(entryRepositoryProvider);
      await entries.save(workDraft());
      await entries.save(workDraft());
    });
    await openApp(tester, phone: phone);
    expect(find.text(words.firstMinute), findsNothing);
    expect(arrived(), findsNothing);
    await closeApp(tester, phone);
  });

  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = FakePhone(site: true);
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: 1.5);
      final said = lookupL10n(Locale(language));
      await touch(tester, find.text(said.firstPhoto));
      expect(find.byKey(const Key('shutter')), findsOneWidget);
      await closeApp(tester, phone);
    });
  }
}
