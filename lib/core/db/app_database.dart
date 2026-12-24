import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/draft_rows.dart';
import 'tables/entry_rows.dart';
import 'tables/kept_rows.dart';
import 'tables/media_rows.dart';

part 'app_database.g.dart';

/// The database of the phone. A change of table raises [schemaVersion], adds a
/// step in `migrations/` and a test that opens the version before (rule A7).
@DriftDatabase(tables: [EntryRows, MediaRows, DraftRows, KeptRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'hydra_terrain',
              // The background job opens the same file beside the app.
              native: const DriftNativeOptions(shareAcrossIsolates: true),
            ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
