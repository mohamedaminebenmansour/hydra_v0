import 'package:flutter/foundation.dart';

/// People of one trade, present today. Names come with step 5 of the plan.
@immutable
class TeamLine {
  const TeamLine({
    required this.trade,
    required this.count,
    required this.hours,
    this.contractId,
  });

  factory TeamLine.fromJson(Map<String, dynamic> json) => TeamLine(
    trade: json['trade'] as String,
    count: json['count'] as num,
    hours: json['hours'] as num,
    contractId: json['contractId'] as String?,
  );

  final String trade;
  final num count;

  /// Hours of each person.
  final num hours;

  /// People of this subcontractor. Null: ours.
  final String? contractId;

  bool isSame(TeamLine other) =>
      trade == other.trade && contractId == other.contractId;

  TeamLine copyWith({num? count, num? hours}) => TeamLine(
    trade: trade,
    contractId: contractId,
    count: count ?? this.count,
    hours: hours ?? this.hours,
  );

  Map<String, dynamic> toJson() => {
    'trade': trade,
    'count': count,
    'hours': hours,
    'contractId': ?contractId,
  };
}

extension Team on List<TeamLine> {
  num get people => fold(0, (sum, line) => sum + line.count);

  /// The line with its new number: added, changed, or gone at zero.
  List<TeamLine> withLine(TeamLine line) => [
    for (final l in this)
      if (!l.isSame(line)) l else if (line.count > 0) line,
    if (line.count > 0 && !any(line.isSame)) line,
  ];
}
