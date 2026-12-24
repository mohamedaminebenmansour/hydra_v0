import 'dart:io';

/// One thing a guard refuses.
class Problem {
  const Problem(this.rule, this.path, this.message, [this.line]);

  final String rule;
  final String path;
  final String message;
  final int? line;

  @override
  String toString() => '$rule  $path${line == null ? '' : ':$line'}  $message';
}

/// The files as they are, and as they were on the base branch. The guards read
/// only this, so a test needs no disk and no git.
class Project {
  const Project({required this.files, this.base = const {}});

  final Map<String, String> files;
  final Map<String, String> base;

  /// Dart files a person writes: generated code does not count.
  Iterable<MapEntry<String, String>> get sources => files.entries.where(
    (f) =>
        f.key.startsWith('lib/') &&
        f.key.endsWith('.dart') &&
        !isGenerated(f.key),
  );

  static bool isGenerated(String path) =>
      path.endsWith('.g.dart') ||
      path.contains(RegExp(r'l10n/app_localizations.*\.dart$'));

  /// The folders of the new architecture. The rest of `lib/` is the prototype,
  /// which leaves piece by piece.
  static bool isNewTree(String path) =>
      path.startsWith('lib/app/') ||
      path.startsWith('lib/core/') ||
      path.startsWith('lib/features/');
}

int lineCount(String text) => text.isEmpty
    ? 0
    : '\n'.allMatches(text).length + (text.endsWith('\n') ? 0 : 1);

/// Reads the working folder, and [baseRef] through git.
Project readProject(String baseRef) {
  bool wanted(String path) =>
      (path.startsWith('lib/') &&
          (path.endsWith('.dart') || path.endsWith('.arb'))) ||
      path.endsWith('AndroidManifest.xml') ||
      path.endsWith('Info.plist') ||
      path == 'pubspec.yaml';

  final now = git(['ls-files', '--cached', '--others', '--exclude-standard']);
  final before = git(['ls-tree', '-r', '--name-only', baseRef]);
  return Project(
    files: {
      for (final path in now.where(wanted))
        if (File(path).existsSync()) path: File(path).readAsStringSync(),
    },
    base: {
      for (final path in before.where(wanted))
        path: gitText(['show', '$baseRef:$path']),
    },
  );
}

/// The commit where this branch left [baseRef].
String mergeBase(String baseRef) => git(['merge-base', baseRef, 'HEAD']).single;

String gitText(List<String> arguments) {
  final result = Process.runSync('git', arguments);
  if (result.exitCode != 0) {
    throw StateError('git ${arguments.join(' ')}: ${result.stderr}');
  }
  return result.stdout as String;
}

List<String> git(List<String> arguments) =>
    gitText(arguments).split('\n').where((line) => line.isNotEmpty).toList();
