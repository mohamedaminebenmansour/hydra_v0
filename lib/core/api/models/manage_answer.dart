import 'package:flutter/foundation.dart';

import 'manage_warning.dart';

/// `GET /api/mobile/manage`: « Gestion » (SV28). The items, the figures and
/// the rights are those of the office: the phone calculates none.
@immutable
class ManageAnswer {
  const ManageAnswer({
    required this.steps,
    required this.works,
    required this.office,
    required this.figures,
    required this.photos,
    this.warnings = const [],
  });

  factory ManageAnswer.fromJson(Map<String, dynamic> json) => ManageAnswer(
    steps: _all(json['steps'], ManageStep.fromJson),
    works: _all(json['works'], ManageWork.fromJson),
    office: json['office'] as int? ?? 0,
    figures: _all(json['figures'], ManageFigure.fromJson),
    photos: _all(json['photos'], DayPhoto.fromJson),
    warnings: _all(json['warnings'], ManageWarning.fromJson),
  );

  /// Payments, orders and requests that wait for this person.
  final List<ManageStep> steps;

  /// What the site did, to accept or to refuse.
  final List<ManageWork> works;

  /// How many more only the office can decide.
  final int office;
  final List<ManageFigure> figures;
  final List<DayPhoto> photos;

  /// Three at most (T385). Empty with a server of before.
  final List<ManageWarning> warnings;
}

List<T> _all<T>(Object? list, T Function(Map<String, dynamic>) read) => [
  for (final one in list as List? ?? const [])
    read(one as Map<String, dynamic>),
];

enum StepType { payment, order, request }

@immutable
class ManageStep {
  const ManageStep({
    required this.id,
    required this.type,
    required this.seal,
    required this.canApprove,
    this.who,
    this.amount,
    this.what,
    this.invoice,
    this.site,
    this.askedBy,
    this.since,
    this.late = false,
    this.looks = const [],
    this.note,
    this.work,
    this.lines = const [],
    this.photo = false,
    this.paper = false,
    this.insteadOf,
  });

  factory ManageStep.fromJson(Map<String, dynamic> json) => ManageStep(
    id: json['id'] as String,
    type: switch (json['type']) {
      'PAYMENT' => StepType.payment,
      'ORDER' => StepType.order,
      _ => StepType.request,
    },
    seal: json['seal'] as String,
    canApprove: json['canApprove'] as bool? ?? false,
    who: json['who'] as String?,
    amount: json['amount'] as num?,
    what: json['what'] as String?,
    invoice: json['invoice'] as String?,
    site: json['site'] as String?,
    askedBy: json['askedBy'] as String?,
    since: DateTime.tryParse(json['since'] as String? ?? ''),
    late: json['late'] as bool? ?? false,
    looks: [...(json['looks'] as List? ?? const []).cast<String>()],
    note: json['note'] as String?,
    work: json['work'] as String?,
    lines: _all(json['lines'], OrderedLine.fromJson),
    photo: json['photo'] as bool? ?? false,
    paper: json['paper'] as bool? ?? false,
    insteadOf: json['insteadOf'] as String?,
  );

  final String id;
  final StepType type;

  /// The proof of what was read, sent back with the decision.
  final String seal;
  final bool canApprove;
  final String? who;
  final num? amount;
  final String? what;
  final String? invoice;
  final String? site;
  final String? askedBy;
  final DateTime? since;
  final bool late;

  /// Codes of what to check first, in the order of the office.
  final List<String> looks;
  final String? note;
  final String? work;
  final List<OrderedLine> lines;

  /// Its paper is a picture that opens here; else [paper] says it exists.
  final bool photo;
  final bool paper;

  /// The person whose turn it is, when the gérant reads in their place.
  final String? insteadOf;
}

@immutable
class OrderedLine {
  const OrderedLine(this.label, this.quantity, this.unit, this.price);

  factory OrderedLine.fromJson(Map<String, dynamic> json) => OrderedLine(
    json['label'] as String,
    json['quantity'] as num,
    json['unit'] as String? ?? '',
    json['price'] as num?,
  );

  final String label;
  final num quantity;
  final String unit;
  final num? price;
}

@immutable
class ManageWork {
  const ManageWork({
    required this.id,
    required this.seal,
    required this.site,
    required this.at,
    this.line,
    this.step,
    this.where,
    this.metres,
    this.who,
    this.note,
    this.photos = const [],
    this.team,
    this.articles = const [],
    this.why,
    this.says = const [],
  });

  factory ManageWork.fromJson(Map<String, dynamic> json) => ManageWork(
    id: json['id'] as String,
    seal: json['seal'] as String,
    site: json['site'] as String,
    at: DateTime.parse(json['at'] as String),
    line: json['line'] as String?,
    step: json['step'] as String?,
    where: json['where'] as String?,
    metres: json['metres'] as num?,
    who: json['who'] as String?,
    note: json['note'] as String?,
    photos: [...(json['photos'] as List? ?? const []).cast<String>()],
    team: json['team'] as String?,
    articles: _all(json['articles'], OrderedLine.fromJson),
    why: json['why'] as String?,
    says: [...(json['says'] as List? ?? const []).cast<String>()],
  );

  final String id;
  final String seal;
  final String site;
  final DateTime at;
  final String? line;
  final String? step;
  final String? where;
  final num? metres;
  final String? who;
  final String? note;
  final List<String> photos;
  final String? team;
  final List<OrderedLine> articles;

  /// What is missing to accept it here; null = « Accepter » is possible.
  final String? why;
  final List<String> says;
}

@immutable
class ManageFigure {
  const ManageFigure(this.code, this.value, this.of);

  factory ManageFigure.fromJson(Map<String, dynamic> json) => ManageFigure(
    json['code'] as String,
    json['value'] as num,
    json['of'] as int?,
  );

  final String code;
  final num value;
  final int? of;
}

@immutable
class DayPhoto {
  const DayPhoto({
    required this.id,
    required this.site,
    required this.at,
    this.what,
    this.who,
  });

  factory DayPhoto.fromJson(Map<String, dynamic> json) => DayPhoto(
    id: json['id'] as String,
    site: json['site'] as String,
    at: DateTime.parse(json['at'] as String),
    what: json['what'] as String?,
    who: json['who'] as String?,
  );

  final String id;
  final String site;
  final DateTime at;
  final String? what;
  final String? who;
}

/// One decision, taken with internet and never kept to be sent later.
@immutable
class ManageDecision {
  const ManageDecision.step(this.id, this.seal, {required this.yes, this.code})
    : kind = 'STEP';
  const ManageDecision.work(this.id, this.seal, {required this.yes, this.code})
    : kind = 'WORK';

  final String kind;
  final String id;
  final String seal;
  final bool yes;

  /// The reason of a no, one of the list of HYDRA.
  final String? code;

  Map<String, Object?> toJson() => {
    'kind': kind,
    'id': id,
    'yes': yes,
    'code': code,
    'seal': seal,
  };
}
