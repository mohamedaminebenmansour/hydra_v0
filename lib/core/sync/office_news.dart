import '../api/models/entry_answers.dart';
import '../api/models/start_answer.dart';
import '../entries/entry.dart';
import '../entries/entry_state.dart';
import '../entries/office_answer.dart';

/// What the office did that the person waits for (T184), the most urgent
/// first. The phone says it itself, after a synchronisation.
enum OfficeNews { question, refused, answer }

/// The news of one line of the server. [before] is what this phone knew: null
/// for a line it never had, and then nothing is new (a phone just signed in).
OfficeNews? newsOf(Entry? before, MineItem item) {
  if (before == null) return null;
  final was = before.answer.message;
  final office = OfficeAnswer.fromJson(item.json);
  final now = office.message;
  if (_newer(now?.asked?.at, was?.asked?.at)) return OfficeNews.question;
  if (EntryState.ofServer(item.state) == EntryState.refused &&
      before.state != EntryState.refused) {
    return OfficeNews.refused;
  }
  if (_newer(now?.answer?.at, was?.answer?.at) ||
      _newer(office.delivery?.at, before.answer.delivery?.at)) {
    return OfficeNews.answer;
  }
  return null;
}

bool _newer(DateTime? now, DateTime? was) =>
    now != null && (was == null || now.isAfter(was));

/// When it may be said: now, or the next opening of the company.
DateTime openingAfter(DateTime now, NewsHours hours) {
  final today = now.copyWith(
    hour: 0,
    minute: 0,
    second: 0,
    millisecond: 0,
    microsecond: 0,
  );
  for (var i = 0; ; i++) {
    final day = DateTime(today.year, today.month, today.day + i);
    if (day.weekday == DateTime.sunday && !hours.sunday) continue;
    final from = day.copyWith(hour: hours.from ~/ 60, minute: hours.from % 60);
    final to = day.copyWith(hour: hours.to ~/ 60, minute: hours.to % 60);
    if (now.isBefore(from)) return from;
    if (now.isBefore(to)) return now;
  }
}
