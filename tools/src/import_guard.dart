import 'architecture.dart';
import 'project.dart';

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Rules K1, K3 and C1: who may use whom.
List<Problem> checkImports(Project project) => [
  for (final file in project.sources) ...[
    ?_placeProblem(file.key, project),
    if (Project.isNewTree(file.key))
      for (final match in _directive.allMatches(file.value))
        if (_refusal(file.key, match.group(1)!) case final reason?)
          Problem(
            'K1',
            file.key,
            reason,
            lineCount(file.value.substring(0, match.end)),
          ),
  ],
];

/// New code goes into the new folders: the prototype only leaves.
Problem? _placeProblem(String path, Project project) {
  if (path == 'lib/main.dart' || Project.isNewTree(path)) return null;
  if (project.base.containsKey(path)) return null;
  return Problem(
    'K1',
    path,
    'a new file goes into lib/app, lib/core or lib/features',
  );
}

String? _refusal(String path, String uri) {
  final target = _libPath(path, uri);
  if (target == null) return _packageRefusal(path, uri);
  if (path.startsWith('lib/app/')) {
    return Project.isNewTree(target) ? null : 'uses the prototype: $target';
  }
  if (!Project.isNewTree(target)) return 'uses the prototype: $target';

  final from = path.split('/');
  final to = target.split('/');
  if (from[1] == 'features') {
    if (to[1] == 'core') return null;
    if (to[1] == 'features' && to[2] == from[2]) return null;
    return 'a feature uses only core/ and its own folder, not $target';
  }
  if (to[1] != 'core') return 'core/ never uses $target';
  if (to[2] == from[2]) return null;
  final allowed = coreFolders[from[2]]?.folders;
  if (allowed == null) return 'core/${from[2]} is not in ARCHITECTURE.md';
  return allowed.contains(to[2])
      ? null
      : 'core/${from[2]} may not use core/${to[2]}';
}

/// Path of [uri] inside `lib/`, or null when it is another package.
String? _libPath(String from, String uri) {
  const own = 'package:hydra_v0/';
  if (uri.startsWith(own)) return 'lib/${uri.substring(own.length)}';
  if (uri.contains(':')) return null;
  return Uri.parse(from).resolve(uri).path;
}

String? _packageRefusal(String path, String uri) {
  final inFeature = path.startsWith('lib/features/');
  if (uri.startsWith('dart:')) {
    const systems = {'dart:io', 'dart:ffi', 'dart:html', 'dart:js_interop'};
    final closed = inFeature || path.startsWith('lib/core/ui/');
    return closed && systems.contains(uri)
        ? 'uses $uri: go through core/'
        : null;
  }
  final package = uri.substring('package:'.length).split('/').first;
  if (refusedPackages.contains(package)) return '$package is never used (C1)';
  if (path.startsWith('lib/app/') || commonPackages.contains(package)) {
    return null;
  }
  if (inFeature) {
    return featurePackages.contains(package)
        ? null
        : 'a feature does not use $package: write an adapter in core/ (K3)';
  }
  final folder = path.split('/')[2];
  final allowed = coreFolders[folder]?.packages;
  if (allowed == null) return 'core/$folder is not in ARCHITECTURE.md';
  return allowed.contains(package)
      ? null
      : 'core/$folder does not use $package (K3)';
}
