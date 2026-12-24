import 'package:drift/drift.dart';

/// A fact recorded on this phone, or read back from the server. Its [state]
/// is also its place in the queue: SAVED waits to be sent.
@TableIndex(name: 'ix_entry_queue', columns: {#ownerId, #state, #nextTryAt})
class EntryRows extends Table {
  TextColumn get id => text()();

  /// The person who recorded it: never sent by somebody else (SYNC.md §7).
  TextColumn get ownerId => text()();
  TextColumn get kind => text()();
  TextColumn get siteId => text()();
  DateTimeColumn get capturedAt => dateTime()();
  TextColumn get state => text()();

  /// The draft as JSON: what is sent, and what « Corriger » gives back.
  TextColumn get body => text()();

  /// What the server says of it.
  TextColumn get stateLabel => text().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get result => text().nullable()();
  TextColumn get decidedBy => text().nullable()();
  DateTimeColumn get decidedAt => dateTime().nullable()();

  IntColumn get tries => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextTryAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
