import 'package:test/test.dart';

import '../src/architecture.dart';
import '../src/import_guard.dart';
import '../src/project.dart';

List<Problem> _import(String path, String uri) =>
    checkImports(Project(files: {path: "import '$uri';\n"}));

void main() {
  const feature = 'lib/features/work/work_view_model.dart';

  test('a feature uses its folder, core and the common packages', () {
    for (final uri in [
      'work_action.dart',
      '../../core/entries/entry.dart',
      'package:hydra_v0/core/ui/big_tile.dart',
      'package:flutter_riverpod/flutter_riverpod.dart',
      'package:go_router/go_router.dart',
      'dart:async',
    ]) {
      expect(_import(feature, uri), isEmpty, reason: uri);
    }
  });

  test('a feature is refused another feature, app, plugins and the disk', () {
    for (final uri in [
      '../delivery/delivery_action.dart',
      'package:hydra_v0/features/money/money_view_model.dart',
      'package:hydra_v0/app/router.dart',
      'package:hydra_v0/services/sync_service.dart',
      'package:camera/camera.dart',
      'package:drift/drift.dart',
      'package:image_picker/image_picker.dart',
      'dart:io',
    ]) {
      expect(_import(feature, uri), hasLength(1), reason: uri);
    }
  });

  test('core never uses a feature, and only the folders below it', () {
    const sync = 'lib/core/sync/sender.dart';
    expect(_import(sync, '../db/app_database.dart'), isEmpty);
    expect(_import(sync, '../ui/big_tile.dart'), hasLength(1));
    expect(_import(sync, '../../features/work/work_action.dart'), hasLength(1));
    expect(_import('lib/core/db/a.dart', '../sync/sender.dart'), hasLength(1));
    expect(
      _import('lib/core/ui/a.dart', 'package:camera/c.dart'),
      hasLength(1),
    );
    expect(
      _import('lib/core/capture/a.dart', 'package:camera/c.dart'),
      isEmpty,
    );
    expect(_import('lib/core/misc/a.dart', '../db/a.dart'), hasLength(1));
  });

  test('two folders of core never use each other', () {
    bool reaches(String from, String to, Set<String> seen) =>
        coreFolders[from]!.folders.any(
          (next) => next == to || (seen.add(next) && reaches(next, to, seen)),
        );
    for (final folder in coreFolders.keys) {
      expect(reaches(folder, folder, {}), isFalse, reason: folder);
    }
  });

  test('new code outside the new folders is refused, old code may stay', () {
    const old = 'lib/services/sync_service.dart';
    expect(checkImports(const Project(files: {old: ''})), hasLength(1));
    expect(
      checkImports(const Project(files: {old: ''}, base: {old: ''})),
      isEmpty,
    );
  });
}
