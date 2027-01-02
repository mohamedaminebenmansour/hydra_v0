import 'package:flutter/foundation.dart';

/// `GET /api/mobile/money`: the boxes that this person holds. The figures are
/// those of « Ma caisse » in HYDRA: the phone calculates none.
@immutable
class MoneyAnswer {
  const MoneyAnswer(this.boxes);

  factory MoneyAnswer.fromJson(Map<String, dynamic> json) => MoneyAnswer([
    for (final b in json['boxes'] as List)
      BoxMoney.fromJson(b as Map<String, dynamic>),
  ]);

  final List<BoxMoney> boxes;
}

@immutable
class BoxMoney {
  const BoxMoney({
    required this.id,
    required this.name,
    required this.countFirst,
    required this.lines,
    this.left,
    this.waiting,
    this.inDrawer,
    this.ownMoney,
    this.toReceive,
  });

  factory BoxMoney.fromJson(Map<String, dynamic> json) {
    final box = json['box'] as Map<String, dynamic>;
    return BoxMoney(
      id: box['id'] as String,
      name: box['name'] as String,
      left: box['left'] as num?,
      waiting: box['waiting'] as num?,
      inDrawer: box['inDrawer'] as num?,
      ownMoney: box['ownMoney'] as num?,
      toReceive: box['toReceive'] as num?,
      countFirst: box['countFirst'] as bool? ?? false,
      lines: [
        for (final l in json['lines'] as List)
          MoneyLine.fromJson(l as Map<String, dynamic>),
      ],
    );
  }

  final String id;
  final String name;

  /// Null while the box must be counted first.
  final num? left;

  /// My tickets that the office has not accepted yet.
  final num? waiting;

  /// What must be in the drawer: the balance less my tickets not accepted yet.
  /// Null: a server older than T451, or a box to count first.
  final num? inDrawer;

  /// What I paid with my own money, when my tickets are above the balance.
  final num? ownMoney;

  /// Sent to this box, not yet received.
  final num? toReceive;
  final bool countFirst;
  final List<MoneyLine> lines;
}

@immutable
class MoneyLine {
  const MoneyLine({
    required this.date,
    required this.amount,
    this.who,
    this.label,
    this.transfer = false,
    this.onTheWay = false,
  });

  factory MoneyLine.fromJson(Map<String, dynamic> json) => MoneyLine(
    date: DateTime.parse(json['date'] as String),
    amount: json['amount'] as num,
    who: json['who'] as String?,
    label: json['label'] as String?,
    transfer: json['transfer'] as bool? ?? false,
    onTheWay: json['onTheWay'] as bool? ?? false,
  );

  final DateTime date;

  /// Negative: money that went out.
  final num amount;
  final String? who;
  final String? label;
  final bool transfer;
  final bool onTheWay;
}
