import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/features/manage/warning_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// T382, « Gestion »: two touches, with internet only, never queued.
void main() {
  FakePhone manager({Map<String, dynamic>? page, bool site = false}) {
    final phone = FakePhone(site: site);
    final start = jsonDecode(startPage(site: site)) as Map<String, dynamic>
      ..['manages'] = true;
    phone.server.pages[HydraPage.start] = Fetched(jsonEncode(start), 'm');
    phone.server.pages[HydraPage.manage] = Fetched(
      page == null ? example('manage-response') : jsonEncode(page),
      '1',
    );
    return phone;
  }

  Map<String, dynamic> all() =>
      jsonDecode(example('manage-response')) as Map<String, dynamic>;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> open(WidgetTester tester, FakePhone phone) async {
    await openApp(tester, phone: phone);
    await tap(tester, find.text(words.manageTitle));
  }

  Finder inCard(String id, Finder what) =>
      find.descendant(of: find.byKey(Key(id)), matching: what);

  const payment = '00000000-0000-4000-8000-0000000000e1';
  const work = '00000000-0000-4000-8000-000000000035';
  const noTeam = '00000000-0000-4000-8000-000000000036';

  Future<void> reach(WidgetTester tester, String id) async {
    await tester.scrollUntilVisible(
      find.byKey(Key(id)),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  testWidgets('a payment is accepted in two touches', (tester) async {
    final phone = manager();
    await open(tester, phone);
    await reach(tester, payment);
    expect(find.text(words.lookDelivery), findsOneWidget);
    await tap(tester, inCard(payment, find.text(words.manageAccept)));
    expect(phone.server.decisions, isEmpty, reason: 'one touch is never yes');
    await tap(tester, find.text(words.manageYes));
    final d = phone.server.decisions.single;
    expect((d.kind, d.id, d.yes), ('STEP', payment, true));
    expect(d.seal, 'a1b2c3d4e5f60718');
    expect(find.text(words.manageAccepted), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('a refusal is two touches too, with its reason', (tester) async {
    final phone = manager();
    await open(tester, phone);
    await reach(tester, work);
    await tap(tester, inCard(work, find.text(words.manageRefuse)));
    await tap(tester, find.text(words.refusePhoto));
    final d = phone.server.decisions.single;
    expect((d.kind, d.yes, d.code), ('WORK', false, 'PHOTO_UNCLEAR'));
    expect(find.text(words.manageRefused), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('what is missing is said, and cannot be accepted', (
    tester,
  ) async {
    final phone = manager();
    await open(tester, phone);
    await reach(tester, noTeam);
    expect(inCard(noTeam, find.text(words.manageNeedsTeam)), findsOneWidget);
    expect(inCard(noTeam, find.text(words.manageAccept)), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('without internet: the last copy, and nothing is decided', (
    tester,
  ) async {
    final phone = manager();
    await open(tester, phone);
    phone.server.onCall = (_) => throw const HydraUnreachable('no network');
    await reach(tester, payment);
    await tap(tester, inCard(payment, find.text(words.manageAccept)));
    await tap(tester, find.text(words.manageYes));
    expect(find.text(words.manageNotDecided), findsOneWidget);
    phone.server.onCall = (_) {};
    await tester.pump(const Duration(seconds: 30));
    await settle(tester);
    expect(phone.server.decisions, isEmpty, reason: 'never sent later');
    await closeApp(tester, phone);
  });

  testWidgets('somebody decided before: his name, and the list again', (
    tester,
  ) async {
    final phone = manager();
    await open(tester, phone);
    phone.server.decideError = (_) => const HydraRefusal(
      409,
      'MANAGE_DECIDED',
      'Déjà décidé par Personne Exemple.',
    );
    phone.server.pages[HydraPage.manage] = Fetched(
      jsonEncode(all()..['steps'] = <Object>[]),
      '2',
    );
    await reach(tester, payment);
    await tap(tester, inCard(payment, find.text(words.manageAccept)));
    await tap(tester, find.text(words.manageYes));
    expect(find.text('Déjà décidé par Personne Exemple.'), findsOneWidget);
    expect(find.byKey(const Key(payment)), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('the lock refused: no amount is shown', (tester) async {
    final phone = manager();
    phone.lock.opens = false;
    await open(tester, phone);
    expect(find.text(words.moneyLock), findsOneWidget);
    expect(find.byKey(const Key(payment)), findsNothing);
    expect(find.text(words.manageBanks), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('codes of a newer server break nothing', (tester) async {
    final page = all();
    ((page['steps'] as List).first as Map)['looks'] = ['NEW_CODE'];
    (page['figures'] as List).insert(0, {'code': 'NEW', 'value': 3});
    (page['works'] as List).clear();
    final phone = manager(page: page);
    await open(tester, phone);
    await reach(tester, payment);
    expect(find.text(words.lookOther), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('the foreman has no « Gestion »', (tester) async {
    final phone = await openApp(tester);
    expect(find.text(words.tabMine), findsOneWidget);
    expect(find.text(words.manageTitle), findsNothing);
    await closeApp(tester, phone);
  });

  /// T385: one press opens what to do; « Pas utile » goes at once.
  Finder warning(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(WarningCard));

  Future<void> seeWarnings(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text(words.warnStock('Tube DN 200')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  testWidgets('T385: the material of a warning is asked in one press', (
    tester,
  ) async {
    final phone = manager(site: true);
    await open(tester, phone);
    await seeWarnings(tester);
    expect(
      find.text(words.warnStockWhy('10 ML', '9 ML')),
      findsOneWidget,
      reason: 'the reason, in figures',
    );
    await tap(tester, find.text(words.warnAsk));
    expect(find.text(words.need), findsWidgets);
    expect(find.textContaining('Tube DN 200'), findsWidgets);
    expect(phone.server.entries, isEmpty, reason: 'nothing leaves alone');
    await closeApp(tester, phone);
  });

  testWidgets('T385: « Pas utile », then « Annuler »', (tester) async {
    final phone = manager();
    await open(tester, phone);
    await seeWarnings(tester);
    expect(find.text(words.warnAsk), findsNothing, reason: 'an old server');
    await tap(
      tester,
      find.descendant(
        of: warning(words.warnStock('Tube DN 200')),
        matching: find.text(words.warnUseless),
      ),
    );
    final given = jsonDecode(example('manage-warning-request')) as Map;
    expect(phone.server.warningWords.single, given);
    await tap(tester, find.text(words.undo));
    expect(phone.server.warningWords.last['back'], isTrue);
    await closeApp(tester, phone);
  });
}
