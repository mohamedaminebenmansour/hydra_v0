import 'dart:convert';

import 'package:drift/drift.dart';

import '../api/hydra_api.dart';
import '../capture/ports.dart';
import '../db/app_database.dart';
import 'outbox.dart';

/// The words of the server for a failure. Never the text of an error: it could
/// hold a name or a path.
enum FailureWhat { entry, photo, voice }

enum FailureWhy { network, server, refused, gone }

/// « État du téléphone » (T408, SYNC.md §9): how this phone is. Said by the
/// button of « Moi », and alone when something does not leave. Only numbers,
/// hours, yes or no: never what the person recorded.
class PhoneStateTeller {
  PhoneStateTeller({
    required this.db,
    required this.outbox,
    required this.api,
    required this.facts,
    required this.now,
  });

  final AppDatabase db;
  final Outbox outbox;
  final HydraApi api;
  final FactsPort facts;
  final DateTime Function() now;

  static const mostFailures = 5;

  /// Waiting longer than this is not normal any more: as on the server.
  static const _stuck = Duration(days: 1);
  static const _between = Duration(hours: 12);

  String get _failures => '${outbox.ownerId}/failures';
  String get _told => '${outbox.ownerId}/told';
  String get _facts => '${outbox.ownerId}/facts';

  /// The same failure again only changes its hour: five different ones say
  /// more than five times one.
  Future<void> failed(FailureWhat what, FailureWhy why) async {
    final all = await _readFailures();
    final word = {'what': _word(what), 'why': _word(why)};
    all.removeWhere(
      (f) => f['what'] == word['what'] && f['why'] == word['why'],
    );
    all.insert(0, {...word, 'at': _hour(now())});
    await _keep(_failures, all.take(mostFailures).toList());
  }

  /// The button. Throws when it did not leave.
  Future<void> byPerson(String token) => _tell(token, byPerson: true);

  /// After a sending. Twice a day at most while something does not leave, and
  /// once when all is right again. It never disturbs the sending.
  Future<void> alone(String token) async {
    final waiting = await outbox.stillHere();
    final since = waiting.since;
    final bad =
        waiting.stopped > 0 ||
        since != null && now().difference(since) > _stuck;
    final last = await _read(_told);
    final wasBad = last != null && jsonDecode(last.body) == 'bad';
    if (!bad && !wasBad) return;
    if (bad && wasBad && now().difference(last.at) < _between) return;
    try {
      await _tell(token, byPerson: false);
      await _keep(_told, bad ? 'bad' : 'good');
    } on HydraUnreachable {
      return;
    } on HydraRefusal catch (e) {
      if (e.mustSignIn) rethrow;
      // A server of before does not know this address: asked again later.
      await _keep(_told, bad ? 'bad' : 'good');
    }
  }

  Future<void> _tell(String token, {required bool byPerson}) async {
    final waiting = await outbox.stillHere();
    final phone = await _phoneFacts();
    await api.tellState(token, {
      'sentAt': _hour(now()),
      'byPerson': byPerson,
      ...phone.toJson(),
      'entries': waiting.entries,
      'files': waiting.files,
      'since': waiting.since == null ? null : _hour(waiting.since!),
      'stopped': waiting.stopped,
      'failures': await _readFailures(),
    });
  }

  /// The background job cannot ask Android: what the app read last is said.
  Future<PhoneFacts> _phoneFacts() async {
    final found = await facts.read();
    if (found != null) {
      await _keep(_facts, found.toJson());
      return found;
    }
    final kept = await _read(_facts);
    return PhoneFacts.fromJson(
      kept == null ? const {} : jsonDecode(kept.body) as Map<String, dynamic>,
    );
  }

  Future<List<Map<String, dynamic>>> _readFailures() async {
    final row = await _read(_failures);
    if (row == null) return [];
    return (jsonDecode(row.body) as List).cast<Map<String, dynamic>>().toList();
  }

  Future<KeptRow?> _read(String key) => (db.select(
    db.keptRows,
  )..where((k) => k.key.equals(key))).getSingleOrNull();

  Future<void> _keep(String key, Object value) => db
      .into(db.keptRows)
      .insertOnConflictUpdate(
        KeptRowsCompanion(
          key: Value(key),
          body: Value(jsonEncode(value)),
          at: Value(now()),
        ),
      );

  static String _word(Enum value) => value.name.toUpperCase();
  static String _hour(DateTime at) => at.toUtc().toIso8601String();
}
