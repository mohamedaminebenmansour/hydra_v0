import 'dart:io';

import 'src/links.dart';
import 'src/project.dart';

/// `dart run tools/also.dart [files]`: what else to look at. Without files, it
/// takes what this branch changed.
/// `dart run tools/also.dart --check [base]`: what GitHub runs. Refuses a
/// forgotten MUST.
void main(List<String> arguments) {
  final links = readLinks(
    File.fromUri(Platform.script.resolve('links.json')).readAsStringSync(),
  );
  if (arguments.firstOrNull == '--check') {
    _check(links, arguments.length > 1 ? arguments[1] : 'origin/main');
    return;
  }
  final files = arguments.isEmpty ? _changed('origin/main') : arguments;
  for (final link in links.where((link) => link.concerns(files))) {
    stdout.writeln('${link.isMust ? 'MUST' : 'LOOK'}  ${link.id}: ${link.why}');
    for (final pattern in link.missing(files)) {
      stdout.writeln('      $pattern');
    }
  }
  stdout.writeln('Links that no path can show: docs/LINKS.md');
}

void _check(List<Link> links, String base) {
  final start = mergeBase(base);
  final messages = gitText(['log', '--format=%B', '$start..HEAD']);
  final problems = forgotten(links, _changed(base), excuses: excused(messages));
  for (final link in problems) {
    stdout.writeln('${link.id}: ${link.why}');
    link.missing(_changed(base)).forEach((path) => stdout.writeln('   $path'));
    stdout.writeln(
      '   If it is not concerned, write in the commit message: '
      '« Not concerned (${link.id}): reason ».',
    );
  }
  stdout.writeln('Links: ${problems.length} problem(s).');
  if (problems.isNotEmpty) exitCode = 1;
}

Set<String> _changed(String base) => {
  ...git(['diff', '--name-only', mergeBase(base)]),
  ...git(['ls-files', '--others', '--exclude-standard']),
};
