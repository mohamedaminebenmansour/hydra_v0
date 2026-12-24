import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import 'architecture.dart';
import 'project.dart';

/// Rule K2: small files, small functions. What was too long on the base branch
/// may stay, but not grow.
List<Problem> checkSizes(Project project) => [
  for (final file in project.sources) ...[
    ?_fileProblem(file.key, file.value, project.base[file.key]),
    ..._functionProblems(file.key, file.value, project.base[file.key]),
  ],
];

Problem? _fileProblem(String path, String text, String? before) {
  final lines = lineCount(text);
  final old = before == null ? 0 : lineCount(before);
  if (lines <= maxFileLines || lines <= old) return null;
  return Problem(
    'K2',
    path,
    old > maxFileLines
        ? '$lines lines, $old before: a long file may only shrink'
        : '$lines lines, $maxFileLines at most: split it',
  );
}

Iterable<Problem> _functionProblems(
  String path,
  String text,
  String? before,
) sync* {
  final old = before == null ? const <String, int>{} : functionSizes(before);
  for (final MapEntry(key: name, value: lines) in functionSizes(text).entries) {
    final limit = name.endsWith('.build') ? maxBuildLines : maxFunctionLines;
    if (lines <= limit || lines <= (old[name] ?? 0)) continue;
    yield Problem('K2', path, '$name has $lines lines, $limit at most');
  }
}

/// Lines of each function, by `Class.name`. A name met twice keeps the longest.
Map<String, int> functionSizes(String text) {
  final result = parseString(content: text, throwIfDiagnostics: false);
  final visitor = _FunctionVisitor(text, result.lineInfo);
  result.unit.accept(visitor);
  return visitor.sizes;
}

class _FunctionVisitor extends RecursiveAstVisitor<void> {
  _FunctionVisitor(this._text, this._lines);

  final String _text;
  final LineInfo _lines;
  final sizes = <String, int>{};

  static final _unitName = RegExp(
    r'(?:\w+\s+)*?(?:class|mixin|enum|extension(?: type)?)\s+(\w+)',
  );

  void _add(AstNode node, String name, AstNode body) {
    final first = _lines.getLocation(body.offset).lineNumber;
    final last = _lines.getLocation(body.end).lineNumber;
    final key = '${_owner(node)}$name';
    final size = last - first + 1;
    if (size > (sizes[key] ?? 0)) sizes[key] = size;
  }

  String _owner(AstNode node) {
    for (AstNode? at = node.parent; at != null; at = at.parent) {
      if (at is CompilationUnitMember && at is! FunctionDeclaration) {
        final match = _unitName.matchAsPrefix(
          _text,
          at.firstTokenAfterCommentAndMetadata.offset,
        );
        return '${match?.group(1) ?? ''}.';
      }
    }
    return '';
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    _add(node, node.name.lexeme, node.body);
    super.visitMethodDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    _add(node, node.name.lexeme, node.functionExpression.body);
    super.visitFunctionDeclaration(node);
  }
}
