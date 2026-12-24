import 'package:drift/drift.dart';

import 'entry_rows.dart';

/// One photo or voice of an entry, with its own sending.
@TableIndex(name: 'ix_media_entry', columns: {#entryId})
class MediaRows extends Table {
  TextColumn get id => text()();
  TextColumn get entryId => text().references(EntryRows, #id)();
  TextColumn get kind => text()();
  TextColumn get path => text()();
  TextColumn get sha256 => text()();
  TextColumn get state => text()();
  IntColumn get tries => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextTryAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
