import 'package:flutter/foundation.dart';

/// `GET /api/sub/work` (T383): one contract of a subcontractor, his work and
/// his money. Every figure comes from the server; the phone adds nothing up.
@immutable
class HisWork {
  const HisWork({
    required this.id,
    required this.site,
    required this.title,
    required this.pricesHt,
    required this.nextCode,
    required this.nextHolder,
    required this.works,
    required this.rock,
    required this.papers,
    required this.rows,
    required this.left,
    required this.taken,
    required this.paid,
  });

  factory HisWork._(Map<String, dynamic> json) {
    final next = json['next'] as Map<String, dynamic>;
    final rock = json['rock'] as Map<String, dynamic>?;
    return HisWork(
      id: json['id'] as String,
      site: json['site'] as String,
      title: json['title'] as String?,
      pricesHt: json['pricesHt'] as bool,
      nextCode: next['code'] as String,
      nextHolder: next['holder'] as String,
      works: _list(json['works'], HisLine._),
      rock: rock == null ? null : HisRock._(rock),
      papers: _list(json['papers'], HisPaper._),
      rows: _list(json['rows'], HisRow._),
      left: json['left'] as num,
      taken: _list(json['taken'], HisTaken._),
      paid: _list(json['paid'], HisPaid._),
    );
  }

  static List<HisWork> all(Map<String, dynamic> json) =>
      _list(json['contracts'], HisWork._);

  final String id;
  final String site;
  final String? title;
  final bool pricesHt;

  /// What happens next, and who holds it (OFFICE, CLIENT or HIM).
  final String nextCode;
  final String nextHolder;
  final List<HisLine> works;
  final HisRock? rock;
  final List<HisPaper> papers;
  final List<HisRow> rows;
  final num left;
  final List<HisTaken> taken;
  final List<HisPaid> paid;
}

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  for (final one in json! as List) read(one as Map<String, dynamic>),
];

@immutable
class HisLine {
  const HisLine({
    required this.designation,
    required this.unit,
    required this.planned,
    required this.done,
    required this.price,
    required this.amount,
    required this.accepted,
  });

  factory HisLine._(Map<String, dynamic> json) => HisLine(
    designation: json['designation'] as String,
    unit: json['unit'] as String?,
    planned: json['planned'] as num?,
    done: json['done'] as num,
    price: json['price'] as num?,
    amount: json['amount'] as num,
    accepted: json['accepted'] as num?,
  );

  final String designation;
  final String? unit;
  final num? planned;
  final num done;
  final num? price;
  final num amount;

  /// Accepted on site, on no attachement yet.
  final num? accepted;
}

@immutable
class HisRock {
  const HisRock({
    required this.priced,
    required this.accepted,
    required this.waiting,
    required this.refused,
  });

  factory HisRock._(Map<String, dynamic> json) => HisRock(
    priced: json['priced'] as bool,
    accepted: json['accepted'] as num,
    waiting: json['waiting'] as num,
    refused: json['refused'] as num,
  );

  final bool priced;
  final num accepted;
  final num waiting;
  final num refused;
}

/// An attachement. Without an [amount] it counts nothing yet.
@immutable
class HisPaper {
  const HisPaper({
    required this.number,
    required this.day,
    required this.state,
    required this.amount,
  });

  factory HisPaper._(Map<String, dynamic> json) => HisPaper(
    number: json['number'] as int,
    day: DateTime.parse(json['day'] as String),
    state: json['state'] as String,
    amount: json['amount'] as num?,
  );

  final int number;
  final DateTime day;
  final String state;
  final num? amount;
}

/// One line of the calculation. [sign]: 1 or -1, 0 for a total.
@immutable
class HisRow {
  const HisRow({required this.code, required this.amount, required this.sign});

  factory HisRow._(Map<String, dynamic> json) => HisRow(
    code: json['code'] as String,
    amount: json['amount'] as num,
    sign: json['sign'] as int,
  );

  final String code;
  final num amount;
  final int sign;
}

@immutable
class HisTaken {
  const HisTaken({
    required this.kind,
    required this.day,
    required this.what,
    required this.quantity,
    required this.unit,
    required this.amount,
  });

  factory HisTaken._(Map<String, dynamic> json) => HisTaken(
    kind: json['kind'] as String,
    day: DateTime.tryParse(json['day'] as String? ?? ''),
    what: json['what'] as String?,
    quantity: json['quantity'] as num?,
    unit: json['unit'] as String?,
    amount: json['amount'] as num,
  );

  final String kind;
  final DateTime? day;
  final String? what;
  final num? quantity;
  final String? unit;
  final num amount;
}

@immutable
class HisPaid {
  const HisPaid({required this.day, required this.amount, required this.state});

  factory HisPaid._(Map<String, dynamic> json) => HisPaid(
    day: DateTime.parse(json['day'] as String),
    amount: json['amount'] as num,
    state: json['state'] as String,
  );

  final DateTime day;
  final num amount;
  final String state;
}
