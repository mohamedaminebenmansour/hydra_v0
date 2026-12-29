import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();
const order = 'Fournisseur Exemple · BC-1';

/// T372: the awaited order is proposed, one picture says the rest.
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

  Finder shutter() => find.byKey(const Key('shutter'));
  Finder send() => find.widgetWithText(FilledButton, words.send);

  Future<void> open(WidgetTester tester) async {
    await touch(tester, find.text(words.material));
    await touch(tester, find.text(words.needArrived));
  }

  /// The five seconds of « Annuler », then the network.
  Future<Map<String, dynamic>> arrived(
    WidgetTester tester,
    FakePhone phone,
  ) async {
    phone.network.link = Network.wifi;
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    return phone.server.entries.values.last;
  }

  testWidgets('one truck awaited, all is there: 5 touches with the photo of '
      'the paper', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    phone.network.link = Network.none;
    await open(tester);
    await touch(tester, shutter());
    expect(find.text(order), findsOneWidget);
    expect(find.textContaining("Tuyau d'essai"), findsOneWidget);
    await touch(tester, find.text(words.deliveryAll));
    await touch(tester, send());
    expect(touches, 5);
    final entry = await arrived(tester, phone);
    expect(entry['kind'], 'RECEPTION');
    expect(entry['orderId'], '00000000-0000-4000-8000-0000000000e1');
    expect(entry['arrived'], 'ALL');
    expect(entry['files'], 1);
    await closeApp(tester, phone);
  });

  testWidgets('damaged, without a photo, another order: it still leaves', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(site: true));
    await open(tester);
    await touch(tester, find.text(words.withoutPhoto));
    await touch(tester, find.text(order));
    await touch(tester, find.text(words.arrivedNoOrder));
    expect(find.text(words.supplier), findsOneWidget);
    expect(tester.widget<FilledButton>(send()).onPressed, isNull);
    await touch(tester, find.text(words.arrivedDamaged));
    expect(find.text(words.arrivedSay), findsOneWidget);
    await touch(tester, send());
    final entry = await arrived(tester, phone);
    expect(entry['orderId'], isNull);
    expect(entry['arrived'], 'DAMAGED');
    await closeApp(tester, phone);
  });

  testWidgets('two trucks awaited: none is guessed', (tester) async {
    final phone = FakePhone(site: true);
    final start = jsonDecode(startPage(site: true)) as Map<String, dynamic>;
    final awaited = ((start['sites'] as List).single as Map)['awaited'] as List;
    awaited.add({
      ...awaited.single as Map,
      'id': '00000000-0000-4000-8000-0000000000e2',
      'label': 'BC-2',
    });
    phone.server.pages[HydraPage.start] = Fetched(jsonEncode(start), 'v2');
    await openApp(tester, phone: phone);
    await open(tester);
    await touch(tester, shutter());
    expect(find.text(words.arrivedOrder), findsOneWidget);
    await touch(tester, find.text('Fournisseur Exemple · BC-2'));
    await touch(tester, find.text(words.deliveryMissing));
    await touch(tester, send());
    expect(touches, 6);
    final entry = await arrived(tester, phone);
    expect(entry['orderId'], endsWith('e2'));
    expect(entry['arrived'], 'MISSING');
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
      await touch(tester, find.text(said.arrivedDamaged));
      expect(find.text(said.arrivedSay), findsOneWidget);
      await closeApp(tester, phone);
    });
  }
}
