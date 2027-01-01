import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/api/models/entry_answers.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/drafts.dart';
import '../../testing/phone.dart';

/// « État du téléphone » (T408): by one touch, and alone when something does
/// not leave.
void main() {
  Future<void> save(FakePhone phone, {int photos = 1}) async {
    await phone.container
        .read(entryRepositoryProvider)
        .save(workDraft(photos: photos, at: phone.clock.now()));
    phone.clock.add(const Duration(minutes: 1));
  }

  Future<void> sync(FakePhone phone) =>
      phone.container.read(syncProvider.notifier).now();

  test('a day that leaves says nothing', () async {
    final phone = FakePhone();
    await save(phone);
    await sync(phone);
    expect(phone.server.states, isEmpty);
    await phone.close();
  });

  test('what waits more than a day is said alone, twice a day at most, then '
      'that all is right again', () async {
    final phone = FakePhone();
    await save(phone, photos: 2);
    final id = (await phone.db.select(phone.db.entryRows).getSingle()).id;
    phone.server.deadly.add(id);
    await sync(phone);
    expect(phone.server.states, isEmpty, reason: 'one hour is normal');

    phone.clock.add(const Duration(hours: 25));
    await sync(phone);
    final state = phone.server.states!.single;
    expect(state['byPerson'], false);
    expect(state['entries'], 1);
    expect(state['files'], 2);
    expect(state['since'], startsWith('2026-12-24T'));
    expect(state['failures'], [
      {
        'what': 'ENTRY',
        'why': 'SERVER',
        'at': phone.clock.now().toUtc().toIso8601String(),
      },
    ]);
    phone.clock.add(const Duration(hours: 2));
    await sync(phone);
    expect(phone.server.states, hasLength(1));
    phone.clock.add(const Duration(hours: 11));
    await sync(phone);
    expect(phone.server.states, hasLength(2));

    phone.server.deadly.clear();
    phone.clock.add(const Duration(hours: 11));
    await sync(phone);
    expect(phone.server.states, hasLength(3));
    expect(phone.server.states!.last['entries'], 0);
    expect(phone.server.states!.last['since'], isNull);
    phone.clock.add(const Duration(days: 1));
    await sync(phone);
    expect(phone.server.states, hasLength(3), reason: 'all is right');
    await phone.close();
  });

  test(
    'a refused entry and a refused photo are said, never their words',
    () async {
      final phone = FakePhone();
      await save(phone, photos: 0);
      phone.server.judge = (e) => EntryResult(
        id: e['id'] as String,
        state: 'rejected',
        message: 'Un texte du serveur',
      );
      await sync(phone);
      final state = phone.server.states!.single;
      expect(state['stopped'], 1);
      expect(state['entries'], 0);
      expect(
        (state['failures']! as List).single,
        containsPair('why', 'REFUSED'),
      );
      expect(jsonEncode(state), isNot(contains('Un texte')));
      // Nothing else than the list of the contract.
      final given =
          jsonDecode(example('phone-state-request')) as Map<String, dynamic>;
      expect(state.keys.toSet(), given.keys.toSet());

      phone.clock.add(const Duration(days: 8));
      await sync(phone);
      expect(
        phone.server.states!.last['stopped'],
        0,
        reason:
            'known since a '
            'week',
      );
      await phone.close();
    },
  );

  test('a server of before stops nothing', () async {
    final phone = FakePhone();
    phone.server.states = null;
    await save(phone);
    final id = (await phone.db.select(phone.db.entryRows).getSingle()).id;
    phone.server.deadly.add(id);
    phone.clock.add(const Duration(hours: 25));
    await sync(phone);
    phone.server.deadly.clear();
    await phone.container.read(syncProvider.notifier).now(byPerson: true);
    expect(phone.server.entries, contains(id));
    await phone.close();
  });

  test('in the background it says what the app read last', () async {
    final phone = FakePhone();
    final teller = phone.container.read(phoneStateProvider);
    await teller.byPerson('token');
    phone.facts.facts = null;
    await teller.byPerson('token');
    expect(phone.server.states!.last['freeMb'], 812);
    expect(phone.server.states!.last['microphone'], isNull);
    await phone.close();
  });

  for (final language in ['fr', 'ar', 'en']) {
    final words = lookupL10n(Locale(language));
    testWidgets('one touch in « Moi » ($language)', (tester) async {
      final phone = FakePhone();
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: 1.3);
      await tester.tap(find.byTooltip(words.me));
      await settle(tester);
      final button = find.text(words.phoneStateSend);
      await tester.scrollUntilVisible(button, 80);
      await tester.ensureVisible(button);
      await settle(tester);
      await tester.tap(button);
      await settle(tester);
      expect(find.text(words.phoneStateSent), findsOneWidget);
      expect(phone.server.states!.single['byPerson'], true);
      expect(phone.server.states!.single['model'], 'Samsung SM-A127F');
      expect(tester.takeException(), isNull);
      await closeApp(tester, phone);
    });
  }

  testWidgets('without network, and with a server of before: it is said', (
    tester,
  ) async {
    final fr = lookupL10n(const Locale('fr'));
    final phone = await openApp(tester);
    await tester.tap(find.byTooltip(fr.me));
    await settle(tester);
    final button = find.text(fr.phoneStateSend);
    await tester.scrollUntilVisible(button, 80);
    await tester.ensureVisible(button);
    await settle(tester);
    phone.server.onCall = (_) => throw const HydraUnreachable('cut');
    await tester.tap(button);
    await settle(tester);
    expect(find.text(fr.phoneStateOffline), findsOneWidget);
    phone.server.onCall = (_) {};
    phone.server.states = null;
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(button);
    await settle(tester);
    expect(find.text(fr.phoneStateOld), findsOneWidget);
    await closeApp(tester, phone);
  });
}
