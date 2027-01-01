import 'package:flutter/foundation.dart';

/// What a subcontractor says of his day, waiting for our foreman (T384).
@immutable
class SubProposal {
  const SubProposal({
    required this.id,
    required this.company,
    required this.day,
    required this.team,
    required this.machines,
    required this.problem,
    required this.note,
  });

  factory SubProposal.fromJson(Map<String, dynamic> json) => SubProposal(
    id: json['id'] as String,
    company: json['company'] as String,
    day: DateTime.parse(json['day'] as String),
    team: [
      for (final l in json['team'] as List)
        ProposedPeople._(l as Map<String, dynamic>),
    ],
    machines: [
      for (final l in json['machines'] as List)
        ProposedMachine._(l as Map<String, dynamic>),
    ],
    problem: json['problem'] as String?,
    note: json['note'] as String?,
  );

  final String id;
  final String company;
  final DateTime day;
  final List<ProposedPeople> team;
  final List<ProposedMachine> machines;

  /// The kind of problem in the words of the company; null for a team.
  final String? problem;
  final String? note;
}

/// So many people of a trade.
@immutable
class ProposedPeople {
  ProposedPeople._(Map<String, dynamic> json)
    : trade = json['trade'] as String,
      count = json['count'] as num,
      hours = json['hours'] as num;

  final String trade;
  final num count;
  final num hours;
}

@immutable
class ProposedMachine {
  ProposedMachine._(Map<String, dynamic> json)
    : name = json['name'] as String,
      idle = json['idle'] as String?;

  final String name;

  /// BREAKDOWN, WAITING or RAIN; null: it worked.
  final String? idle;
}
