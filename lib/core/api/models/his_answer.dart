import 'package:flutter/foundation.dart';

import 'start_answer.dart';

/// `GET /api/sub/start` (T381): who he is here, and his contracts.
@immutable
class HisAnswer {
  const HisAnswer({
    required this.personName,
    required this.firm,
    required this.company,
    required this.contracts,
    this.words,
  });

  factory HisAnswer.fromJson(Map<String, dynamic> json) => HisAnswer(
    personName: json['personName'] as String,
    firm: json['firm'] as String,
    company: json['company'] as String,
    contracts: [
      for (final c in json['contracts'] as List)
        HisContract.fromJson(c as Map<String, dynamic>),
    ],
    words: json['words'] == null
        ? null
        : HisWords._(json['words'] as Map<String, dynamic>),
  );

  final String personName;

  /// His own firm, and the one he works for.
  final String firm;
  final String company;
  final List<HisContract> contracts;

  /// What he may choose when he says his day (T384). Null: a server of before,
  /// which would lose it.
  final HisWords? words;
}

/// Lists and nothing typed: no name of a person can be written.
@immutable
class HisWords {
  const HisWords({
    required this.trades,
    required this.machines,
    required this.problems,
  });

  factory HisWords._(Map<String, dynamic> json) => HisWords(
    trades: {
      for (final t in json['trades'] as List)
        (t as Map<String, dynamic>)['name'] as String: TradeLook.fromJson(t),
    },
    machines: [...(json['machines'] as List).cast<String>()],
    problems: [
      for (final p in json['problems'] as List)
        ProblemKind(
          code: (p as Map<String, dynamic>)['code'] as String,
          label: p['label'] as String,
        ),
    ],
  );

  final Map<String, TradeLook> trades;
  final List<String> machines;
  final List<ProblemKind> problems;
}

@immutable
class HisContract {
  const HisContract({
    required this.id,
    required this.siteId,
    required this.reference,
    required this.title,
    required this.site,
  });

  factory HisContract.fromJson(Map<String, dynamic> json) => HisContract(
    id: json['id'] as String,
    siteId: json['siteId'] as String?,
    reference: json['reference'] as String,
    title: json['title'] as String?,
    site: json['site'] as String,
  );

  final String id;

  /// Null: a server of before.
  final String? siteId;
  final String reference;
  final String? title;
  final String site;
}
