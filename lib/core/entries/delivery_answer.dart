import 'package:flutter/foundation.dart';

/// What became of « il manque » or « abîmé » (T391): who has it, and what the
/// office answered. Null for a delivery without a problem.
@immutable
class DeliveryAnswer {
  const DeliveryAnswer({this.solved = false, this.who, this.said, this.at});

  static DeliveryAnswer? of(Object? json) => json is! Map<String, dynamic>
      ? null
      : DeliveryAnswer(
          solved: json['state'] == 'SOLVED',
          who: json['who'] as String?,
          said: json['said'] as String?,
          at: DateTime.tryParse(json['at'] as String? ?? ''),
        );

  final bool solved;

  /// Null while nobody has it.
  final String? who;
  final String? said;
  final DateTime? at;
}
