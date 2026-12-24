import 'package:test/test.dart';

import '../src/project.dart';
import '../src/size_guard.dart';

const _path = 'lib/features/work/work_view_model.dart';

String _lines(int count) => List.filled(count, '// line').join('\n');

String _function(String name, int lines) =>
    'class Work {\n  void $name() {\n${'    call();\n' * (lines - 2)}  }\n}\n';

void main() {
  test('a file of 400 lines passes, 401 is refused', () {
    expect(checkSizes(Project(files: {_path: _lines(400)})), isEmpty);
    expect(checkSizes(Project(files: {_path: _lines(401)})), hasLength(1));
  });

  test('a file that was too long may stay or shrink, not grow', () {
    List<Problem> change(int now) => checkSizes(
      Project(files: {_path: _lines(now)}, base: {_path: _lines(800)}),
    );
    expect(change(800), isEmpty);
    expect(change(700), isEmpty);
    expect(change(801), hasLength(1));
  });

  test('generated code does not count', () {
    final files = {'lib/core/db/app_database.g.dart': _lines(5000)};
    expect(checkSizes(Project(files: files)), isEmpty);
  });

  test('a function holds 60 lines, build holds 80', () {
    List<Problem> of(String name, int lines) =>
        checkSizes(Project(files: {_path: _function(name, lines)}));
    expect(of('send', 60), isEmpty);
    expect(of('send', 61).single.message, contains('Work.send'));
    expect(of('build', 80), isEmpty);
    expect(of('build', 81), hasLength(1));
  });
}
