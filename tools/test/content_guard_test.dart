import 'package:test/test.dart';

import '../src/content_guard.dart';
import '../src/project.dart';

const _screen = 'lib/features/work/view/work_screen.dart';

List<String> _rules(Map<String, String> files, [Map<String, String>? base]) =>
    checkContent(
      Project(files: files, base: base ?? const {}),
    ).map((problem) => problem.rule).toList();

List<String> _body(String body, [String path = _screen]) =>
    _rules({path: 'final x = $body;'});

void main() {
  test('K4: a text for the user is refused in the code', () {
    expect(_body("Text('Envoyer')"), ['K4']);
    expect(_body("const Text('إرسال')"), ['K4']);
    expect(_body("Button(label: 'Envoyer')"), ['K4']);
    expect(_body('Text(words.send)'), isEmpty);
    expect(_body("Text('±')"), isEmpty);
    expect(_body("Key('send-button')"), isEmpty);
  });

  test('K4: French, Arabic and English say the same things', () {
    List<String> said(String fr, String ar, String en) => _rules({
      'lib/core/l10n/app_fr.arb': fr,
      'lib/core/l10n/app_ar.arb': ar,
      'lib/core/l10n/app_en.arb': en,
    });
    const one = '{"send":"a"}';
    const two = '{"send":"a","ok":"b"}';
    expect(said(one, one, one), isEmpty);
    expect(said(two, one, one), ['K4', 'K4']);
    expect(said(one, one, two), ['K4', 'K4']);
    expect(said(one, '{"@@locale":"ar"}', one), ['K4']);
  });

  test('K5: colours and text sizes belong to core/ui', () {
    expect(_body('Colors.red'), ['K5']);
    expect(_body('const Color(0xFF0B5C7F)'), ['K5']);
    expect(_body('TextStyle(fontSize: 14)'), ['K5']);
    expect(_body('Color(0xFF0B5C7F)', 'lib/core/ui/colors.dart'), isEmpty);
  });

  test('K10: no server address in the code', () {
    expect(_body("'https://example.test'", 'lib/core/api/a.dart'), ['K10']);
  });

  test('C4: no permission for the position in the background', () {
    const manifest = 'android/app/src/main/AndroidManifest.xml';
    expect(_rules({manifest: 'ACCESS_FINE_LOCATION'}), isEmpty);
    expect(_rules({manifest: 'ACCESS_BACKGROUND_LOCATION'}), ['C4']);
  });

  test('C1: another app may share a sound, nothing else', () {
    const manifest = 'android/app/src/main/AndroidManifest.xml';
    String takes(String type) =>
        '<intent-filter>\n<data android:mimeType="$type"/>\n</intent-filter>';
    expect(_rules({manifest: takes('audio/*')}), isEmpty);
    expect(_rules({manifest: takes('image/*')}), ['C1']);
    expect(_rules({manifest: takes('*/*')}), ['C1']);
    // What the app asks of others is not what it takes from them.
    expect(
      _rules({
        manifest: '<intent><data android:mimeType="text/plain"/></intent>',
      }),
      isEmpty,
    );
  });

  test('C1: the gallery package may leave, not come back', () {
    const with_ = {'pubspec.yaml': 'dependencies:\n  image_picker: ^1.0.0\n'};
    expect(_rules(with_), ['C1']);
    expect(_rules(with_, with_), isEmpty);
  });
}
