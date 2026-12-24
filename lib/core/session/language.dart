import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../db/providers.dart';

const languages = {'fr': 'Français', 'ar': 'العربية'};

/// The language chosen on this phone. Null: the one of the phone.
final languageProvider = StreamProvider<String?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.keptRows)..where((k) => k.key.equals('language')))
      .watchSingleOrNull()
      .map((row) => row?.body);
});

Future<void> chooseLanguage(AppDatabase db, String code) => db
    .into(db.keptRows)
    .insertOnConflictUpdate(
      KeptRowsCompanion.insert(key: 'language', body: code, at: DateTime.now()),
    );

final chooseLanguageProvider = Provider<Future<void> Function(String)>(
  (ref) =>
      (code) => chooseLanguage(ref.read(databaseProvider), code),
);
