import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:material_ui/material_ui.dart' show FilledButton;

import '../../testing/phone.dart';

final words = L10nFr();

/// T354, T355: his people and the machines, by touch, without network.
void main() {
  const contract = '00000000-0000-4000-8000-0000000000d1';
  late int touches;

  FakePhone withCompanies() {
    final phone = FakePhone();
    phone.server.pages[HydraPage.start] = Fetched(
      example('team-start-response'),
      'v1',
    );
    return phone;
  }

  Future<void> touch(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    touches++;
    await settle(tester);
  }

  Future<EntryDraft> sent(WidgetTester tester, FakePhone phone) async {
    await touch(tester, find.widgetWithText(FilledButton, words.send));
    final all = await tester.runAsync(
      () => phone.container.read(entryRepositoryProvider).watchMine().first,
    );
    return all!.first.draft;
  }

  setUp(() => touches = 0);

  testWidgets('his people who were not there yesterday: two touches', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: withCompanies());
    await touch(tester, find.text(words.team));
    touches = 0;
    await touch(tester, find.text(words.teamOther));
    await touch(tester, find.text('Coffreur').first);
    expect(touches, 2);
    final draft = await sent(tester, phone);
    expect(draft.toServer()['team'], [
      {'trade': 'Coffreur', 'count': 1, 'hours': 8, 'contractId': contract},
    ]);
    expect(draft.toServer().containsKey('machines'), isFalse);
    await closeApp(tester, phone);
  });

  testWidgets('a machine: one touch; again, nothing is said', (tester) async {
    final phone = await openApp(tester, phone: withCompanies());
    await touch(tester, find.text(words.team));
    final broken = find.byKey(ValueKey('Compacteur ${words.machineBroken}'));
    final works = find.byKey(ValueKey('Compacteur ${words.machineWorks}'));
    await touch(tester, broken);
    await touch(tester, broken);
    expect(find.text(words.teamNobody), findsOneWidget);
    await touch(tester, works);
    await touch(tester, find.byTooltip('${words.teamHours} : ${words.less}'));
    final draft = await sent(tester, phone);
    expect(draft.toServer()['machines'], [
      {'name': 'Compacteur', 'count': 1, 'hours': 7},
    ]);
    expect(draft.toServer().containsKey('team'), isFalse);
    await closeApp(tester, phone);
  });

  testWidgets('his machine is added with his name, and waits', (tester) async {
    final phone = await openApp(tester, phone: withCompanies());
    await touch(tester, find.text(words.team));
    await touch(tester, find.text(words.machineAdd));
    await touch(tester, find.text('Pelle Exemple'));
    await touch(
      tester,
      find.byKey(ValueKey('Pelle Exemple ${words.machineWaits}')),
    );
    final draft = await sent(tester, phone);
    expect(draft.toServer()['machines'], [
      {
        'name': 'Pelle Exemple',
        'count': 1,
        'hours': 0,
        'idle': 'WAITING',
        'contractId': contract,
      },
    ]);
    await closeApp(tester, phone);
  });

  testWidgets('a server from before: no machine is asked', (tester) async {
    final phone = FakePhone();
    phone.server.pages[HydraPage.start] = Fetched(
      example('start-response').replaceFirst('"machines": []', '"x": 0'),
      'v1',
    );
    await openApp(tester, phone: phone);
    await touch(tester, find.text(words.team));
    expect(find.text(words.machineAdd), findsNothing);
    expect(find.text(words.teamOther), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('large text on a small phone', (tester) async {
    final phone = await openApp(tester, phone: withCompanies(), textScale: 2);
    await touch(tester, find.text(words.team));
    await tester.ensureVisible(find.text(words.machineAdd));
    expect(tester.takeException(), isNull);
    await closeApp(tester, phone);
  });
}
