import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/app/app.dart';
import 'package:hydra_v0/app/start.dart';
import 'package:hydra_v0/core/api/http_hydra_api.dart';
import 'package:hydra_v0/core/api/providers.dart';
import 'package:hydra_v0/core/capture/captured.dart';
import 'package:hydra_v0/core/capture/ports.dart';
import 'package:hydra_v0/core/capture/providers.dart';
import 'package:hydra_v0/core/db/providers.dart';
import 'package:hydra_v0/core/session/phone_lock.dart';
import 'package:hydra_v0/core/session/providers.dart';
import 'package:hydra_v0/core/sync/providers.dart';
import 'package:material_ui/material_ui.dart' show TextField;

import '../fakes.dart';
import '../phone.dart';

/// T418: a person who touches the real app, on a real server. The screens, the
/// outbox and the calls are the real ones; only what Android gives is false
/// (camera, position, network): it is not a test on a real phone. Played by
/// hand, never by GitHub:
/// `flutter test testing/live/play.dart`, with `HYDRA_URL`, `STEPS` (a file,
/// one order per line), `OUT` (the pictures) and `AT` (« 36.1,9.1 »).
///
/// The orders: `tap words`, `tap 2 words` (the second one), `press key` (a
/// button without words), `write field | text`,
/// `keys 48,5`, `see words`, `say` (prints the page), `shot name`, `back`,
/// `down`, `wait seconds`. A line with « # » is a title: the touches since the
/// last one are printed. `$EMAIL`, `$SECRET` and `$CODE` come from outside.
void main() {
  final binding = LiveTestWidgetsFlutterBinding.ensureInitialized();
  final env = Platform.environment;
  final out = Directory(env['OUT']!)..createSync(recursive: true);

  testWidgets('the steps of ${env['STEPS']}', (tester) async {
    HttpOverrides.global = null;
    await _fonts();
    final phone = FakePhone(person: null);
    final frame = GlobalKey();
    await binding.setSurfaceSize(const Size(390, 844));
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    final app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...appOverrides(null),
        databaseProvider.overrideWithValue(phone.db),
        hydraApiProvider.overrideWithValue(
          HttpHydraApi(Uri.parse(env['HYDRA_URL']!)),
        ),
        cameraProvider.overrideWithValue(_Camera()),
        scannerProvider.overrideWithValue(phone.scanner),
        voiceProvider.overrideWithValue(phone.voice),
        shareProvider.overrideWithValue(phone.share),
        speakerProvider.overrideWithValue(phone.speaker),
        locationProvider.overrideWithValue(_Place(env['AT'])),
        factsProvider.overrideWithValue(phone.facts),
        fileStoreProvider.overrideWithValue(_Files(out)),
        tokenStoreProvider.overrideWithValue(phone.tokens),
        phoneNameProvider.overrideWithValue(() async => 'Téléphone exemple'),
        networkProvider.overrideWithValue(phone.network),
        backgroundJobProvider.overrideWithValue(phone.job),
        reminderProvider.overrideWithValue(phone.reminder),
        phoneLockProvider.overrideWithValue(phone.lock),
        appVisibleProvider.overrideWithValue(() => true),
      ],
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: frame,
        child: UncontrolledProviderScope(
          container: app,
          child: const HydraApp(),
        ),
      ),
    );
    Future<void> wait(num seconds) async {
      for (var i = 0; i < seconds * 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Finder words(String said) {
      // « 30 U » is written with a space that never ends a line.
      final any = RegExp.escape(said).replaceAll(' ', r'\s');
      final exact = find.textContaining(RegExp('^$any\$')).hitTestable();
      return exact.evaluate().isNotEmpty
          ? exact
          : find.textContaining(RegExp(any)).hitTestable();
    }

    Future<Finder> seen(String said) async {
      for (var i = 0; i < 72; i++) {
        if (words(said).evaluate().isNotEmpty) return words(said);
        // Lower on the page: a person scrolls.
        final lists = find.byType(Scrollable).hitTestable();
        if (i % 6 == 5 && lists.evaluate().isNotEmpty) {
          await tester.drag(lists.last, Offset(0, i < 48 ? -300 : 700));
        }
        await wait(0.3);
      }
      fail('« $said » is not on the page:\n${_page()}');
    }

    await wait(1);
    var touches = 0;
    for (var line in File(env['STEPS']!).readAsLinesSync()) {
      if (line.trim().isEmpty) continue;
      if (line.startsWith('#')) {
        stdout.writeln('  touches: $touches\n$line');
        touches = 0;
        continue;
      }
      for (final word in ['EMAIL', 'SECRET', 'CODE']) {
        line = line.replaceAll('\$$word', env[word] ?? '');
      }
      final cut = line.indexOf(' ');
      final order = cut < 0 ? line : line.substring(0, cut);
      final rest = cut < 0 ? '' : line.substring(cut + 1).trim();
      switch (order) {
        case 'tap':
          final which = RegExp(r'^(\d) (.+)$').firstMatch(rest);
          final it = await seen(which?.group(2) ?? rest);
          touches++;
          await tester.tap(it.at(int.parse(which?.group(1) ?? '1') - 1));
          await wait(0.8);
        case 'press':
          // A button without words: its key, or what it says to a blind person.
          final key = find.byKey(Key(rest));
          final it = key.evaluate().isEmpty ? find.byTooltip(rest) : key;
          await tester.ensureVisible(it.first);
          touches++;
          await tester.tap(it.first);
          await wait(0.8);
        case 'write':
          final [field, text] = rest.split(' | ');
          // The label of a field is not a thing that a finger touches.
          final it = find.byWidgetPredicate(
            (w) => w is TextField && w.decoration?.labelText == field,
          );
          await tester.ensureVisible(it);
          await tester.enterText(it, text);
          await wait(0.3);
        case 'keys':
          for (final key in rest.replaceAll(',', '.').split('')) {
            await tester.ensureVisible(find.byKey(Key('key-$key')));
            await wait(0.1);
            touches++;
            await tester.tap(find.byKey(Key('key-$key')));
            await wait(0.1);
          }
          await wait(0.5);
        case 'see':
          await seen(rest);
        case 'say':
          stdout.writeln(_page());
        case 'back':
          await binding.handlePopRoute();
          await wait(0.8);
        case 'down':
          await tester.drag(
            find.byType(Scrollable).hitTestable().last,
            const Offset(0, -350),
          );
          await wait(0.5);
        case 'wait':
          await wait(num.parse(rest));
        case 'shot':
          final paper =
              frame.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await paper.toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '${out.path}/$rest-390.png',
          ).writeAsBytesSync(png!.buffer.asUint8List());
        default:
          fail('unknown order: $line');
      }
    }
    await tester.pumpWidget(const SizedBox());
    await wait(1);
    app.dispose();
  }, timeout: const Timeout(Duration(minutes: 5)));
}

/// All the words of the page, from top to bottom.
String _page() => [
  for (final e in find.byType(RichText).hitTestable().evaluate())
    (e.widget as RichText).text.toPlainText(),
].join('\n');

/// The letters of a phone; without them a test draws squares.
Future<void> _fonts() async {
  final folder = File(Platform.resolvedExecutable).parent.parent;
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? folder.parent.path;
  final place = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(File('$place/$name').readAsBytesSync());
  final letters = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold', 'Black']) {
    letters.addFont(read('Roboto-$w.ttf'));
  }
  await letters.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('MaterialIcons-Regular.otf'))).load();
}

class _Camera extends FakeCamera {
  @override
  Widget preview() =>
      Image.file(File('testing/photo.jpg'), width: 480, height: 640);
}

/// The person stands still, and the satellites answer now.
class _Place implements LocationPort {
  _Place(String? at)
    : _at = [for (final n in (at ?? '0,0').split(',')) double.parse(n)];
  final List<double> _at;

  @override
  Future<PhonePosition?> read() async => PhonePosition(
    lat: _at[0],
    lng: _at[1],
    accuracyM: 6,
    at: DateTime.now().toUtc(),
    mocked: false,
  );
}

/// Real files: the server checks the print of each one.
class _Files extends FakeFiles {
  _Files(this._out);
  final Directory _out;

  @override
  Future<CapturedFile> keepPhoto(String id, String rawPath) async {
    final bytes = [
      ...File('testing/photo.jpg').readAsBytesSync(),
      ...id.codeUnits,
    ];
    final path = '${_out.path}/$id.jpg';
    File(path).writeAsBytesSync(bytes);
    kept.add(path);
    return CapturedFile(
      id: id,
      kind: MediaKind.photo,
      path: path,
      sha256: '${sha256.convert(bytes)}',
    );
  }
}
