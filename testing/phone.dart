import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/app/app.dart';
import 'package:hydra_v0/app/start.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/api/providers.dart';
import 'package:hydra_v0/core/capture/providers.dart';
import 'package:hydra_v0/core/db/app_database.dart';
import 'package:hydra_v0/core/db/providers.dart';
import 'package:hydra_v0/core/session/phone_lock.dart';
import 'package:hydra_v0/core/session/providers.dart';
import 'package:hydra_v0/core/session/test_version.dart';
import 'package:hydra_v0/core/session/token_store.dart';
import 'package:hydra_v0/core/sync/providers.dart';
import 'package:hydra_v0/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart' show Icons, TextField;

import 'fakes.dart';

const signedIn = SignedIn(
  personId: 'person',
  personName: 'Chef Exemple',
  token: 'token',
);

const siteId = '00000000-0000-4000-8000-0000000000a1';
const boxId = '00000000-0000-4000-8000-0000000000c1';
const articleId = '00000000-0000-4000-8000-0000000000b1';
const lineId = '00000000-0000-4000-8000-0000000000d1';
const pieceId = '00000000-0000-4000-8000-0000000000e1';
const messageId = '00000000-0000-4000-8000-000000000041';

String example(String name) =>
    File('contract/examples/$name.json').readAsStringSync();

/// What the server says at the start: that of before, or that of the site mode.
String startPage({required bool site}) {
  final start = jsonDecode(example('start-response')) as Map<String, dynamic>
    ..remove('things');
  if (site) {
    final more = jsonDecode(example('need-start-response')) as Map;
    start['things'] = more['things'];
    ((start['sites'] as List).single as Map)['usual'] =
        ((more['sites'] as List).single as Map)['usual'];
    final trucks = jsonDecode(example('arrival-start-response')) as Map;
    ((start['sites'] as List).single as Map)['awaited'] =
        ((trucks['sites'] as List).single as Map)['awaited'];
  }
  return jsonEncode(start);
}

/// A phone where only the plugins, the server and the clock are false.
class FakePhone {
  /// [shareIn]: the switch of « Partager », off as in the product. [places]:
  /// the server knows the lines and the structures of the site. [test]: the
  /// version tried by hand. [site]: the server of « Matériel » and of the
  /// evening (T371 to T374); without it, a server of before.
  FakePhone({
    SignedIn? person = signedIn,
    AppDatabase? database,
    bool shareIn = false,
    bool places = false,
    TestVersion? test,
    bool site = false,
  }) : db = database ?? AppDatabase(NativeDatabase.memory()),
       tokens = FakeTokenStore(person) {
    server.pages[HydraPage.start] = Fetched(startPage(site: site), 'v1');
    server.pages[HydraPage.money] = Fetched(example('money-response'), 'v1');
    if (site) {
      server.eveningPage =
          jsonDecode(example('evening-response')) as Map<String, dynamic>;
    }
    if (places) {
      server.pages[HydraPage.places] = Fetched(
        example('places-response'),
        'v1',
      );
    }
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...appOverrides(person),
        databaseProvider.overrideWithValue(db),
        hydraApiProvider.overrideWithValue(server),
        cameraProvider.overrideWithValue(camera),
        scannerProvider.overrideWithValue(scanner),
        voiceProvider.overrideWithValue(voice),
        shareProvider.overrideWithValue(share),
        shareInProvider.overrideWithValue(shareIn),
        testVersionProvider.overrideWithValue(test),
        speakerProvider.overrideWithValue(speaker),
        locationProvider.overrideWithValue(location),
        factsProvider.overrideWithValue(facts),
        fileStoreProvider.overrideWithValue(files),
        clockProvider.overrideWithValue(clock.now),
        tokenStoreProvider.overrideWithValue(tokens),
        phoneNameProvider.overrideWithValue(() async => 'Téléphone exemple'),
        networkProvider.overrideWithValue(network),
        backgroundJobProvider.overrideWithValue(job),
        reminderProvider.overrideWithValue(reminder),
        phoneLockProvider.overrideWithValue(lock),
        appVisibleProvider.overrideWithValue(() => visible),
      ],
    );
  }

  final AppDatabase db;
  final FakeTokenStore tokens;
  final server = FakeServer();
  final camera = FakeCamera();
  final scanner = FakeScanner();
  final voice = FakeVoice();
  final speaker = FakeSpeaker();
  final share = FakeShare();
  final location = FakeLocation();
  final facts = FakeFacts();
  final files = FakeFiles();
  final clock = FakeClock();
  final network = FakeNetwork();
  final job = FakeJob();
  final reminder = FakeReminder();
  final lock = FakeLock();

  /// The app is in front of the person.
  bool visible = false;
  late final ProviderContainer container;

  Future<void> close() async {
    container.dispose();
    await db.close();
  }
}

/// Opens the app, on a small phone of 360 × 640 by default.
Future<FakePhone> openApp(
  WidgetTester tester, {
  FakePhone? phone,
  Size size = const Size(360, 640),
  double textScale = 1,
}) async {
  final it = phone ?? FakePhone();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..localesTestValue = const [Locale('fr')]
    ..textScaleFactorTestValue = textScale;
  addTearDown(() async {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(container: it.container, child: const HydraApp()),
  );
  await settle(tester);
  return it;
}

/// Lets the database answer, then the screen draw. Dart ends some futures
/// outside the time of the test: without a real turn, a synchronisation never
/// finishes here, and the next one waits for it.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Scrolls the home page of a small phone with a large text.
Future<void> seeOnHome(WidgetTester tester, String label) =>
    tester.scrollUntilVisible(
      find.text(label),
      100,
      scrollable: find.byType(Scrollable).first,
    );

/// Opens « Écrire (facultatif) », closed at the end of every page.
Future<void> openWriting(
  WidgetTester tester, [
  String label = 'Écrire (facultatif)',
]) async {
  final line = find.text(label);
  await tester.scrollUntilVisible(line, 80);
  await tester.ensureVisible(line);
  await tester.pump();
  await tester.tap(line);
  await settle(tester);
}

/// Writes in one of its fields; each field scrolls too.
Future<void> writeIn(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(TextField, label);
  await tester.scrollUntilVisible(
    field,
    80,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.enterText(field, text);
  await settle(tester);
}

/// Types a number on the keys of the app: « 48,5 ».
Future<void> typeNumber(WidgetTester tester, String number) async {
  for (final key in number.replaceAll(',', '.').split('')) {
    final button = find.byKey(Key('key-$key'));
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
  }
  await settle(tester);
}

/// Touches the switch of the home page, then the language by its own name.
Future<void> changeLanguage(WidgetTester tester, String name) async {
  await tester.tap(find.byIcon(Icons.translate));
  await settle(tester);
  await tester.tap(find.text(name));
  await settle(tester);
}

/// The « back » of Android.
Future<void> goBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}

/// Closes the page, so that no timer or stream stays behind the test.
Future<void> closeApp(WidgetTester tester, FakePhone phone) async {
  await tester.pumpWidget(const SizedBox());
  phone.container.dispose();
  await tester.pump(const Duration(seconds: 10));
  await phone.db.close();
}

/// The real letters of Android, from the Flutter tools, for a test that
/// measures a width. Arabic has none there: its squares are wider than the
/// real letters, so a page that holds them holds the real ones.
Future<void> loadLetters() async {
  final tools = File(Platform.resolvedExecutable).parent.parent;
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? tools.parent.path;
  final letters = FontLoader(Hy.font);
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    final file = File(
      '$sdk/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf',
    );
    letters.addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
  }
  await letters.load();
}
