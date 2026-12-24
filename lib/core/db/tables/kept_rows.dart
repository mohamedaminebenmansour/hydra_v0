import 'package:drift/drift.dart';

/// The last answer of the server for one address (sites, articles, settings),
/// so that the app works without internet. [etag] asks « has it changed? ».
class KeptRows extends Table {
  TextColumn get key => text()();
  TextColumn get body => text()();
  TextColumn get etag => text().nullable()();
  DateTimeColumn get at => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}
