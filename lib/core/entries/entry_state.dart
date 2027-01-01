/// The life of an entry (SYNC.md §2). A draft is not an entry yet: it lives in
/// its own table and becomes [saved].
enum EntryState {
  /// On the phone, waits to be sent.
  saved,

  /// At the office, waits for an answer.
  sent,
  accepted,

  /// With a reason. The correction is a new entry (rule A2).
  refused,

  /// The server cannot take it: the person must look at it.
  stopped;

  static const _allowed = {
    saved: {sent, stopped},
    // An answer can be changed at the office until it is used.
    sent: {accepted, refused},
    accepted: {sent, refused},
    refused: {sent, accepted},
    stopped: <EntryState>{},
  };

  static const noted = 'NOTED';

  bool canBecome(EntryState next) =>
      next == this || _allowed[this]!.contains(next);

  /// The word of the server. A problem follows its ticket, whose states have
  /// their own words: it stays [sent] and shows them.
  ///
  /// [step] `NOTED` (T415): the mark of a rock. Nobody has to answer, so it
  /// does not wait; `OfficeAnswer.step` keeps the word that is shown.
  static EntryState ofServer(String word, [Object? step]) => switch (word) {
    'ACCEPTED' => accepted,
    'PENDING' when step == noted => accepted,
    'REFUSED' => refused,
    _ => sent,
  };
}

/// The sending of one photo or voice.
enum MediaState {
  waiting,

  /// The server confirmed the same SHA-256 (rule A6).
  received,

  /// Refused, or failed five times: « À revoir ». It does not hold the others.
  stuck,
}
