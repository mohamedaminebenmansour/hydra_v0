import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../api/hydra_api.dart';
import '../api/models/money_answer.dart';
import '../api/models/start_answer.dart';
import '../db/app_database.dart';

/// The last answers of the server, kept for the hours without internet.
class KeptAnswers {
  KeptAnswers(this._db, this._now, this.personId);

  final AppDatabase _db;
  final DateTime Function() _now;
  final String personId;

  String _key(HydraPage page) => '$personId/${page.name}';

  Future<String?> etag(HydraPage page) async => (await (_db.select(
    _db.keptRows,
  )..where((k) => k.key.equals(_key(page)))).getSingleOrNull())?.etag;

  Future<void> keep(HydraPage page, Fetched answer) => _db
      .into(_db.keptRows)
      .insertOnConflictUpdate(
        KeptRowsCompanion.insert(
          key: _key(page),
          body: answer.body,
          etag: Value.absentIfNull(answer.etag),
          at: _now(),
        ),
      );

  /// Null before the first contact.
  Stream<StartAnswer?> watchStart() => watch(HydraPage.start).map(
    (kept) => kept == null
        ? null
        : StartAnswer.fromJson(jsonDecode(kept.body) as Map<String, dynamic>),
  );

  Stream<MoneyAnswer?> watchMoney() => watch(HydraPage.money).map(
    (kept) => kept == null
        ? null
        : MoneyAnswer.fromJson(jsonDecode(kept.body) as Map<String, dynamic>),
  );

  /// Asked again and nothing changed: the figures are of now.
  Future<void> seen(HydraPage page) =>
      (_db.update(_db.keptRows)..where((k) => k.key.equals(_key(page)))).write(
        KeptRowsCompanion(at: Value(_now())),
      );

  Stream<KeptRow?> watch(HydraPage page) => (_db.select(
    _db.keptRows,
  )..where((k) => k.key.equals(_key(page)))).watchSingleOrNull();
}
