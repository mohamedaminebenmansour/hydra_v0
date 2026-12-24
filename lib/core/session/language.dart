import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../db/providers.dart';

/// The language chosen on this phone. Null: the one of the phone.
final languageProvider = StreamProvider<String?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.keptRows)..where((k) => k.key.equals('language')))
      .watchSingleOrNull()
      .map((row) => row?.body);
});

/// The same, read once: the background job has no screen that watches it.
Future<String?> chosenLanguage(AppDatabase db) async => (await (db.select(
  db.keptRows,
)..where((k) => k.key.equals('language'))).getSingleOrNull())?.body;

Future<void> chooseLanguage(AppDatabase db, String code) => db
    .into(db.keptRows)
    .insertOnConflictUpdate(
      KeptRowsCompanion.insert(key: 'language', body: code, at: DateTime.now()),
    );

final chooseLanguageProvider = Provider<Future<void> Function(String)>(
  (ref) =>
      (code) => chooseLanguage(ref.read(databaseProvider), code),
);
