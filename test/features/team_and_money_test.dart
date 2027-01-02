import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/l10n/dates.dart';
import 'package:hydra_v0/core/sync/providers.dart';
import 'package:hydra_v0/core/sync/sync_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// Step 4: the team of the day, and « Mon argent ».
void main() {
  Finder send() => find.widgetWithText(FilledButton, words.send);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<Entry> saved(WidgetTester tester, FakePhone phone) async =>
      (await tester.runAsync(
        () => phone.container.read(entryRepositoryProvider).watchMine().first,
      ))!.first;

  testWidgets('a trade that the company does not know is added', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await tap(tester, find.text(words.team));
    await tap(tester, find.text(words.teamAdd));
    await tester.enterText(
      find.widgetWithText(TextField, words.teamTrade),
      'Soudeur',
    );
    await settle(tester);
    await tap(tester, find.text(words.teamNew('Soudeur')));
    await tap(tester, find.byTooltip('${words.teamHours} : ${words.more}'));
    await tap(tester, send());
    final team = (await saved(tester, phone)).draft.team;
    expect((team.single.trade, team.single.count), ('Soudeur', 1));
    expect(team.single.hours, 9);
    await closeApp(tester, phone);
  });

  testWidgets('the team begun yesterday is not the team of today', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await tap(tester, find.text(words.team));
    await tap(tester, find.text(words.teamTake));
    await goBack(tester);
    await tap(tester, find.text(words.team));
    expect(find.text(words.teamTake), findsNothing, reason: 'same day: kept');
    await goBack(tester);
    phone.clock.add(const Duration(days: 1));
    await tap(tester, find.text(words.team));
    expect(find.text(words.teamTake), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('the lock refused: no amount is shown', (tester) async {
    final phone = FakePhone();
    phone.lock.opens = false;
    await openApp(tester, phone: phone);
    await tap(tester, find.text(words.tabMoney));
    expect(find.text(words.moneyLock), findsOneWidget);
    expect(find.textContaining('420,5'), findsNothing);
    phone.lock.opens = true;
    await tap(tester, find.text(words.see));
    expect(find.textContaining('420,5'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('who holds no box has no « Mon argent »', (tester) async {
    final phone = FakePhone();
    phone.server.pages[HydraPage.money] = const Fetched('{"boxes":[]}', 'v2');
    await openApp(tester, phone: phone);
    expect(find.text(words.tabMine), findsOneWidget);
    expect(find.text(words.tabMoney), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('a box to count first shows no balance', (tester) async {
    final phone = FakePhone();
    phone.server.pages[HydraPage.money] = Fetched(
      example('money-response')
          .replaceFirst('"left": 420.5', '"left": null')
          .replaceFirst('"countFirst": false', '"countFirst": true'),
      'v2',
    );
    await openApp(tester, phone: phone);
    await tap(tester, find.text(words.tabMoney));
    expect(find.text(words.moneyCount), findsOneWidget);
    expect(find.text(words.ask), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('the drawer first, then what HYDRA counts (T451)', (
    tester,
  ) async {
    final phone = FakePhone();
    phone.server.pages[HydraPage.money] = Fetched(
      example('money-response').replaceFirst(
        RegExp('"inDrawer": 375,\\s*"ownMoney": 0'),
        '"inDrawer": 0, "ownMoney": 30.25',
      ),
      'v2',
    );
    await openApp(tester, phone: phone);
    await tap(tester, find.text(words.tabMoney));
    expect(find.text(words.moneyDrawer), findsOneWidget);
    expect(find.text(words.moneyOwn(words.money(30.25))), findsOneWidget);
    expect(find.text(words.money(420.5)), findsOneWidget);
    await closeApp(tester, phone);
  });

  test('a server from before « Mon argent »: the rest still arrives', () async {
    final phone = FakePhone();
    phone.server.unknownPages.add(HydraPage.money);
    final result = await phone.container.read(syncProvider.notifier).now();
    expect(result, SyncResult.done);
    await phone.close();
  });
}
