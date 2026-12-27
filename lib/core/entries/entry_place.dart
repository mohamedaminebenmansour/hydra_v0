import 'package:flutter/foundation.dart';

/// Where the fact is: a line with its metres, or a piece of a structure. The
/// server works out everything else (docs/SYNC.md §4).
@immutable
class EntryPlace {
  const EntryPlace({
    required this.name,
    this.lineId,
    this.pieceId,
    this.step,
    this.fromPk,
    this.toPk,
  });

  /// [name] is kept beside: the server never sees it.
  factory EntryPlace.fromJson(Map<String, dynamic> json, String? name) =>
      EntryPlace(
        name: name ?? '',
        lineId: json['lineId'] as String?,
        pieceId: json['pieceId'] as String?,
        step: json['step'] as String?,
        fromPk: json['fromPk'] as num?,
        toPk: json['toPk'] as num?,
      );

  /// « Conduite 1 », « Réservoir — Voile 3 »: the words of the company.
  final String name;
  final String? lineId;
  final String? pieceId;

  /// On a line, the words of the company; on a piece, a code (`STEEL`…).
  final String? step;

  /// Metres from the start of the line.
  final num? fromPk;
  final num? toPk;

  /// Work is said with its step, and on a line with « jusqu'où ».
  bool get isWorkSaid => step != null && (pieceId != null || toPk != null);

  /// The step begins the question again: the metres go.
  EntryPlace onStep(String code) =>
      EntryPlace(name: name, lineId: lineId, pieceId: pieceId, step: code);

  EntryPlace between(num from, num to) => EntryPlace(
    name: name,
    lineId: lineId,
    pieceId: pieceId,
    step: step,
    fromPk: from,
    toPk: to,
  );

  Map<String, dynamic> toServer() => {
    'lineId': lineId,
    'pieceId': pieceId,
    'step': step,
    'fromPk': fromPk,
    'toPk': toPk,
  }..removeWhere((_, value) => value == null);
}
