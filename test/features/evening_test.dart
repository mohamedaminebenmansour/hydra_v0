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
import '../../testing/phone.dart';

final words = L10nFr();

/// T374: « Fin de journée » shows what HYDRA received, says what is missing,
/// and closes in two touches. It never invents and never refuses.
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

  /// The sending ends, then HYDRA is asked.
  Future<void> openEvening(WidgetTester tester) async {
    await touch(tester, find.text(words.evening));
    await settle(tester);
  }

  Future<void> leave(WidgetTester tester, FakePhone phone) async {
    await settle(tester);
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
  }

  /// A day with nothing missing and not closed.
  FakePhone fullDay() {
    final phone = FakePhone(site: true);
    phone.server.eveningPage!
      ..['missing'] = <String>[]
      ..['machines'] = 2
      ..['closed'] = null;
    return phone;
  }

  List<Map<String, dynamic>> closings(FakePhone phone) => [
    for (final e in phone.server.entries.values)
      if (e['kind'] == 'DAY') e,
  ];

  testWidgets('nothing missing: the day is closed in 2 touches', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: fullDay());
    await openEvening(tester);
    expect(find.text(words.eveningGot), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.textContaining('100 m'), findsOneWidget);
    expect(find.text(words.eveningSay), findsNothing);
    expect(find.text(words.note), findsNothing, reason: 'nothing to type');
    await touch(tester, find.text(words.eveningYes));
    expect(touches, 2);
    expect(find.text(words.saved), findsOneWidget);
    await leave(tester, phone);
    final sent = closings(phone).single;
    expect(sent['day'], '2026-12-24');
    expect(sent.containsKey('note'), isFalse);
    await touch(tester, find.text(words.tabMine));
    expect(find.text(words.dayClosed), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('what is missing is said, and the day is closed all the same', (
    tester,
  ) async {
    final phone = fullDay();
    phone.server.eveningPage!
      ..['people'] = null
      ..['machines'] = null
      ..['missing'] = ['PEOPLE', 'MACHINES', 'WORK', 'FILES', 'NEW_WORD'];
    await openApp(tester, phone: phone);
    await openEvening(tester);
    expect(find.text(words.eveningNoTeam), findsOneWidget);
    expect(find.text(words.eveningNoMachine), findsOneWidget);
    expect(find.text(words.eveningNoWork), findsOneWidget);
    expect(find.text(words.eveningNoFile), findsOneWidget);
    await tester.scrollUntilVisible(find.text(words.eveningNobody).last, 100);
    expect(find.text(words.eveningNobody), findsNWidgets(2));
    await touch(tester, find.text(words.eveningYes));
    await leave(tester, phone);
    expect(closings(phone), hasLength(1));
    await closeApp(tester, phone);
  });

  testWidgets('one touch goes to what is missing', (tester) async {
    final phone = fullDay();
    phone.server.eveningPage!['missing'] = ['PEOPLE'];
    await openApp(tester, phone: phone);
    await openEvening(tester);
    await touch(tester, find.text(words.eveningNoTeam));
    expect(find.text(words.teamAdd), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('who closed it, and when', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    await openEvening(tester);
    expect(find.textContaining('Journée fermée par'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('without network: what this phone noted, said as such, then one '
      'closing arrives', (tester) async {
    final phone = fullDay();
    await tester.runAsync(() async {
      final entries = phone.container.read(entryRepositoryProvider);
      await entries.save(placedDraft(at: DateTime(2026, 12, 24, 7)));
      await entries.save(teamDraft());
    });
    await openApp(tester, phone: phone);
    phone.network.link = Network.none;
    phone.server.onCall = (_) => throw const HydraUnreachable('cut');
    await openEvening(tester);
    expect(find.text(words.eveningPhone), findsOneWidget);
    expect(find.text(words.eveningGot), findsNothing);
    expect(find.text(words.eveningNoTeam), findsNothing);
    expect(find.textContaining('encore sur ce téléphone'), findsOneWidget);
    await touch(tester, find.text(words.eveningYes));
    expect(touches, 2);

    phone.network.link = Network.wifi;
    // The answer is lost: the same closing is sent again.
    phone.server
      ..onCall = ((_) {})
      ..loseAnswer = true;
    await leave(tester, phone);
    expect(closings(phone), hasLength(1));
    phone.server.loseAnswer = false;
    phone.clock.add(const Duration(hours: 1));
    await settle(tester);
    await touch(tester, find.text(words.send));
    await settle(tester);
    expect(closings(phone), hasLength(1));
    await touch(tester, find.text(words.tabMine));
    expect(find.text(words.dayClosed), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('a server of before: « Équipe » stays alone', (tester) async {
    final phone = await openApp(tester);
    expect(find.text(words.team), findsOneWidget);
    expect(find.text(words.evening), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('one row under the five buttons, never a sixth', (tester) async {
    final phone = await openApp(tester, phone: fullDay());
    final team = tester.getCenter(find.text(words.team));
    final evening = tester.getCenter(find.text(words.evening));
    expect(team.dy, moreOrLessEquals(evening.dy, epsilon: 40));
    expect(evening.dx, greaterThan(team.dx));
    await closeApp(tester, phone);
  });

  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = FakePhone(site: true);
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: 1.5);
      final said = lookupL10n(Locale(language));
      await tester.scrollUntilVisible(
        find.text(said.evening),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await touch(tester, find.text(said.evening));
      await touch(tester, find.text(said.eveningYes));
      expect(find.text(said.saved), findsOneWidget);
      await closeApp(tester, phone);
    });
  }
}
