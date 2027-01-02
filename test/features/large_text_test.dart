import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/app/router.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/form/entry_action.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/session/token_store.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

/// T438: each page of the app on a phone of 360 × 640, with the text twice as
/// large, in the three languages (Arabic from right to left). Nothing leaves
/// the screen, no word is cut, and each page is read to its end.
void main() {
  const his = '/his/work/00000000-0000-4000-8000-000000000071';

  // The letters of a real phone: those of a test are squares, twice too wide.
  setUpAll(loadLetters);

  FakePhone company() {
    final phone = FakePhone(site: true, places: true);
    final start = jsonDecode(startPage(site: true)) as Map<String, dynamic>
      ..['manages'] = true;
    phone.server.pages[HydraPage.start] = Fetched(jsonEncode(start), 'm');
    phone.server.pages[HydraPage.manage] = Fetched(
      example('manage-response'),
      '1',
    );
    return phone;
  }

  FakePhone subcontractor() {
    final phone = FakePhone(
      person: const SignedIn(
        personId: 'his',
        personName: 'Patron Exemple',
        token: 'his',
        his: true,
      ),
    );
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

  /// The words of this page that do not fit: a sentence ending with dots, or a
  /// letter outside the phone.
  List<String> cut(WidgetTester tester) => [
    for (final e in find.byType(RichText).evaluate())
      if (e.renderObject case final RenderParagraph p when p.attached)
        if (p.didExceedMaxLines) p.text.toPlainText(),
  ];

  for (final (who, make, more) in [
    (
      'company',
      company,
      ['/', '/mine', '/money', '/manage', '/me', '/left', '/material'],
    ),
    ('subcontractor', subcontractor, ['/his', his, '/his/day/x']),
    ('nobody', () => FakePhone(person: null), ['/sign-in']),
  ]) {
    for (final language in ['fr', 'ar', 'en']) {
      testWidgets('$who, $language: the text twice as large', (tester) async {
        final phone = make();
        await tester.runAsync(() => chooseLanguage(phone.db, language));
        await openApp(tester, phone: phone, textScale: 2);
        final router = phone.container.read(routerProvider),
            faults = <String>{};
        expect(
          Directionality.of(tester.element(find.byType(Scaffold).first)),
          language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
        void look(String page) {
          final error = tester.takeException();
          if (error != null) {
            faults.add('$page: ${'$error'.split('\n').first}');
          }
          faults.addAll(cut(tester).map((w) => '$page: « $w » is cut'));
        }

        for (final path in [
          ...more,
          if (who == 'company')
            for (final a in phone.container.read(actionsProvider)) a.path,
        ]) {
          router.go(path);
          await settle(tester);
          look(path);
          final shutter = find.byKey(const Key('shutter'));
          if (shutter.evaluate().isNotEmpty) {
            await tester.tap(shutter.first);
            await settle(tester);
            look('$path after the photo');
          }
          for (var i = 0; i < 12; i++) {
            final list = find.byType(Scrollable).hitTestable();
            if (list.evaluate().isEmpty) break;
            await tester.drag(list.first, const Offset(0, -400));
            await tester.pump(const Duration(milliseconds: 300));
            look('$path lower');
          }
        }
        expect(faults, isEmpty, reason: faults.join('\n'));
        await closeApp(tester, phone);
      });
    }
  }

  // « العربية » is an empty square in a test: its thin edge has no colour.
  final written = find.byWidgetPredicate(
    (w) =>
        w is RichText && w.text.toPlainText().contains(RegExp('[a-zA-Z0-9]')),
  );
  for (final (who, make, pages) in [
    ('company', company, ['/', '/mine', '/money', '/manage', '/me', '/work']),
    ('subcontractor', subcontractor, ['/his', his]),
  ]) {
    testWidgets('$who: read in the sun, pressed with a thumb', (tester) async {
      final phone = make(), seen = tester.ensureSemantics();
      // A long phone: what is half under the edge has no colour to measure.
      await openApp(tester, phone: phone, size: const Size(360, 2400));
      for (final path in pages) {
        phone.container.read(routerProvider).go(path);
        await settle(tester);
        await expectLater(
          tester,
          meetsGuideline(CustomMinimumContrastGuideline(finder: written)),
          reason: path,
        );
        await expectLater(
          tester,
          meetsGuideline(androidTapTargetGuideline),
          reason: path,
        );
      }
      seen.dispose();
      await closeApp(tester, phone);
    });
  }
}
