import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/capture/captured.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/form/photo_proof.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// T392: a photo says what it proves; « Il me faut » and « J'ai pris » keep
/// the position.
void main() {
  PhonePosition near(double metres, {bool mocked = false}) => PhonePosition(
    lat: 36.8,
    lng: 10.18,
    accuracyM: metres,
    at: DateTime(2026, 12, 24),
    mocked: mocked,
  );

  test('the sentence of the server (PhotoProofTest)', () async {
    await initializeDateFormatting('fr');
    final at = DateTime(2026, 12, 24, 8, 42);
    String said(PhonePosition? p) => PhotoProof.words(words, at, p);
    expect(
      said(near(8.2)),
      'Prise dans HYDRA le 24/12/2026 à 08:42. Position à 9 m près.',
    );
    expect(said(null), endsWith('Sans position.'));
    expect(
      said(near(1, mocked: true)),
      endsWith('Position simulée, à vérifier.'),
    );
  });

  for (final (label, taken) in [(words.need, false), (words.needTook, true)]) {
    testWidgets('$label: the position leaves with it', (tester) async {
      final phone = await openApp(tester, phone: FakePhone(site: true));
      phone.location.stands = near(8);
      for (final step in [words.material, label, "Tuyau d'essai"]) {
        await tester.ensureVisible(find.text(step).first);
        await tester.tap(find.text(step).first);
        await settle(tester);
      }
      phone.network.link = Network.wifi;
      await tester.tap(find.widgetWithText(FilledButton, words.send));
      await settle(tester);
      phone.clock.add(EntryRepository.undoTime);
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      final entry = phone.server.entries.values.last;
      expect((entry['need'] as Map)['taken'] ?? false, taken);
      expect((entry['position'] as Map)['accuracyM'], 8);
      await closeApp(tester, phone);
    });
  }

  testWidgets('no position: said under the photo, and it leaves', (
    tester,
  ) async {
    final phone = await openApp(tester);
    phone.location.answer = Completer()..complete();
    await tester.tap(find.text(words.problem));
    await settle(tester);
    await tester.tap(find.byKey(const Key('shutter')));
    await settle(tester);
    expect(find.textContaining('Prise dans HYDRA le'), findsOneWidget);
    expect(find.textContaining('Sans position.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, words.send));
    await settle(tester);
    expect(find.text(words.saved), findsOneWidget);
    await closeApp(tester, phone);
  });
}
