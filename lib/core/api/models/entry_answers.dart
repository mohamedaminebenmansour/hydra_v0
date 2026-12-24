import 'package:flutter/foundation.dart';

/// The answer for one entry of `POST /api/mobile/entries`.
@immutable
class EntryResult {
  const EntryResult({
    required this.id,
    required this.state,
    this.code,
    this.message,
  });

  factory EntryResult.fromJson(Map<String, dynamic> json) => EntryResult(
    id: json['id'] as String?,
    state: json['state'] as String,
    code: json['code'] as String?,
    message: json['message'] as String?,
  );

  final String? id;

  /// `created`, `duplicate`, `rejected` or `retry`.
  final String state;
  final String? code;
  final String? message;

  bool get received => state == 'created' || state == 'duplicate';
  bool get rejected => state == 'rejected';
}

/// One line of `GET /api/mobile/entries`: what became of an entry.
@immutable
class MineItem {
  const MineItem({
    required this.id,
    required this.kind,
    required this.projectId,
    required this.state,
    required this.capturedAt,
    required this.files,
    required this.json,
    this.stateLabel,
    this.decidedAt,
    this.decidedBy,
    this.reason,
    this.result,
  });

  factory MineItem.fromJson(Map<String, dynamic> json) => MineItem(
    id: json['id'] as String,
    kind: json['kind'] as String,
    projectId: json['projectId'] as String,
    state: json['state'] as String,
    stateLabel: json['stateLabel'] as String?,
    capturedAt: DateTime.parse(json['capturedAt'] as String),
    decidedAt: DateTime.tryParse(json['decidedAt'] as String? ?? ''),
    decidedBy: json['decidedBy'] as String?,
    reason: json['reason'] as String?,
    result: json['result'] as String?,
    files: {...(json['files'] as List).cast<String>()},
    json: json,
  );

  final String id;
  final String kind;
  final String projectId;
  final String state;
  final String? stateLabel;
  final DateTime capturedAt;
  final DateTime? decidedAt;
  final String? decidedBy;
  final String? reason;
  final String? result;

  /// The photos and voices that the server has.
  final Set<String> files;

  /// All its fields, to show an entry made on another phone.
  final Map<String, dynamic> json;
}
