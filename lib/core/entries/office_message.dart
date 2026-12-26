import 'package:flutter/foundation.dart';

/// What the office wrote or said.
@immutable
class OfficeSaid {
  const OfficeSaid({this.voice, this.words, this.at, this.erased = false});

  static OfficeSaid? of(Object? json) => json is! Map<String, dynamic>
      ? null
      : OfficeSaid(
          voice: json['voice'] as String?,
          words: json['words'] as String?,
          at: DateTime.tryParse(json['at'] as String? ?? ''),
          erased: json['erased'] as bool? ?? false,
        );

  /// The id of its sound on the server.
  final String? voice;
  final String? words;
  final DateTime? at;

  /// Its sound was deleted after the delay of the company (T197).
  final bool erased;
}

/// A request or a problem that the office made from the message.
@immutable
class Became {
  const Became(this.title, {required this.isProblem, required this.state});

  final String title;
  final bool isProblem;

  /// The code of HYDRA: `SERVE`, `DONE`, `REFUSED`, `CLOSED`…
  final String state;

  bool get isDone => const {'DONE', 'RESOLVED', 'CLOSED'}.contains(state);
  bool get isRefused => const {'REFUSED', 'CANCELLED'}.contains(state);
}

/// What became of a message (`message` in `GET /api/mobile/entries`).
@immutable
class OfficeMessage {
  const OfficeMessage({
    this.heard = false,
    this.heardBy,
    this.asked,
    this.answer,
    this.became = const [],
  });

  static OfficeMessage? of(Object? json) => json is! Map<String, dynamic>
      ? null
      : OfficeMessage(
          heard: json['heard'] as bool? ?? false,
          heardBy: json['heardBy'] as String?,
          asked: OfficeSaid.of(json['asked']),
          answer: OfficeSaid.of(json['answer']),
          became: [
            for (final b in json['became'] as List? ?? const [])
              Became(
                (b as Map<String, dynamic>)['title'] as String? ?? '',
                isProblem: b['kind'] == 'PROBLEM',
                state: b['state'] as String? ?? '',
              ),
          ],
        );

  final bool heard;

  /// Null with a server of before T197.
  final String? heardBy;

  /// A question that waits for this person.
  final OfficeSaid? asked;
  final OfficeSaid? answer;
  final List<Became> became;

  /// To bring on the phone while there is internet.
  List<String> get voices => [?asked?.voice, ?answer?.voice];
}
