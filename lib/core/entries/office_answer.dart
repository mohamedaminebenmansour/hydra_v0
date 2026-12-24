import 'package:flutter/foundation.dart';

/// What the office said, in codes: the phone says it in the language of the
/// person (SV13). Empty with a server of before.
@immutable
class OfficeAnswer {
  const OfficeAnswer({
    this.step,
    this.reasonCode,
    this.reasonNote,
    this.hasVoice = false,
  });

  factory OfficeAnswer.fromJson(Map<String, dynamic>? json) => OfficeAnswer(
    step: json?['step'] as String?,
    reasonCode: json?['reasonCode'] as String?,
    reasonNote: json?['reasonNote'] as String?,
    hasVoice: json?['reasonVoice'] as bool? ?? false,
  );

  /// Where the money is: `DRAFT`, `IN_TRANSIT`, `POSTED` or `VOID`.
  final String? step;

  /// A reason of the short list of HYDRA, and what was added to it.
  final String? reasonCode;
  final String? reasonNote;
  final bool hasVoice;

  static const _keys = ['step', 'reasonCode', 'reasonNote', 'reasonVoice'];

  /// The part of a line of the server that is kept with the entry.
  static Map<String, dynamic> of(Map<String, dynamic> line) => {
    for (final k in _keys) k: line[k],
  };

  /// The file of the voice of the office for one entry.
  static const _file = 'answer-';
  static String fileName(String entryId) => '$_file$entryId';
  static bool isAnswer(String path) => path.split('/').last.startsWith(_file);
}
