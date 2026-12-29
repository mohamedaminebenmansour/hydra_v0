import '../../core/api/models/evening_answer.dart';
import '../../core/entries/entry.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/team_line.dart';
import '../../core/sync/evening.dart';

/// What this phone recorded today on this site, when the server does not
/// answer. Counted, never measured: the metres are those of the server.
Evening saidHere(List<Entry> mine, String siteId, String day) {
  final today = [
    for (final e in mine)
      if (e.draft.siteId == siteId && dayOf(e.draft.capturedAt) == day) e,
  ];
  int count(bool Function(EntryKind kind) wanted) =>
      today.where((e) => wanted(e.draft.kind)).length;
  // Said again, the team replaces the one before: the newest is first.
  final team = today
      .where((e) => e.draft.kind == EntryKind.team && e.draft.team.isNotEmpty)
      .firstOrNull;
  final works = count((k) => k == EntryKind.work);
  return Evening(
    people: team?.draft.team.people,
    works: works == 0 ? const [] : [EveningWork(what: '', quantity: works)],
    photos: [
      for (final e in today)
        if (e.draft.kind == EntryKind.work) ...e.draft.photos,
    ].length,
    deliveries: count((k) => k == EntryKind.delivery),
    problems: count((k) => k == EntryKind.problem),
    needs: count((k) => k.isNeed),
    missing: [
      if (team == null) EveningGap.people,
      if (works == 0) EveningGap.work,
    ],
  );
}
