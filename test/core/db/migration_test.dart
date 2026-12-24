import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/db/app_database.dart';

import 'generated/schema.dart';

/// Rule A7: a phone already has entries that wait. Each version keeps its
/// photograph in `lib/core/db/migrations/`; a new version must open all the
/// ones before and end with the same tables as a new phone.
void main() {
  final verifier = SchemaVerifier(GeneratedHelper());
  const now = 1;

  for (final version in GeneratedHelper.versions) {
    test('a phone of version $version becomes version $now', () async {
      final db = AppDatabase(await verifier.startAt(version));
      await verifier.migrateAndValidate(db, now);
      await db.close();
    });
  }

  test('the last photograph is the one of the code', () async {
    final db = AppDatabase(await verifier.startAt(now));
    expect(db.schemaVersion, GeneratedHelper.versions.last);
    await db.close();
  });
}
