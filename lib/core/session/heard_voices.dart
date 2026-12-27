import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models/places_answer.dart';
import '../db/app_database.dart';
import '../db/providers.dart';
import 'providers.dart';

/// The voices of the map that this person played. Played without internet, it
/// is kept here and said to the server later.
class HeardVoices {
  const HeardVoices(this._db, this._personId);

  final AppDatabase _db;
  final String _personId;

  String get _key => '$_personId/heard';

  Stream<HeardList> watch() => _row.watchSingleOrNull().map(_read);
  Future<HeardList> read() async => _read(await _row.getSingleOrNull());

  Future<void> played(String id) => _change((l) {
    if (l.played.contains(id)) return l;
    return (played: {...l.played, id}, toSay: {...l.toSay, id});
  });

  Future<void> said(String id) =>
      _change((l) => (played: l.played, toSay: {...l.toSay}..remove(id)));

  /// What the server no longer gives is forgotten.
  Future<void> keepOnly(Set<String> ids) =>
      _change((l) => (played: l.played.intersection(ids), toSay: l.toSay));

  SimpleSelectStatement<$KeptRowsTable, KeptRow> get _row =>
      _db.select(_db.keptRows)..where((k) => k.key.equals(_key));

  static HeardList _read(KeptRow? row) {
    if (row == null) return (played: const {}, toSay: const {});
    final json = jsonDecode(row.body) as Map<String, dynamic>;
    return (
      played: {...(json['played'] as List).cast<String>()},
      toSay: {...(json['toSay'] as List).cast<String>()},
    );
  }

  Future<void> _change(HeardList Function(HeardList) edit) =>
      _db.transaction(() async {
        final next = edit(await read());
        await _db
            .into(_db.keptRows)
            .insertOnConflictUpdate(
              KeptRowsCompanion.insert(
                key: _key,
                body: jsonEncode({
                  'played': [...next.played],
                  'toSay': [...next.toSay],
                }),
                at: DateTime.now(),
              ),
            );
      });
}

typedef HeardList = ({Set<String> played, Set<String> toSay});

final heardVoicesProvider = Provider<HeardVoices>(
  (ref) => HeardVoices(
    ref.watch(databaseProvider),
    ref.watch(personIdProvider) ?? '',
  ),
);

final _heardProvider = StreamProvider<HeardList>(
  (ref) => ref.watch(heardVoicesProvider).watch(),
);

/// What was left for this person, the newest first; « heard » as soon as it is
/// played here.
final leftForMeProvider = Provider<List<LeftMessage>>((ref) {
  final all = ref.watch(placesProvider).value?.messages ?? const [];
  return [...all.where((m) => m.forMe)]..sort((a, b) => b.at.compareTo(a.at));
});

/// Voices not played yet.
final unheardProvider = Provider<Set<String>>((ref) {
  final here = ref.watch(_heardProvider).value?.played ?? const {};
  return {
    for (final m in ref.watch(leftForMeProvider))
      if (m.voice && !m.heard && !here.contains(m.id)) m.id,
  };
});
