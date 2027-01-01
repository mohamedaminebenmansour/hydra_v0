import 'package:flutter/foundation.dart';

enum Arrived {
  all('ALL'),
  missing('MISSING'),
  damaged('DAMAGED');

  const Arrived(this.word);
  final String word;
}

/// « C'est arrivé » (T372): which order, and in what state. Only the office
/// receives: nothing here moves the stock.
@immutable
class ArrivalFacts {
  const ArrivalFacts({this.orderId, this.arrived});

  factory ArrivalFacts.fromJson(Map<String, dynamic> json) => ArrivalFacts(
    orderId: json['orderId'] as String?,
    arrived: Arrived.values.where((a) => a.word == json['arrived']).firstOrNull,
  );

  final String? orderId;
  final Arrived? arrived;

  /// Something is missing or damaged: the voice comes first (T391).
  bool get isWrong => arrived != null && arrived != Arrived.all;

  ArrivalFacts ofOrder(String? orderId) =>
      ArrivalFacts(orderId: orderId, arrived: arrived);

  ArrivalFacts inState(Arrived? arrived) =>
      ArrivalFacts(orderId: orderId, arrived: arrived);
}
