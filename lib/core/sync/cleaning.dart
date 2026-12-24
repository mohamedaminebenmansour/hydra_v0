import 'package:drift/drift.dart';

import '../capture/ports.dart';
import '../db/app_database.dart';
import '../entries/entry_state.dart';
import '../entries/office_answer.dart';

/// Gives the space back (SYNC.md §8). What is not sent is never deleted.
class Cleaning {
  Cleaning(this._db, this._files, this._now);

  final AppDatabase _db;
  final FileStore _files;
  final DateTime Function() _now;

  static const photoDays = 7;
  static const entryDays = 90;

  Future<void> run() async {
    await _oldPhotos();
    await _oldEntries();
    await _lostFiles();
  }

  Future<void> _oldPhotos() async {
    final limit = _now().subtract(const Duration(days: photoDays));
    final rows =
        await (_db.select(_db.mediaRows)..where(
              (m) =>
                  m.state.equals(MediaState.received.name) &
                  m.path.equals('').not() &
                  m.createdAt.isSmallerThanValue(limit),
            ))
            .get();
    for (final row in rows) {
      await _files.delete(row.path);
      await (_db.update(_db.mediaRows)..where((m) => m.id.equals(row.id)))
          .write(const MediaRowsCompanion(path: Value('')));
    }
  }

  Future<void> _oldEntries() => _db.transaction(() async {
    final limit = _now().subtract(const Duration(days: entryDays));
    final waitingFiles = _db.selectOnly(_db.mediaRows)
      ..addColumns([_db.mediaRows.entryId])
      ..where(
        _db.mediaRows.state.equals(MediaState.received.name).not() |
            _db.mediaRows.path.equals('').not(),
      );
    final old =
        await (_db.select(_db.entryRows)..where(
              (e) =>
                  e.capturedAt.isSmallerThanValue(limit) &
                  e.state.isIn([
                    EntryState.accepted.name,
                    EntryState.refused.name,
                  ]) &
                  e.id.isNotInQuery(waitingFiles),
            ))
            .map((e) => e.id)
            .get();
    await (_db.delete(_db.mediaRows)..where((m) => m.entryId.isIn(old))).go();
    await (_db.delete(_db.entryRows)..where((e) => e.id.isIn(old))).go();
  });

  /// Files of a photo taken again, or of an app closed in the middle. A file
  /// of today may belong to an entry that is being made.
  Future<void> _lostFiles() async {
    final drafts = await _db.select(_db.draftRows).map((d) => d.body).get();
    final used = {...await _db.select(_db.mediaRows).map((m) => m.path).get()};
    final now = _now();
    final yesterday = now.subtract(const Duration(days: 1));
    final oldVoices = {
      ...await _files.olderThan(now.subtract(const Duration(days: photoDays))),
    };
    for (final path in await _files.olderThan(yesterday)) {
      final id = path.split('/').last.split('.').first;
      if (OfficeAnswer.isAnswer(path) && !oldVoices.contains(path)) continue;
      if (used.contains(path) || drafts.any((d) => d.contains(id))) continue;
      await _files.delete(path);
    }
  }
}
