import 'dart:io';

import 'package:test/test.dart';

import '../src/links.dart';

void main() {
  final links = readLinks(File('links.json').readAsStringSync());

  test('each link has its own name and a reason', () {
    expect(links.map((link) => link.id).toSet(), hasLength(links.length));
    expect(links.every((link) => link.why.length > 20), isTrue);
  });

  test('* stays in a folder, ** crosses folders', () {
    expect(fits('lib/*/a.dart', 'lib/x/a.dart'), isTrue);
    expect(fits('lib/*/a.dart', 'lib/x/y/a.dart'), isFalse);
    expect(fits('lib/**', 'lib/x/y/a.dart'), isTrue);
    expect(fits('a.dart', 'aXdart'), isFalse);
  });

  test('a table changed without its migration is refused', () {
    const table = 'lib/core/db/tables/entries.dart';
    const migration = 'lib/core/db/migrations/v2.dart';
    const proof = 'test/core/db/migration_test.dart';
    expect(forgotten(links, [table]).single.id, 'table');
    expect(forgotten(links, [table, migration]).single.id, 'table');
    expect(forgotten(links, [table, migration, proof]), isEmpty);
  });

  test('a reason in the commit message is accepted, an empty one is not', () {
    expect(excused('Text\n\nNot concerned (table): a comment\n'), {'table'});
    expect(excused('Not concerned (table): \n'), isEmpty);
  });
}
