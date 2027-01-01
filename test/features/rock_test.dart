import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/fakes.dart';
import '../../testing/phone.dart';

final words = L10nFr();

/// T398: the rock begins, the rock ends: one touch and one photo each, at two
/// moments, without network, and it may finish another day.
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
  Finder button(String text) => find.widgetWithText(FilledButton, text);

  Future<Entry> saved(WidgetTester tester, FakePhone phone) async =>
      (await tester.runAsync(
        () => phone.container.read(entryRepositoryProvider).watchMine().first,
      ))!.first;

  /// The example, with one line and what is [open].
  FakePhone onSite({List<Object>? open = const []}) {
    final phone = FakePhone(places: true);
    final all = jsonDecode(example('places-response')) as Map<String, dynamic>;
    final site = (all['sites'] as List).first as Map<String, dynamic>
      ..['structures'] = <Object>[]
      ..['works'] = <Object>[]
      ..['difficult'] = <Object>[]
      ..['problems'] = <Object>[];
    open == null ? site.remove('rocks') : site['rocks'] = open;
    phone.server.pages[HydraPage.places] = Fetched(jsonEncode(all), 'x');
    return phone;
  }

  testWidgets('begins at 4 touches, ends the next day at 3, no network', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: onSite());
    phone.network.link = Network.none;
    phone.location.stands = FakeLocation.at(36.80061, 10.18);
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.rockBegins));
    expect(find.textContaining('entre P1 et P2, à 68 m de P1'), findsOneWidget);
    expect(find.text(words.quantity), findsNothing, reason: 'never a quantity');
    await touch(tester, button(words.rockSend(words.rockBegins)));
    expect(touches, 4);
    final begin = await saved(tester, phone);
    expect(begin.draft.toServer()['place'], {
      'lineId': lineId,
      'step': 'Tranchée',
      'toPk': 68,
      'rock': 'BEGIN',
      'found': true,
      'pictured': true,
    });

    // The next morning, still without network.
    phone.clock.add(const Duration(days: 1));
    phone.location.stands = FakeLocation.at(36.80081, 10.18);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    touches = 0;
    expect(find.textContaining('Rocher commencé'), findsOneWidget);
    await touch(tester, find.text(words.rockEnds));
    await touch(tester, shutter());
    expect(find.textContaining('entre P1 et P2, à 90 m de P1'), findsOneWidget);
    await touch(tester, button(words.rockSend(words.rockEnds)));
    expect(touches, 3);
    final end = (await saved(tester, phone)).draft.toServer()['place'] as Map;
    expect(
      (end['rock'], end['rockId'], end['toPk']),
      ('END', begin.draft.id, 90),
    );
    expect(find.textContaining('Rocher commencé'), findsNothing);

    phone.network.link = Network.wifi;
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(phone.server.entries, hasLength(2));
    await closeApp(tester, phone);
  });

  testWidgets(
    'begun by somebody else: seen here, and « Changer » at the metre',
    (tester) async {
      final rock = {
        'id': '00000000-0000-4000-8000-000000000061',
        'lineId': lineId,
        'pk': 68,
        'where': 'entre P1 et P2, à 68 m de P1',
        'day': '2026-12-23',
        'who': 'Autre Exemple',
      };
      final phone = await openApp(tester, phone: onSite(open: [rock]));
      phone.location.stands = FakeLocation.at(36.80081, 10.18);
      await touch(tester, find.text(words.rockEnds));
      await touch(tester, shutter());
      await touch(
        tester,
        find.byTooltip('${words.rockMetre} : ${words.rockMore}'),
      );
      expect(find.textContaining('à 91 m de P1'), findsOneWidget);
      await touch(tester, button(words.rockSend(words.rockEnds)));
      final place =
          (await saved(tester, phone)).draft.toServer()['place'] as Map;
      expect(place['found'], isNull, reason: 'said by the person now');
      expect((place['rockId'], place['toPk']), (rock['id'], 91));
      await closeApp(tester, phone);
    },
  );

  testWidgets('no position: the person says the place, nothing is guessed', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: onSite());
    phone.location.stands = null;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.rockBegins));
    expect(find.text(words.placeNeeds), findsOneWidget);
    await touch(tester, find.text(words.rockWhere));
    await touch(tester, find.widgetWithText(ListTile, 'P1 + 10 m'));
    expect(find.textContaining('à 10 m de P1'), findsOneWidget);
    await touch(tester, button(words.rockSend(words.rockBegins)));
    expect(touches, 6);
    await closeApp(tester, phone);
  });

  /// T415: nobody has to answer the mark of a rock. A server of before says
  /// nothing of it: the entry stays « Au bureau ».
  for (final (step, state, shown) in [
    ('NOTED', 'PENDING', words.stateNoted),
    (null, 'PENDING', words.stateSent),
    (null, 'REFUSED', words.stateRefused),
  ]) {
    testWidgets('a mark at the office: $state, $step', (tester) async {
      final phone = onSite();
      phone.clock.time = DateTime.utc(2026, 12, 24, 12);
      final page = jsonDecode(example('mine-response')) as Map<String, dynamic>;
      final line = (page['items'] as List).first as Map<String, dynamic>;
      page['items'] = [
        {...line, 'state': state, 'step': step, 'result': null},
      ];
      phone.server.pages[HydraPage.mine] = Fetched(jsonEncode(page), 'mark');
      await openApp(tester, phone: phone);
      await touch(tester, find.text(words.tabMine));
      expect(find.textContaining(shown), findsWidgets);
      if (step != null) expect(find.text(words.stateSent), findsNothing);
      await closeApp(tester, phone);
    });
  }

  testWidgets('a server of before: nothing of the rock is offered', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: onSite(open: null));
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    expect(find.text(words.rockBegins), findsNothing);
    await closeApp(tester, phone);
  });

  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = onSite();
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      phone.location.stands = FakeLocation.at(36.80061, 10.18);
      await openApp(tester, phone: phone, textScale: 1.5);
      final said = lookupL10n(Locale(language));
      await touch(tester, find.text(said.work));
      await touch(tester, shutter());
      await touch(tester, find.text(said.rockBegins));
      await touch(tester, button(said.rockSend(said.rockBegins)));
      expect(find.text(said.rockEnds), findsOneWidget);
      await closeApp(tester, phone);
    });
  }

  testWidgets('the pipe over a rock not measured: one touch says why', (
    tester,
  ) async {
    final phone = onSite();
    final all =
        jsonDecode(phone.server.pages[HydraPage.places]!.body)
            as Map<String, dynamic>;
    ((all['sites'] as List).first as Map)['rockToMeasure'] = [
      {'lineId': lineId, 'from': 70, 'to': 90},
    ];
    phone.server.pages[HydraPage.places] = Fetched(jsonEncode(all), 'y');
    await openApp(tester, phone: phone);
    phone.network.link = Network.none;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    Future<void> lay() async {
      await touch(tester, find.text(words.placeTitle));
      await touch(tester, find.text('Conduite 1'));
      await touch(tester, find.text('Pose'));
      await touch(tester, find.text('P2'));
    }

    await lay();
    expect(find.textContaining('Rocher ici, 20'), findsOneWidget);
    final before = touches;
    await touch(tester, find.text(words.rockNoWait));
    await touch(tester, find.widgetWithText(FilledButton, words.send));
    expect(touches - before, 2, reason: 'one touch more than before');
    final said = (await saved(tester, phone)).draft.toServer()['place'] as Map;
    expect(said['why'], 'NO_WAIT');
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
  });

  testWidgets('no rock, or a server of before: nothing more is asked', (
    tester,
  ) async {
    await openApp(tester, phone: onSite());
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, find.text('Conduite 1'));
    await touch(tester, find.text('Pose'));
    await touch(tester, find.text('P2'));
    expect(find.text(words.rockNoWait), findsNothing);
  });
}
