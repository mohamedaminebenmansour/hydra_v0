import 'package:flutter/foundation.dart';

/// `GET /api/sub/start` (T381): who he is here, and his contracts.
@immutable
class HisAnswer {
  const HisAnswer({
    required this.personName,
    required this.firm,
    required this.company,
    required this.contracts,
  });

  factory HisAnswer.fromJson(Map<String, dynamic> json) => HisAnswer(
    personName: json['personName'] as String,
    firm: json['firm'] as String,
    company: json['company'] as String,
    contracts: [
      for (final c in json['contracts'] as List)
        HisContract.fromJson(c as Map<String, dynamic>),
    ],
  );

  final String personName;

  /// His own firm, and the one he works for.
  final String firm;
  final String company;
  final List<HisContract> contracts;
}

@immutable
class HisContract {
  const HisContract({
    required this.id,
    required this.reference,
    required this.title,
    required this.site,
  });

  factory HisContract.fromJson(Map<String, dynamic> json) => HisContract(
    id: json['id'] as String,
    reference: json['reference'] as String,
    title: json['title'] as String?,
    site: json['site'] as String,
  );

  final String id;
  final String reference;
  final String? title;
  final String site;
}
