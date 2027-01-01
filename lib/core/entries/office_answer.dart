import 'package:flutter/foundation.dart';

import 'delivery_answer.dart';
import 'office_message.dart';

/// What the office said, in codes: the phone says it in the language of the
/// person (SV13). Empty with a server of before.
@immutable
class OfficeAnswer {
  const OfficeAnswer({
    this.step,
    this.reasonCode,
    this.reasonNote,
    this.hasVoice = false,
    this.voiceErased = false,
    this.message,
    this.delivery,
  });

  factory OfficeAnswer.fromJson(Map<String, dynamic>? json) => OfficeAnswer(
    step: json?['step'] as String?,
    reasonCode: json?['reasonCode'] as String?,
    reasonNote: json?['reasonNote'] as String?,
    hasVoice: json?['reasonVoice'] as bool? ?? false,
    voiceErased: json?['reasonVoiceErased'] as bool? ?? false,
    message: OfficeMessage.of(json?['message']),
    delivery: DeliveryAnswer.of(json?['answer']),
  );

  /// Where the money is: `DRAFT`, `IN_TRANSIT`, `POSTED` or `VOID`. `NOTED`:
  /// the mark of a rock, which nobody has to accept.
  final String? step;

  /// A reason of the short list of HYDRA, and what was added to it.
  final String? reasonCode;
  final String? reasonNote;
  final bool hasVoice;

  /// The office spoke; the delay of the company deleted the sound (T197).
  final bool voiceErased;

  /// Messages only (T183).
  final OfficeMessage? message;

  /// Deliveries only (T391).
  final DeliveryAnswer? delivery;

  static const _keys = [
    'step',
    'reasonCode',
    'reasonNote',
    'reasonVoice',
    'reasonVoiceErased',
    'message',
    'answer',
  ];

  /// The part of a line of the server that is kept with the entry.
  static Map<String, dynamic> of(Map<String, dynamic> line) => {
    for (final k in _keys) k: line[k],
  };

  /// The file of the voice of the office for one entry.
  static const _file = 'answer-';
  static String fileName(String entryId) => '$_file$entryId';
  static bool isAnswer(String path) => path.split('/').last.startsWith(_file);
}
