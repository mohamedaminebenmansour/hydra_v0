import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/app/actions.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/drafts.dart';
import '../../testing/phone.dart';

final words = L10nFr();

/// Rule U1: the budget of DESIGN.md §2, counted finger by finger.
void main() {
  var touches = 0;

  Future<void> touch(WidgetTester tester, Finder finder) async {
    touches++;
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    touches++;
    final field = find.widgetWithText(TextField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await settle(tester);
  }

  Finder shutter() => find.byKey(const Key('shutter'));
  Finder send() => find.widgetWithText(FilledButton, words.send);

  Future<Entry> saved(FakePhone phone) async =>
      (await phone.container.read(entryRepositoryProvider).watchMine().first)
          .first;

  setUp(() => touches = 0);

  for (final action in entryActions.where((a) => a.camera)) {
    testWidgets('${action.path}: ${action.touches} touches', (tester) async {
      final phone = await openApp(tester);
      await touch(tester, find.text(action.label(words)));
      await touch(tester, shutter());
      if (action.kind == EntryKind.cash) {
        await type(tester, words.amount, '45,5');
      }
      await touch(tester, send());

      expect(find.text(words.saved), findsOneWidget);
      expect(find.text(action.label(words)), findsOneWidget, reason: 'home');
      expect(touches, lessThanOrEqualTo(action.touches));
      final entry = (await tester.runAsync(() => saved(phone)))!;
      expect(entry.draft.kind, action.kind);
      expect(entry.draft.siteId, siteId);
      expect(entry.draft.photos, hasLength(1));
      expect(entry.draft.position, isNotNull);
      expect(phone.camera.isOpen, isFalse);
      expect(phone.location.readings, 1);
      await closeApp(tester, phone);
    });
  }

  testWidgets('Équipe like the last time: 3, one more person: 4', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.team));
    expect(find.text(words.teamNobody), findsOneWidget);
    await touch(tester, find.text(words.teamTake));
    expect(find.text('4'), findsOneWidget);
    await touch(tester, find.byTooltip('Maçon : ${words.more}'));
    await touch(tester, send());
    expect(touches, 4);
    expect(find.text(words.saved), findsOneWidget);
    final draft = (await tester.runAsync(() => saved(phone)))!.draft;
    expect(draft.toServer()['team'], [
      {'trade': 'Maçon', 'count': 5, 'hours': 8},
    ]);
    expect(draft.position, isNotNull);
    await closeApp(tester, phone);
  });

  testWidgets('Demander de l\'argent: 4', (tester) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.tabMoney));
    expect(find.text('420,5 TND'), findsOneWidget);
    await touch(tester, find.text(words.ask));
    await type(tester, words.amount, '300');
    await touch(tester, send());
    expect(touches, 4);
    expect(find.text(words.moneyAsked('300 TND')), findsOneWidget);
    expect(find.text(words.ask), findsNothing, reason: 'one at a time');
    final draft = (await tester.runAsync(() => saved(phone)))!.draft;
    expect((draft.kind, draft.boxId), (EntryKind.money, boxId));
    expect(phone.location.readings, 0);
    await closeApp(tester, phone);
  });

  testWidgets('Travail with a quantity: 4', (tester) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await type(tester, words.quantity, '48,5');
    await touch(tester, send());
    expect(touches, 4);
    expect((await tester.runAsync(() => saved(phone)))!.draft.quantity, 48.5);
    await closeApp(tester, phone);
  });

  testWidgets('Livraison where something is missing: 5', (tester) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.delivery));
    await touch(tester, shutter());
    await touch(tester, find.text(words.deliveryMissing));
    await type(tester, words.deliveryWhat, '3 tubes');
    await touch(tester, send());
    expect(touches, 5);
    final draft = (await tester.runAsync(() => saved(phone)))!.draft;
    expect(draft.toServer()['note'], 'Il manque : 3 tubes');
    await closeApp(tester, phone);
  });

  testWidgets('Problème said with the voice: 5', (tester) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.problem));
    await touch(tester, shutter());
    await tester.scrollUntilVisible(
      find.text(words.voiceAdd),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    await touch(tester, find.text(words.voiceAdd));
    // « Envoyer » also stops the recording.
    await touch(tester, send());
    expect(touches, lessThanOrEqualTo(5));
    final draft = (await tester.runAsync(() => saved(phone)))!.draft;
    expect(draft.voice, isNotNull);
    expect(draft.category, 'PANNE_ENGIN');
    await closeApp(tester, phone);
  });

  testWidgets('an invoice instead of a ticket: 5', (tester) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.paper));
    await touch(tester, shutter());
    await touch(tester, find.text(words.invoice));
    await type(tester, words.amount, '1200');
    await touch(tester, send());
    expect(touches, 5);
    final draft = (await tester.runAsync(() => saved(phone)))!.draft;
    expect((draft.kind, draft.paperKind), (EntryKind.paper, 'INVOICE'));
    await closeApp(tester, phone);
  });

  testWidgets('Corriger keeps everything already entered: 3', (tester) async {
    final phone = FakePhone();
    final refused = workDraft(quantity: 90);
    phone.files.kept.add(refused.files.single.path);
    await tester.runAsync(() async {
      await phone.container.read(entryRepositoryProvider).save(refused);
      await phone.db.customStatement(
        "update entry_rows set state = 'refused', reason = 'Photo du mètre ?'",
      );
    });
    // Written before the first screen: its database lives in the test's time.
    await openApp(tester, phone: phone);
    await tester.tap(find.text(words.tabMine));
    await settle(tester);
    expect(find.text('Photo du mètre ?'), findsOneWidget);

    await touch(tester, find.text(words.correct));
    await type(tester, words.quantity, '80');
    await touch(tester, send());
    expect(touches, 3);
    final all = (await tester.runAsync(
      () => phone.container.read(entryRepositoryProvider).watchMine().first,
    ))!;
    final again = all.firstWhere((e) => e.draft.correctsId == refused.id);
    expect(again.draft.quantity, 80);
    expect(again.draft.articleId, articleId);
    expect(again.draft.photos, hasLength(1));
    await closeApp(tester, phone);
  });
}
