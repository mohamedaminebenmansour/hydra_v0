import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/capture/photo_image.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/ui/photos.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// T396: the photo is seen large and taken again on site; what cannot be read
/// is said at once, not at the office.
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
  Finder thumb() => find.byType(PhotoThumb);

  Future<FakePhone> withPhoto(WidgetTester tester) async {
    final phone = await openApp(tester);
    phone.files.folder = Directory.systemTemp.createTempSync();
    addTearDown(() => phone.files.folder!.deleteSync(recursive: true));
    await touch(tester, find.text(words.work));
    await touch(tester, shutter());
    return phone;
  }

  testWidgets('seen large, then taken again: 3 touches more', (tester) async {
    final phone = await withPhoto(tester);
    touches = 0;
    await touch(tester, thumb());
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await touch(tester, find.text(words.photoAgain));
    phone.clock.add(const Duration(minutes: 3));
    await touch(tester, shutter());
    expect(touches, 3);
    expect(thumb(), findsOneWidget, reason: 'the new one takes its place');
    expect(phone.camera.shots, 2);
    // The hour said is that of the photo that leaves.
    await touch(tester, thumb());
    expect(find.textContaining('à 08:03'), findsWidgets);
    await closeApp(tester, phone);
  });

  testWidgets('« Reprendre », then no photo: the first one stays', (
    tester,
  ) async {
    final phone = await withPhoto(tester);
    await touch(tester, thumb());
    await touch(tester, find.text(words.photoAgain));
    await touch(tester, find.text(words.goOn));
    expect(thumb(), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('a photo that cannot be read: said at once, taken again', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.work));
    phone.files.broken = true;
    await touch(tester, shutter());
    expect(find.text(words.photoBad), findsOneWidget);
    expect(phone.files.kept, isEmpty);
    phone.files.broken = false;
    await touch(tester, shutter());
    expect(thumb(), findsOneWidget);
    expect(touches, 3);
    await closeApp(tester, phone);
  });

  testWidgets('sent: seen, never taken again', (tester) async {
    final phone = await withPhoto(tester);
    await touch(tester, find.text(words.send));
    await touch(tester, find.text(words.tabMine));
    await touch(tester, thumb());
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text(words.photoAgain), findsNothing);
    expect(find.textContaining('Prise dans HYDRA le'), findsWidgets);
    await closeApp(tester, phone);
  });

  test('a whole picture, a piece of it, and something else', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final whole = File('testing/photo.jpg').readAsBytesSync();
    expect(await isWholePhoto(whole), isTrue);
    expect(await isWholePhoto(whole.sublist(0, whole.length ~/ 2)), isFalse);
    expect(await isWholePhoto(whole.sublist(0, 0)), isFalse);
    expect(await isWholePhoto(File('pubspec.yaml').readAsBytesSync()), isFalse);
  });
}
