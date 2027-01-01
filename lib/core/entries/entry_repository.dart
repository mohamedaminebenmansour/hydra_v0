import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../capture/captured.dart';
import '../capture/ports.dart';
import '../db/app_database.dart';
import 'entry.dart';
import 'entry_draft.dart';
import 'entry_state.dart';
import 'message_facts.dart';
import 'office_answer.dart';

/// The one way to save a fact. Reads and writes this phone only.
class EntryRepository {
  EntryRepository(this._db, this._files, this._now, this.ownerId);

  final AppDatabase _db;
  final FileStore _files;
  final DateTime Function() _now;

  /// The person signed in. Nobody sees or sends the entries of another.
  final String ownerId;

  /// « Annuler » stays this long: the sending waits for it.
  static const undoTime = Duration(seconds: 5);

  static String newId() => const Uuid().v4();

  /// The entry, its files and « to be sent » in one transaction (rule A4).
  Future<void> save(EntryDraft draft) => _db.transaction(() async {
    final now = _now();
    final leavesAt = now.add(undoTime);
    await _db
        .into(_db.entryRows)
        .insert(
          EntryRowsCompanion.insert(
            id: draft.id,
            ownerId: ownerId,
            kind: draft.kind.word,
            siteId: draft.siteId,
            capturedAt: draft.capturedAt,
            state: EntryState.saved.name,
            body: jsonEncode(_withoutOldPlace(draft).toJson()),
            nextTryAt: leavesAt,
          ),
        );
    for (final file in draft.files) {
      await _db
          .into(_db.mediaRows)
          .insert(
            MediaRowsCompanion.insert(
              id: file.id,
              entryId: draft.id,
              kind: file.kind.name,
              path: file.path,
              sha256: file.sha256,
              state: MediaState.waiting.name,
              nextTryAt: leavesAt,
              createdAt: now,
            ),
          );
    }
    await _deleteDraft(draft.kind);
  });

  /// « Annuler »: the entry becomes a draft again. False when it has left.
  Future<bool> undo(String entryId) => _db.transaction(() async {
    final row =
        await (_db.select(_db.entryRows)..where(
              (e) =>
                  e.id.equals(entryId) &
                  e.ownerId.equals(ownerId) &
                  e.state.equals(EntryState.saved.name) &
                  e.tries.equals(0),
            ))
            .getSingleOrNull();
    if (row == null || !row.nextTryAt.isAfter(_now())) return false;
    await (_db.delete(
      _db.mediaRows,
    )..where((m) => m.entryId.equals(entryId))).go();
    await (_db.delete(_db.entryRows)..where((e) => e.id.equals(entryId))).go();
    await saveDraft(_draftOf(row));
    return true;
  });

  /// The GPS answered just after « Envoyer »: joins the entry if it is still
  /// here. Never changes an entry that was tried (rule A2).
  Future<void> addPosition(String entryId, PhonePosition position) =>
      _db.transaction(() async {
        final row =
            await (_db.select(_db.entryRows)..where(
                  (e) =>
                      e.id.equals(entryId) &
                      e.state.equals(EntryState.saved.name) &
                      e.tries.equals(0),
                ))
                .getSingleOrNull();
        if (row == null || !row.nextTryAt.isAfter(_now())) return;
        await (_db.update(
          _db.entryRows,
        )..where((e) => e.id.equals(entryId))).write(
          EntryRowsCompanion(
            body: Value(
              jsonEncode(_draftOf(row).copyWith(position: position).toJson()),
            ),
          ),
        );
      });

  /// « Corriger »: a new entry that names the refused one and keeps everything
  /// already entered (rules A2, U3). Photos already gone from the phone are
  /// taken again.
  Future<void> beginCorrection(Entry refused) async {
    final files = <CapturedFile>[];
    for (final file in refused.media) {
      final path = file.path;
      if (path == null) continue;
      final copy = await _files.copy(newId(), file.kind, path);
      if (copy != null) files.add(copy);
    }
    await saveDraft(
      refused.draft.copyWith(
        id: newId(),
        files: files,
        correctsId: () => refused.draft.id,
      ),
    );
  }

  /// What came back from the server carries its place as the first line of the
  /// note (« Conduite 1 — Pose de P2 à P3 »). Corrected with another place, that
  /// line is the one that was wrong (T420).
  static EntryDraft _withoutOldPlace(EntryDraft draft) {
    final note = draft.note;
    if (draft.correctsId == null || draft.place == null || note == null) {
      return draft;
    }
    final [first, ...own] = note.split('\n');
    if (!first.contains(' — ')) return draft;
    final said = own.join('\n').trim();
    return draft.copyWith(note: () => said.isEmpty ? null : said);
  }

  // ---- Drafts ---------------------------------------------------------------

  /// One draft per kind. A ticket and an invoice share the button « Papier ».
  Future<void> saveDraft(EntryDraft draft) => _db
      .into(_db.draftRows)
      .insertOnConflictUpdate(
        DraftRowsCompanion.insert(
          id: _draftId(draft.kind),
          ownerId: ownerId,
          kind: draft.kind.word,
          body: jsonEncode(draft.toJson()),
          updatedAt: _now(),
        ),
      );

  /// Sounds shared by another app. They join those shared before and not sent:
  /// nothing is lost, and who spoke is asked again.
  Future<void> addShared(
    List<CapturedFile> sounds, {
    required String siteId,
    required DateTime? saidAt,
  }) async {
    final draft =
        await readDraft(EntryKind.shared) ??
        EntryDraft(
          id: newId(),
          kind: EntryKind.shared,
          siteId: siteId,
          capturedAt: saidAt ?? _now(),
          said: MessageFacts(dayFromFile: saidAt != null),
        );
    await saveDraft(
      draft.copyWith(
        files: [...draft.files, ...sounds],
        said: draft.said.by(null),
      ),
    );
  }

  Future<EntryDraft?> readDraft(EntryKind kind) async {
    final row = await (_db.select(
      _db.draftRows,
    )..where((d) => d.id.equals(_draftId(kind)))).getSingleOrNull();
    if (row == null) return null;
    return EntryDraft.fromJson(jsonDecode(row.body) as Map<String, dynamic>);
  }

  Stream<bool> watchHasDraft(EntryKind kind) =>
      (_db.select(_db.draftRows)..where((d) => d.id.equals(_draftId(kind))))
          .watch()
          .map((r) => r.isNotEmpty);

  /// The person starts again: the files of the draft go too.
  Future<void> dropDraft(EntryKind kind) async {
    final draft = await readDraft(kind);
    await _deleteDraft(kind);
    for (final file in draft?.files ?? const <CapturedFile>[]) {
      if (!await _isUsed(file.id)) await _files.delete(file.path);
    }
  }

  Future<void> _deleteDraft(EntryKind kind) => (_db.delete(
    _db.draftRows,
  )..where((d) => d.id.equals(_draftId(kind)))).go();

  Future<bool> _isUsed(String mediaId) async =>
      await (_db.select(
        _db.mediaRows,
      )..where((m) => m.id.equals(mediaId))).getSingleOrNull() !=
      null;

  String _draftId(EntryKind kind) =>
      '$ownerId/${(kind == EntryKind.cash ? EntryKind.paper : kind).word}';

  // ---- Reading --------------------------------------------------------------

  /// The last article, unit and supplier: HYDRA proposes, the person corrects.
  Future<EntryDraft?> last(EntryKind kind, String siteId) async {
    final row =
        await (_db.select(_db.entryRows)
              ..where(
                (e) =>
                    e.ownerId.equals(ownerId) &
                    e.kind.equals(kind.word) &
                    e.siteId.equals(siteId),
              )
              ..orderBy([(e) => OrderingTerm.desc(e.capturedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _draftOf(row);
  }

  Stream<List<Entry>> watchMine() {
    final query =
        _db.select(_db.entryRows).join([
            leftOuterJoin(
              _db.mediaRows,
              _db.mediaRows.entryId.equalsExp(_db.entryRows.id),
            ),
          ])
          ..where(_db.entryRows.ownerId.equals(ownerId))
          ..orderBy([
            OrderingTerm.desc(_db.entryRows.capturedAt),
            OrderingTerm.asc(_db.mediaRows.createdAt),
          ]);
    return query.watch().map(_group);
  }

  Stream<Waiting> watchWaiting() => watchMine().map(
    (entries) => Waiting(
      entries: entries.where((e) => e.state == EntryState.saved).length,
      files: entries.fold(0, (sum, e) => sum + e.filesWaiting),
      toReview: entries
          .where((e) => e.state == EntryState.stopped || e.hasStuckFile)
          .length,
    ),
  );

  List<Entry> _group(List<TypedResult> rows) {
    final entries = <String, EntryRow>{};
    final media = <String, List<EntryMedia>>{};
    for (final row in rows) {
      final entry = row.readTable(_db.entryRows);
      entries[entry.id] = entry;
      final file = row.readTableOrNull(_db.mediaRows);
      if (file == null) continue;
      (media[entry.id] ??= []).add(
        EntryMedia(
          id: file.id,
          kind: MediaKind.values.byName(file.kind),
          path: file.path.isEmpty ? null : file.path,
          state: MediaState.values.byName(file.state),
        ),
      );
    }
    return [
      for (final e in entries.values) toEntry(e, media[e.id] ?? const []),
    ];
  }

  static EntryDraft _draftOf(EntryRow row) =>
      EntryDraft.fromJson(jsonDecode(row.body) as Map<String, dynamic>);

  static Entry toEntry(EntryRow row, List<EntryMedia> media) {
    final body = jsonDecode(row.body) as Map<String, dynamic>;
    return Entry(
      draft: EntryDraft.fromJson(body),
      state: EntryState.values.byName(row.state),
      media: media,
      articleLabel: body['article'] as String?,
      stateLabel: row.stateLabel,
      reason: row.reason,
      result: row.result,
      decidedBy: row.decidedBy,
      decidedAt: row.decidedAt,
      answer: OfficeAnswer.fromJson(body['answer'] as Map<String, dynamic>?),
    );
  }
}
