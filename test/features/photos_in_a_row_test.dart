import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/form/photo_before.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/ui/photos.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/drafts.dart';
import '../../testing/fakes.dart';
import '../../testing/phone.dart';

final words = L10nFr();

/// T373: several photos in a row, then the voice; what was here before; who
/// looked at it.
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
  Finder more() => find.byKey(const Key('more'));

  testWidgets('three photos and a voice, without network: 6 touches', (
    tester,
  ) async {
    final phone = await openApp(tester);
    phone.network.link = Network.none;
    await touch(tester, find.text(words.work));
    await touch(tester, more());
    await touch(tester, more());
    expect(find.text(words.photosTaken(2)), findsOneWidget);
    await touch(tester, shutter());
    await touch(tester, find.text(words.voiceAdd));
    await touch(tester, find.text(words.send));
    expect(touches, 6);
    expect(phone.location.readings, 1, reason: 'one position for all (C2)');
    phone.network.link = Network.wifi;
    phone.clock.add(EntryRepository.undoTime);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(phone.server.entries.values.single['files'], 4);
    expect(phone.server.files, hasLength(4));
    expect(phone.server.files.values.first.kind, 'VOICE');
    await closeApp(tester, phone);
  });

  testWidgets('five at most: the fifth is taken by the large button', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.work));
    for (var i = 0; i < 6; i++) {
      await touch(tester, more());
    }
    expect(phone.camera.shots, 4);
    await touch(tester, shutter());
    expect(find.byType(PhotoThumb), findsNWidgets(5));
    expect(find.text(words.addPhoto), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('the application is killed between two photos: they are kept', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.work));
    await touch(tester, more());
    await touch(tester, more());
    // Killed: nothing is said to the page.
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    final again = FakePhone(database: phone.db);
    await openApp(tester, phone: again);
    await touch(tester, find.text(words.work));
    expect(find.byType(PhotoThumb), findsNWidgets(2));
    phone.container.dispose();
    await closeApp(tester, again);
  });

  testWidgets('what was here the last time is in a corner of the camera', (
    tester,
  ) async {
    final phone = FakePhone(places: true);
    await tester.runAsync(
      () => phone.container.read(entryRepositoryProvider).save(placedDraft()),
    );
    await openApp(tester, phone: phone);
    await touch(tester, find.text(words.work));
    expect(find.text(words.photoBefore), findsOneWidget);
    // In the corner: the camera keeps all its room.
    expect(tester.getTopLeft(find.byType(PhotoBefore)).dx, lessThan(40));
    expect(
      tester
          .getSize(
            find
                .ancestor(
                  of: find.byType(PhotoBefore),
                  matching: find.byType(Stack),
                )
                .first,
          )
          .width,
      greaterThanOrEqualTo(300),
    );
    await goBack(tester);
    // Another line of the plan, far from here: nothing is shown.
    await touch(tester, find.text(words.problem));
    expect(find.text(words.photoBefore), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('« Vu par … », with the result', (tester) async {
    final phone = FakePhone();
    phone.server.pages[HydraPage.mine] = Fetched(
      example('mine-response'),
      'm1',
    );
    await openApp(tester, phone: phone);
    await touch(tester, find.text(words.tabMine));
    await tester.scrollUntilVisible(find.textContaining('Vu par'), 200);
    await tester.scrollUntilVisible(find.textContaining('38 ML'), 200);
    expect(find.textContaining('Vu par'), findsWidgets);
    await closeApp(tester, phone);
  });

  for (final language in ['fr', 'ar', 'en']) {
    testWidgets('large text on a small phone: $language', (tester) async {
      final phone = FakePhone(places: true);
      await tester.runAsync(() async {
        await chooseLanguage(phone.db, language);
        await phone.container.read(entryRepositoryProvider).save(placedDraft());
      });
      phone.location.stands = FakeLocation.at(36.8009, 10.18);
      await openApp(tester, phone: phone, textScale: 1.5);
      final said = lookupL10n(Locale(language));
      await seeOnHome(tester, said.work);
      await touch(tester, find.text(said.work));
      await touch(tester, more());
      expect(find.text(said.photosTaken(1)), findsOneWidget);
      await touch(tester, find.text(said.goOn));
      await closeApp(tester, phone);
    });
  }
}
