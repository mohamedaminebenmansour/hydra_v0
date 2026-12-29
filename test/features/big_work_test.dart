import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/capture/captured.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/ui/pic_choice.dart';
import 'package:hydra_v0/core/ui/pictures.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// T393: the big work first, only when the chantier has several.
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
  Finder row(String text) => find.widgetWithText(ListTile, text);

  Future<Entry> saved(WidgetTester tester, FakePhone phone) async =>
      (await tester.runAsync(
        () => phone.container.read(entryRepositoryProvider).watchMine().first,
      ))!.first;

  /// The example, changed.
  FakePhone withSite(void Function(Map<String, dynamic> site) change) {
    final phone = FakePhone(places: true);
    final all = jsonDecode(example('places-response')) as Map<String, dynamic>;
    change((all['sites'] as List).first as Map<String, dynamic>);
    phone.server.pages[HydraPage.places] = Fetched(jsonEncode(all), 'x');
    return phone;
  }

  testWidgets('a pipe among two works: chosen by its picture, 6 touches', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    phone.network.link = Network.none;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    expect(find.text(words.bigOther), findsNothing, reason: 'none here');
    expect(find.text('Tranchée'), findsNothing, reason: 'no work chosen yet');
    await touch(tester, find.text(words.bigPipe));
    expect(find.text(words.stepSteel), findsNothing);
    expect(
      [
        for (final step in ['Tranchée', 'Pose', 'Essai', 'Remblai'])
          tester.widget<PicTile>(find.widgetWithText(PicTile, step)).pic,
      ],
      [Pic.dig, Pic.layPipe, Pic.test, Pic.backfill],
      reason: 'T394: each step its own picture',
    );
    await touch(tester, find.text('Pose'));
    await touch(tester, row('P2'));
    await touch(tester, send());
    expect(touches, 6);
    final place = (await saved(tester, phone)).draft.toServer()['place'];
    expect((place as Map)['lineId'], lineId);
    await closeApp(tester, phone);
  });

  testWidgets('a reservoir: its pieces, never a step of a pipe; the next time '
      'it is proposed, and one touch changes it', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    phone.network.link = Network.none;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.bigTank));
    expect(row('Conduite 1'), findsNothing);
    await touch(tester, row('Réservoir exemple — Voile 1'));
    for (final pipe in ['Tranchée', 'Pose', 'Essai', 'Remblai']) {
      expect(find.text(pipe), findsNothing);
    }
    await touch(tester, find.text(words.stepSteel));
    await touch(tester, send());
    expect(touches, 6);

    phone.clock.add(const Duration(hours: 20));
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    // The pipe passes here, but this person works on the reservoir.
    phone.location.stands = PhonePosition(
      lat: 36.8009,
      lng: 10.18,
      accuracyM: 5,
      at: phone.clock.time,
      mocked: false,
    );
    touches = 0;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeTitle));
    expect(row('Conduite 1'), findsNothing);
    await touch(tester, row('Réservoir exemple — Radier'));
    expect(find.text('Pose'), findsNothing);
    await touch(tester, find.text(words.bigPipe));
    expect(find.text('Pose'), findsOne);
    expect(find.text(words.stepPour), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('one work: no question, the touches of before', (tester) async {
    final phone = await openApp(
      tester,
      phone: withSite((s) {
        s['structures'] = <Object>[];
        s['works'] = <Object>[];
      }),
    );
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    expect(find.text(words.bigWork), findsNothing);
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, row('Conduite 1'));
    await touch(tester, find.text('Pose'));
    await touch(tester, row('P2'));
    await touch(tester, send());
    expect(touches, 7);
    await closeApp(tester, phone);
  });

  Future<Object?> placeSent(WidgetTester tester, FakePhone phone) async =>
      (await saved(tester, phone)).draft.toServer()['place'];

  testWidgets('T395: a station without a plan: 5 touches, then 4 like the last '
      'time, without network', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    phone.network.link = Network.none;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.bigStation));
    expect(find.text('Pose'), findsNothing);
    expect(find.text(words.placeHowFar), findsNothing, reason: 'no metre');
    await touch(tester, find.text('Pompes et équipement'));
    await touch(tester, send());
    expect(touches, 5);
    const place = {
      'workKind': 'STATION',
      'ouvrageId': '00000000-0000-4000-8000-0000000000e5',
      'step': 'Pompes et équipement',
      'pictured': true,
    };
    expect(await placeSent(tester, phone), place);

    phone.clock.add(const Duration(hours: 20));
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    touches = 0;
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.placeAgain));
    await touch(tester, send());
    expect(touches, 4);
    expect(await placeSent(tester, phone), place);
    await closeApp(tester, phone);
  });

  testWidgets('T395: the office has drawn nothing: a photo is still 3 touches, '
      'and the work can be said', (tester) async {
    final phone = await openApp(
      tester,
      phone: withSite((s) => s['id'] = 'another site'),
    );
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    expect(find.text(words.bigWork), findsNothing);
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, row(words.bigPipe));
    await touch(tester, find.text('Pose'));
    await touch(tester, send());
    expect(touches, 6);
    expect(await placeSent(tester, phone), {
      'workKind': 'PIPE',
      'step': 'Pose',
      'pictured': true,
    });
    await closeApp(tester, phone);
  });

  testWidgets('a server of before does not say the kind: « Autre ouvrage »', (
    tester,
  ) async {
    final phone = await openApp(
      tester,
      phone: withSite(
        (s) => ((s['structures'] as List).first as Map).remove('kind'),
      ),
    );
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    await touch(tester, find.text(words.bigOther));
    expect(row('Réservoir exemple — Radier'), findsOne);
    await closeApp(tester, phone);
  });

  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = FakePhone(places: true);
      await tester.runAsync(() => chooseLanguage(phone.db, language));
      await openApp(tester, phone: phone, textScale: 1.5);
      final said = lookupL10n(Locale(language));
      await touch(tester, find.text(said.work));
      await touch(tester, shutter());
      await touch(tester, find.text(said.bigTank));
      await touch(tester, find.byType(ListTile));
      await touch(tester, find.text(said.stepPour));
      expect(find.text(said.placeNeeds), findsNothing);
      await closeApp(tester, phone);
    });
  }
}
