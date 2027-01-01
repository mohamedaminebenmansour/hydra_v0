import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/api/models/entry_answers.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

/// T384: our foreman answers a subcontractor with one touch, and it leaves like
/// every entry, without internet too.
void main() {
  final fr = lookupL10n(const Locale('fr'));

  FakePhone foreman() => FakePhone()
    ..server.pages[HydraPage.start] = Fetched(
      example('proposal-start-response'),
      '9',
    );

  Future<void> touch(WidgetTester tester, String word) async {
    await tester.ensureVisible(find.text(word));
    await settle(tester);
    await tester.tap(find.text(word));
    await settle(tester);
  }

  testWidgets('one touch says yes, then the next one is asked', (tester) async {
    final phone = await openApp(tester, phone: foreman());
    expect(find.textContaining('3 Maçon'), findsOneWidget);
    expect(find.text(fr.subMore(1)), findsOneWidget);
    await touch(tester, fr.subConfirm);
    expect(find.textContaining('3 Maçon'), findsNothing);
    expect(find.text(fr.subConfirmProblem), findsOneWidget);
    await touch(tester, fr.subNo);
    await touch(tester, fr.subNoKnown);
    expect(find.text(fr.subNo), findsNothing);
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(
      [for (final e in phone.server.entries.values) e['proposal']],
      [
        {'id': '00000000-0000-4000-8000-000000000041', 'accepted': true},
        {
          'id': '00000000-0000-4000-8000-000000000042',
          'accepted': false,
          'reason': 'KNOWN',
        },
      ],
    );
    await closeApp(tester, phone);
  });

  testWidgets('« Annuler » asks again, nothing leaves', (tester) async {
    final phone = await openApp(tester, phone: foreman());
    await touch(tester, fr.subConfirm);
    await touch(tester, fr.undo);
    expect(find.textContaining('3 Maçon'), findsOneWidget);
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(phone.server.entries, isEmpty);
    await closeApp(tester, phone);
  });

  testWidgets('refused by the server: it is asked again', (tester) async {
    final phone = foreman();
    phone.server.judge = (e) => EntryResult(
      id: e['id'] as String,
      state: 'rejected',
      message: 'La fiche de ce jour est déjà écrite.',
    );
    await openApp(tester, phone: phone);
    await touch(tester, fr.subConfirm);
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(find.textContaining('3 Maçon'), findsOneWidget);
    await closeApp(tester, phone);
  });
}
