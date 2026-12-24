import 'package:flutter/foundation.dart';

import '../capture/captured.dart';
import 'entry_draft.dart';
import 'entry_state.dart';
import 'office_answer.dart';

/// An entry as the screens show it.
@immutable
class Entry {
  const Entry({
    required this.draft,
    required this.state,
    required this.media,
    this.articleLabel,
    this.stateLabel,
    this.reason,
    this.result,
    this.decidedBy,
    this.decidedAt,
    this.answer = const OfficeAnswer(),
  });

  /// What was said when it was recorded.
  final EntryDraft draft;
  final EntryState state;
  final List<EntryMedia> media;

  /// Given by the server: the article, or the kind of problem, in words.
  final String? articleLabel;
  final String? stateLabel;
  final String? reason;
  final String? result;
  final String? decidedBy;
  final DateTime? decidedAt;
  final OfficeAnswer answer;

  int get filesWaiting =>
      media.where((m) => m.state == MediaState.waiting).length;
  bool get hasStuckFile => media.any((m) => m.state == MediaState.stuck);
}

@immutable
class EntryMedia {
  const EntryMedia({
    required this.id,
    required this.kind,
    required this.path,
    required this.state,
  });

  final String id;
  final MediaKind kind;

  /// Null when the file has left the phone.
  final String? path;
  final MediaState state;
}

/// What waits on the phone, for the bar of the top.
@immutable
class Waiting {
  const Waiting({this.entries = 0, this.files = 0, this.toReview = 0});

  final int entries;
  final int files;
  final int toReview;

  int get total => entries + files;
}
