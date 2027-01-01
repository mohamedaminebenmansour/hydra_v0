import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/session/token_store.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/fakes.dart';
import '../../testing/phone.dart';

/// T381: the phone of a subcontractor. His door, his page, and no other.
void main() {
  final fr = lookupL10n(const Locale('fr'));
  final ar = lookupL10n(const Locale('ar'));
  const him = SignedIn(
    personId: 'his',
    personName: 'Patron Exemple',
    token: 'his',
    his: true,
  );

  FakePhone his({SignedIn? person = him}) {
    final phone = FakePhone(person: person);
    phone.server.pages[HydraPage.his] = Fetched(
      example('sub-start-response'),
      '1',
    );
    phone.server.pages[HydraPage.hisWork] = Fetched(
      example('sub-work-response'),
      '1',
    );
    return phone;
  }

  Future<void> touch(WidgetTester tester, String word) async {
    await tester.ensureVisible(find.text(word));
    await settle(tester);
    await tester.tap(find.text(word));
    await settle(tester);
  }

  testWidgets('the image opens his page, without a page of the company', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: his(person: null));
    await touch(tester, fr.scanCode);
    phone.scanner.see!('HYDRA-ST-${FakeServer.hisCode}');
    await settle(tester);
    expect(find.text('Chantier A'), findsOneWidget);
    expect(find.text(fr.hisFor('Société Exemple')), findsOneWidget);
    expect(find.text(fr.tabHome), findsNothing);
    expect(find.text(fr.work), findsNothing);
    expect(phone.tokens.person!.his, isTrue);
    await closeApp(tester, phone);
  });

  testWidgets('without a camera: ten digits, in Arabic', (tester) async {
    final phone = await openApp(tester, phone: his(person: null));
    await tester.tap(find.text('العربية'));
    await settle(tester);
    await touch(tester, ar.typeCode);
    await touch(tester, ar.hisCode);
    await typeNumber(tester, FakeServer.hisCode);
    expect(find.text(ar.hisContracts), findsOneWidget);
    expect(find.textContaining('Chantier A'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('without internet he reads what was kept', (tester) async {
    final phone = await openApp(tester, phone: his());
    expect(find.text('Chantier A'), findsOneWidget);
    phone.server.onCall = (_) => throw const HydraUnreachable('no network');
    await tester.fling(find.text('Chantier A'), const Offset(0, 300), 1000);
    await settle(tester);
    await settle(tester);
    expect(find.text(fr.hisOffline), findsOneWidget);
    expect(find.text('Chantier A'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('closed by the office: nothing is shown any more', (
    tester,
  ) async {
    final phone = his();
    phone.server.stoppedToken = 'his';
    await openApp(tester, phone: phone);
    expect(find.text(fr.hisEnded), findsOneWidget);
    expect(find.text('Chantier A'), findsNothing);
    await touch(tester, fr.signIn);
    expect(find.text(fr.scanCode), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('T383: one press, his lock, then the figures of the server', (
    tester,
  ) async {
    final phone = his();
    phone.lock.opens = false;
    await openApp(tester, phone: phone);
    await touch(tester, 'Chantier A');
    expect(find.textContaining('942,868'), findsNothing);
    expect(find.text(fr.hisWork), findsNothing);
    phone.lock.opens = true;
    await touch(tester, fr.see);
    expect(find.text(fr.hisLeft), findsOneWidget);
    expect(find.textContaining('942,868'), findsOneWidget);
    expect(
      find.textContaining(fr.hisNextCheckPaper),
      findsOneWidget,
      reason: 'who holds it',
    );
    expect(
      find.text(fr.hisAccepted('24,5 m3')),
      findsOneWidget,
      reason: 'accepted on site is said apart from what counts',
    );
    await tester.scrollUntilVisible(find.text(fr.hisRowDue), 200);
    expect(find.textContaining('-57,526'), findsOneWidget);
    await tester.scrollUntilVisible(find.text(fr.hisPaperChecking), 200);
    await tester.scrollUntilVisible(find.text(fr.hisTakenPayment), 200);
    await closeApp(tester, phone);
  });

  testWidgets('T431: « I do not agree » beside one payment, in French for '
      'the office, and the answer of the office beside another line', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: his());
    await touch(tester, 'Chantier A');
    await tester.scrollUntilVisible(find.text(fr.hisTakenPayment), 200);
    await tester.scrollUntilVisible(
      find.text(fr.hisKept("Vous l'avez signée le 20")),
      200,
    );
    expect(find.textContaining('Location'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('98,621'), 200);
    await tester.ensureVisible(find.text(fr.hisDisagree).last);
    await settle(tester);
    await tester.tap(find.text(fr.hisDisagree).last);
    await settle(tester);
    await touch(tester, fr.hisNoNotReceived);
    expect(phone.server.saidNo.single, {
      'kind': 'PAYMENT',
      'lineId': '00000000-0000-4000-8000-0000000000c1',
      'reason': "Je n'ai pas reçu cet argent",
    });
    expect(find.text(fr.hisNoSent), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('T383: a server of before says no work, his contracts stay', (
    tester,
  ) async {
    final phone = his();
    phone.server.pages.remove(HydraPage.hisWork);
    await openApp(tester, phone: phone);
    await touch(tester, 'Chantier A');
    expect(find.text(fr.hisContracts), findsOneWidget);
    expect(find.text(fr.hisOffline), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('a person of the company never sees this page', (tester) async {
    final phone = await openApp(tester);
    expect(find.text(fr.work), findsOneWidget);
    expect(find.text(fr.hisContracts), findsNothing);
    await closeApp(tester, phone);
  });

  /// Up to the top, then once more: the pages are read again.
  Future<void> pull(WidgetTester tester) async {
    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await settle(tester);
    }
    await settle(tester);
  }

  /// What he sent, as the server reads it.
  Map<String, dynamic> only(FakePhone phone) =>
      phone.server.entries.values.single;

  testWidgets('T384: his team from lists, nothing typed, then the answer', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: his());
    await touch(tester, fr.hisDay);
    expect(find.text(fr.teamNobody), findsOneWidget);
    await tester.tap(find.byTooltip('Maçon : ${fr.more}'));
    await settle(tester);
    await tester.tap(find.byTooltip('Maçon : ${fr.more}'));
    await settle(tester);
    await seeOnHome(tester, fr.machineAdd);
    await touch(tester, fr.machineAdd);
    expect(
      find.byType(TextField),
      findsNothing,
      reason: 'never the name of a person',
    );
    await tester.tapAt(const Offset(20, 20));
    await settle(tester);
    await touch(tester, fr.send);
    expect(find.text(fr.hisStatePhone), findsOneWidget);
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    final sent = only(phone);
    expect(sent['kind'], 'TEAM');
    expect(sent['contractId'], '00000000-0000-4000-8000-0000000000f3');
    expect(sent['team'], [
      {'trade': 'Maçon', 'count': 2, 'hours': 8},
    ]);
    expect(find.text(fr.hisStateWaits), findsOneWidget);
    phone.server.pages[HydraPage.hisMine] = Fetched(
      example('sub-entries-response'),
      '1',
    );
    await pull(tester);
    expect(find.text(fr.hisStateNo(fr.hisNoCount)), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('T384: his problem, kept without internet', (tester) async {
    final phone = await openApp(tester, phone: his());
    phone.network.link = Network.none;
    await touch(tester, fr.hisProblem);
    expect(find.text(fr.hisNotSaid), findsOneWidget);
    await touch(tester, fr.problemMachine);
    await touch(tester, fr.send);
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(phone.server.entries, isEmpty);
    expect(find.text(fr.hisStatePhone), findsOneWidget);
    phone.network.link = Network.wifi;
    await pull(tester);
    expect(only(phone)['category'], 'PANNE_ENGIN');
    await closeApp(tester, phone);
  });

  testWidgets('T384: a server of before asks him nothing', (tester) async {
    final phone = his();
    final old = jsonDecode(example('sub-start-response')) as Map
      ..remove('words');
    phone.server.pages[HydraPage.his] = Fetched(jsonEncode(old), '1');
    await openApp(tester, phone: phone);
    expect(find.text('Chantier A'), findsOneWidget);
    expect(find.text(fr.hisDay), findsNothing);
    await closeApp(tester, phone);
  });
}
