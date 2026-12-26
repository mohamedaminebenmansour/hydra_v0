import 'package:flutter/foundation.dart';

/// Who said a voice of WhatsApp that this person shares: an account, a
/// subcontractor, or a name.
@immutable
class Speaker {
  const Speaker({this.userId, this.partyId, this.name, this.company});

  factory Speaker.fromJson(Map<String, dynamic> json) => Speaker(
    userId: json['userId'] as String?,
    partyId: json['partyId'] as String?,
    name: json['name'] as String?,
    company: json['company'] as String?,
  );

  final String? userId;
  final String? partyId;
  final String? name;

  /// The subcontractor for whom this name works.
  final String? company;

  /// « Le chef (ST-A) ».
  String get label => company == null ? name ?? '' : '$name ($company)';

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'partyId': partyId,
    'name': name,
    'company': company,
  };

  /// One way to say who: the id, or the name when there is none, or the name
  /// of a person of a subcontractor.
  Map<String, dynamic> toServer() => {
    'userId': userId,
    'partyId': partyId,
    'name': userId == null && (partyId == null || company != null)
        ? name
        : null,
  }..removeWhere((_, value) => value == null);
}
