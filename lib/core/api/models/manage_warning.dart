import 'package:flutter/foundation.dart';

/// What will stop a chantier soon (T385), with the figures it is made from.
/// The server calculated them; the phone only writes the sentence.
@immutable
class ManageWarning {
  const ManageWarning({
    required this.kind,
    required this.projectId,
    required this.site,
    required this.subjectId,
    required this.what,
    required this.mark,
    required this.reason,
    this.left,
    this.perDay,
    this.unit,
    this.litres,
    this.expected,
    this.days,
  });

  factory ManageWarning.fromJson(Map<String, dynamic> json) => ManageWarning(
    kind: json['kind'] as String,
    projectId: json['projectId'] as String,
    site: json['site'] as String,
    subjectId: json['subjectId'] as String,
    what: json['what'] as String,
    mark: json['mark'] as String,
    reason: json['reason'] as String,
    left: json['left'] as num?,
    perDay: json['perDay'] as num?,
    unit: json['unit'] as String?,
    litres: json['litres'] as num?,
    expected: json['expected'] as num?,
    days: json['days'] as int?,
  );

  /// STOCK_LOW, FUEL_GAP or MACHINE_SILENT. Another one comes from a newer
  /// server: its [reason] is shown as it is.
  final String kind;
  final String projectId;
  final String site;

  /// The material or the machine.
  final String subjectId;
  final String what;

  /// The fact it is made from: it goes back with « Pas utile ».
  final String mark;

  /// In French, for the page of the office.
  final String reason;
  final num? left;
  final num? perDay;
  final String? unit;
  final num? litres;
  final num? expected;
  final int? days;

  Map<String, Object?> word({required bool back}) => {
    'back': back,
    'kind': kind,
    'projectId': projectId,
    'subjectId': subjectId,
    'mark': mark,
  };
}
