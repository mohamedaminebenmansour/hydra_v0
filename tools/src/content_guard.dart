import 'dart:convert';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture.dart';
import 'project.dart';

/// Rules C1, C4, K4, K5 and K10: what may not be written in a file.
List<Problem> checkContent(Project project) => [
  for (final file in project.sources)
    if (Project.isNewTree(file.key)) ..._sourceProblems(file.key, file.value),
  ..._permissionProblems(project),
  ..._sharingProblems(project),
  ..._packageProblems(project),
  ..._languageProblems(project),
];

Iterable<Problem> _sourceProblems(String path, String text) sync* {
  final parsed = parseString(content: text, throwIfDiagnostics: false);
  final visitor = _ContentVisitor(
    isScreen: path.startsWith('lib/features/'),
    isShown:
        path.startsWith('lib/features/') || path.startsWith('lib/core/ui/'),
  );
  parsed.unit.accept(visitor);
  for (final (rule, message, offset) in visitor.found) {
    final line = parsed.lineInfo.getLocation(offset).lineNumber;
    yield Problem(rule, path, message, line);
  }
}

class _ContentVisitor extends RecursiveAstVisitor<void> {
  _ContentVisitor({required this.isScreen, required this.isShown});

  final bool isScreen;
  final bool isShown;
  final found = <(String, String, int)>[];

  static final _letters = RegExp(r'[A-Za-zÀ-ÿ\u0600-\u06FF]{2,}');
  static const _shownNames = {
    'label',
    'labelText',
    'hintText',
    'helperText',
    'title',
    'tooltip',
    'semanticLabel',
  };

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    final value = node.value;
    if (RegExp('^https?://').hasMatch(value) || value.startsWith('eyJ')) {
      found.add(('K10', 'address or key in the code', node.offset));
    }
    if (isShown && _letters.hasMatch(value) && _isShownText(node)) {
      found.add(('K4', 'text in the code: put it in core/l10n', node.offset));
    }
    super.visitSimpleStringLiteral(node);
  }

  bool _isShownText(SimpleStringLiteral node) {
    final parent = node.parent;
    if (parent is NamedArgument) {
      return _shownNames.contains(parent.name.lexeme);
    }
    final call = parent?.parent;
    return parent is ArgumentList &&
        parent.arguments.first == node &&
        (call?.toSource().contains(RegExp(r'^(const )?Text\(')) ?? false);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (isScreen && node.prefix.name == 'Colors') {
      found.add(('K5', 'colour in a feature: use core/ui', node.offset));
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitArgumentList(ArgumentList node) {
    final call = node.parent?.toSource() ?? '';
    if (isScreen && call.contains(RegExp(r'^(const )?Color(\.\w+)?\('))) {
      found.add(('K5', 'colour in a feature: use core/ui', node.offset));
    }
    super.visitArgumentList(node);
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    final value = node.argumentExpression;
    final isNumber = value is IntegerLiteral || value is DoubleLiteral;
    if (isScreen && node.name.lexeme == 'fontSize' && isNumber) {
      found.add(('K5', 'size of text in a feature: use core/ui', node.offset));
    }
    super.visitNamedArgument(node);
  }
}

Iterable<Problem> _permissionProblems(Project project) sync* {
  for (final MapEntry(key: path, value: text) in project.files.entries) {
    if (!path.endsWith('.xml') && !path.endsWith('.plist')) continue;
    for (final name in refusedPermissions.where(text.contains)) {
      yield Problem('C4', path, '$name: no position in the background');
    }
  }
}

/// « Partager » gives sounds only: a shared photo would be the gallery.
Iterable<Problem> _sharingProblems(Project project) sync* {
  final receives = RegExp('<intent-filter.*?</intent-filter>', dotAll: true);
  final type = RegExp('mimeType="([^"]*)"');
  for (final MapEntry(key: path, value: text) in project.files.entries) {
    if (!path.endsWith('AndroidManifest.xml')) continue;
    final filters = receives.allMatches(text).map((m) => m[0]).join();
    for (final found in type.allMatches(filters)) {
      if (found[1]!.startsWith('audio/')) continue;
      yield Problem('C1', path, '${found[1]}: only a sound may be shared');
    }
  }
}

/// A refused package still used by the prototype may stay until it leaves.
Iterable<Problem> _packageProblems(Project project) sync* {
  const path = 'pubspec.yaml';
  bool has(String? text, String name) =>
      text?.contains(RegExp('^  $name:', multiLine: true)) ?? false;
  for (final name in refusedPackages) {
    if (has(project.files[path], name) && !has(project.base[path], name)) {
      yield Problem('C1', path, '$name: photos come from our camera only');
    }
  }
}

/// Every language says everything: a forgotten text would appear in French.
Iterable<Problem> _languageProblems(Project project) sync* {
  final texts = {
    for (final code in appLanguages) code: 'lib/core/l10n/app_$code.arb',
  };
  final keys = {
    for (final MapEntry(key: code, value: path) in texts.entries)
      code: _keys(project.files[path]),
  };
  final all = keys.values.expand((k) => k).toSet();
  for (final MapEntry(key: code, value: path) in texts.entries) {
    for (final key in all.difference(keys[code]!)) {
      yield Problem('K4', path, '« $key » is not said in « $code »');
    }
  }
}

Set<String> _keys(String? arb) => arb == null
    ? const {}
    : (jsonDecode(arb) as Map<String, dynamic>).keys
          .where((key) => !key.startsWith('@'))
          .toSet();
