import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// T369: earth, rock and sand of the trench of the day, without network.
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

  Future<void> trenchToP2(WidgetTester tester) async {
    await touch(tester, find.text(words.work));
    await touch(tester, find.byKey(const Key('shutter')));
    await touch(tester, find.text(words.placeTitle));
    await touch(tester, find.widgetWithText(ListTile, 'Conduite 1'));
    await touch(tester, find.text('Tranchée'));
    await touch(tester, find.widgetWithText(ListTile, 'P2'));
  }

  Finder send() => find.widgetWithText(FilledButton, words.send);

  Future<List<dynamic>?> sent(WidgetTester tester, FakePhone phone) async {
    final mine = await tester.runAsync(
      () => phone.container.read(entryRepositoryProvider).watchMine().first,
    );
    return (mine!.first.draft.toServer()['place'] as Map)['grounds'] as List?;
  }

  testWidgets('rock in the middle, sand under it: 3 touches more', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    phone.network.link = Network.none;
    await trenchToP2(tester);
    touches = 0;
    await touch(tester, find.text(words.groundBoth));
    await touch(tester, find.text(words.groundPiece('76 m', '84 m')));
    await touch(tester, find.text(words.groundSandRock));
    expect(touches, 3);
    await touch(tester, send());
    expect(await sent(tester, phone), [
      {'kind': 'EARTH', 'from': 60, 'to': 76},
      {'kind': 'ROCK', 'from': 76, 'to': 84},
      {'kind': 'EARTH', 'from': 84, 'to': 100},
      {'kind': 'SAND', 'from': 76, 'to': 84},
    ]);
    await closeApp(tester, phone);
  });

  testWidgets('« Rocher »: one touch; never compulsory; another stretch asks '
      'again', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    await trenchToP2(tester);
    await touch(tester, find.text(words.groundRock));
    await touch(tester, find.text(words.placeHowFar));
    await touch(tester, find.widgetWithText(ListTile, 'P2 + 10 m'));
    await touch(tester, send());
    expect(await sent(tester, phone), isNull);
    await closeApp(tester, phone);
  });

  testWidgets('a step that is not dug does not ask', (tester) async {
    final phone = await openApp(tester, phone: FakePhone(places: true));
    await trenchToP2(tester);
    expect(find.text(words.groundAsk), findsOneWidget);
    await touch(tester, find.text('Pose'));
    await touch(tester, find.widgetWithText(ListTile, 'P2'));
    expect(find.text(words.groundAsk), findsNothing);
    await closeApp(tester, phone);
  });
}
