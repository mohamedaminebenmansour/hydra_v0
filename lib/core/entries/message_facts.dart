import 'package:flutter/foundation.dart';

import '../api/models/speaker.dart';

/// What only a message has (« Dire », a voice shared, the answer to a question).
@immutable
class MessageFacts {
  const MessageFacts({this.speaker, this.dayFromFile = false, this.repliesTo});

  factory MessageFacts.fromJson(Map<String, dynamic>? json) => MessageFacts(
    speaker: json?['speaker'] == null
        ? null
        : Speaker.fromJson(json!['speaker'] as Map<String, dynamic>),
    dayFromFile: json?['dayFromFile'] as bool? ?? false,
    repliesTo: json?['repliesTo'] as String?,
  );

  final Speaker? speaker;

  /// The day was read in the name of the file, not on this phone.
  final bool dayFromFile;

  /// The message whose question is answered.
  final String? repliesTo;

  MessageFacts by(Speaker? speaker) => MessageFacts(
    speaker: speaker,
    dayFromFile: dayFromFile,
    repliesTo: repliesTo,
  );

  Map<String, dynamic> toJson() => {
    'speaker': speaker?.toJson(),
    'dayFromFile': dayFromFile,
    'repliesTo': repliesTo,
  };
}
