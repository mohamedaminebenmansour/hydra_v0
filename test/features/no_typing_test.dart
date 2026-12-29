import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/app/actions.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// T390: on site nothing is typed in the usual case.
void main() {
  Future<void> touch(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
    // No keyboard, and nothing that would open one.
    expect(find.byType(EditableText), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
  }

  Finder shutter() => find.byKey(const Key('shutter'));
  Finder send() => find.widgetWithText(FilledButton, words.send);

  Future<Entry> saved(FakePhone phone) async =>
      (await phone.container.read(entryRepositoryProvider).watchMine().first)
          .first;

  final usual = <EntryKind, List<Finder Function()>>{
    EntryKind.message: [
      () => find.text(words.say),
      () => find.text(words.sayPress),
    ],
    EntryKind.work: [() => find.text(words.work), shutter],
    EntryKind.delivery: [
      () => find.text(words.material),
      () => find.text(words.needArrived),
      shutter,
      () => find.text(words.deliveryAll),
    ],
    EntryKind.problem: [() => find.text(words.problem), shutter],
    EntryKind.cash: [() => find.text(words.paper), shutter],
  };

  for (final MapEntry(key: kind, value: steps) in usual.entries) {
    testWidgets('${kind.name}: no keyboard in the usual case', (tester) async {
      final phone = await openApp(tester, phone: FakePhone(site: true));
      for (final step in steps) {
        await touch(tester, step());
      }
      await tester.scrollUntilVisible(find.text(words.writeOptional), 100);
      expect(find.byType(EditableText), findsNothing);
      await tester.tap(send());
      await settle(tester);
      expect(find.text(words.saved), findsOneWidget);
      expect((await tester.runAsync(() => saved(phone)))!.draft.kind, kind);
      await closeApp(tester, phone);
    });
  }

  test('the five of the home page are the ones tried here', () {
    expect(
      entryActions.where((a) => a.onHome && !a.daily).map((a) => a.kind),
      unorderedEquals([...usual.keys]),
    );
  });

  testWidgets('what is written stays: number, supplier and note, then the '
      'draft opens on them', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    await touch(tester, find.text(words.material));
    await touch(tester, find.text(words.needArrived));
    await touch(tester, shutter());
    // The truck of somebody else: one touch, seen beside the one proposed.
    await touch(tester, find.text(words.arrivedNoOrder));
    await openWriting(tester);
    for (final (label, text) in [
      (words.supplier, 'Dépôt exemple'),
      (words.deliveryRef, 'BL-7'),
      (words.note, 'Deux palettes'),
    ]) {
      await writeIn(tester, label, text);
    }
    await goBack(tester);
    await tester.tap(find.text(words.material));
    await settle(tester);
    await tester.tap(find.text(words.needArrived));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('BL-7'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(send());
    await settle(tester);
    final draft = (await tester.runAsync(() => saved(phone)))!.draft;
    expect(draft.arrival.orderId, isNull);
    expect(
      (draft.partyName, draft.paperRef, draft.note),
      ('Dépôt exemple', 'BL-7', 'Deux palettes'),
    );
    await closeApp(tester, phone);
  });

  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = FakePhone(site: true);
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: 1.5);
      final said = lookupL10n(Locale(language));
      await seeOnHome(tester, said.material);
      await touch(tester, find.text(said.material));
      await touch(tester, find.text(said.needArrived));
      await touch(tester, shutter());
      await openWriting(tester, said.writeOptional);
      expect(find.widgetWithText(TextField, said.note), findsOneWidget);
      await closeApp(tester, phone);
    });
  }
}
