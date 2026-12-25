import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../db/providers.dart';
import 'providers.dart';

String _key(String person) => '$person/news';

/// « Être prévenu quand le bureau répond ? » for this person on this phone.
/// Null: not asked yet. Nobody else decides it (T184, PT1).
final newsChoiceProvider = StreamProvider<bool?>((ref) {
  final person = ref.watch(personIdProvider);
  if (person == null) return Stream.value(null);
  final db = ref.watch(databaseProvider);
  return (db.select(db.keptRows)..where((k) => k.key.equals(_key(person))))
      .watchSingleOrNull()
      .map((row) => row == null ? null : row.body == 'yes');
});

/// The same, read once: the background job has no screen that watches it.
Future<bool> wantsNews(AppDatabase db, String person) async =>
    (await (db.select(
      db.keptRows,
    )..where((k) => k.key.equals(_key(person)))).getSingleOrNull())?.body ==
    'yes';

Future<void> keepNewsChoice(
  AppDatabase db,
  String person, {
  required bool yes,
}) => db
    .into(db.keptRows)
    .insertOnConflictUpdate(
      KeptRowsCompanion(
        key: Value(_key(person)),
        body: Value(yes ? 'yes' : 'no'),
        at: Value(DateTime.now()),
      ),
    );
