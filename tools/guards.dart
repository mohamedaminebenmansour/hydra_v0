import 'dart:io';

import 'src/content_guard.dart';
import 'src/import_guard.dart';
import 'src/project.dart';
import 'src/size_guard.dart';

/// `dart run tools/guards.dart [base]`: refuses what breaks the rules marked
/// « G » in `docs/RULES.md`. The base is `origin/main` by default.
void main(List<String> arguments) {
  final base = arguments.isEmpty ? 'origin/main' : arguments.first;
  final project = readProject(mergeBase(base));
  final problems = [
    ...checkSizes(project),
    ...checkImports(project),
    ...checkContent(project),
  ];
  problems.forEach(stdout.writeln);
  stdout.writeln('Guards: ${problems.length} problem(s).');
  if (problems.isNotEmpty) exitCode = 1;
}
