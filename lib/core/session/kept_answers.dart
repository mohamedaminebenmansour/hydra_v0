import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../api/hydra_api.dart';
import '../api/models/his_answer.dart';
import '../api/models/his_work.dart';
import '../api/models/manage_answer.dart';
import '../api/models/money_answer.dart';
import '../api/models/places_answer.dart';
import '../api/models/start_answer.dart';
import '../db/app_database.dart';

/// The last answers of the server, kept for the hours without internet.
class KeptAnswers {
  KeptAnswers(this._db, this._now, this.personId);

  final AppDatabase _db;
  final DateTime Function() _now;
  final String personId;

  String _key(HydraPage page) => '$personId/${page.name}';

  Future<KeptRow?> _row(HydraPage page) => (_db.select(
    _db.keptRows,
  )..where((k) => k.key.equals(_key(page)))).getSingleOrNull();

  Future<String?> etag(HydraPage page) async => (await _row(page))?.etag;

  Future<PlacesAnswer?> places() async => _places(await _row(HydraPage.places));

  Future<void> keep(HydraPage page, Fetched answer) => _db
      .into(_db.keptRows)
      .insertOnConflictUpdate(
        KeptRowsCompanion.insert(
          key: _key(page),
          body: answer.body,
          etag: Value(answer.etag),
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

  Stream<ManageAnswer?> watchManage() => watch(HydraPage.manage).map(
    (kept) => kept == null
        ? null
        : ManageAnswer.fromJson(jsonDecode(kept.body) as Map<String, dynamic>),
  );

  Stream<HisAnswer?> watchHis() => watch(HydraPage.his).map(
    (kept) => kept == null
        ? null
        : HisAnswer.fromJson(jsonDecode(kept.body) as Map<String, dynamic>),
  );

  Stream<List<HisWork>?> watchHisWork() => watch(HydraPage.hisWork).map(
    (kept) => kept == null
        ? null
        : HisWork.all(jsonDecode(kept.body) as Map<String, dynamic>),
  );

  Stream<PlacesAnswer?> watchPlaces() => watch(HydraPage.places).map(_places);

  static PlacesAnswer? _places(KeptRow? kept) => kept == null
      ? null
      : PlacesAnswer.fromJson(jsonDecode(kept.body) as Map<String, dynamic>);

  /// Asked again and nothing changed: the figures are of now.
  Future<void> seen(HydraPage page) =>
      (_db.update(_db.keptRows)..where((k) => k.key.equals(_key(page)))).write(
        KeptRowsCompanion(at: Value(_now())),
      );

  Stream<KeptRow?> watch(HydraPage page) => (_db.select(
    _db.keptRows,
  )..where((k) => k.key.equals(_key(page)))).watchSingleOrNull();
}
