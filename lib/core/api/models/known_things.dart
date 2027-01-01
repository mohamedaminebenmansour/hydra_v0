import 'package:flutter/foundation.dart';

/// A difficult place or an open problem.
@immutable
class KnownThing {
  const KnownThing({
    required this.kind,
    required this.where,
    this.lineId,
    this.pieceId,
    this.from,
    this.to,
    this.note,
    this.missing = const [],
  });

  factory KnownThing.fromJson(Map<String, dynamic> json) => KnownThing(
    kind: json['kind'] as String,
    where: json['where'] as String? ?? '',
    lineId: json['lineId'] as String?,
    pieceId: json['pieceId'] as String?,
    from: json['from'] as num?,
    to: json['to'] as num?,
    note: (json['note'] ?? json['text']) as String?,
    missing: [
      for (final m in json['missing'] as List? ?? const []) m as String,
    ],
  );

  final String kind;
  final String where;
  final String? lineId;
  final String? pieceId;
  final num? from;
  final num? to;
  final String? note;
  final List<String> missing;
}

/// A problem that somebody already solved on this chantier.
@immutable
class Solved {
  const Solved({required this.kind, required this.where, this.solution});

  factory Solved.fromJson(Map<String, dynamic> json) => Solved(
    kind: json['kind'] as String,
    where: json['where'] as String? ?? '',
    solution: json['solution'] as String?,
  );

  final String kind;
  final String where;
  final String? solution;
}

/// What somebody left on the map: words, a voice, or both.
@immutable
class LeftMessage {
  const LeftMessage({
    required this.id,
    required this.title,
    required this.from,
    required this.at,
    this.text,
    this.forMe = false,
    this.voice = false,
    this.erased = false,
    this.heard = false,
  });

  factory LeftMessage.fromJson(Map<String, dynamic> json) => LeftMessage(
    id: json['id'] as String,
    title: json['title'] as String,
    text: json['text'] as String?,
    from: json['from'] as String? ?? '',
    at: DateTime.parse(json['at'] as String),
    forMe: json['forMe'] as bool? ?? false,
    voice: json['voice'] as bool? ?? false,
    erased: json['erased'] as bool? ?? false,
    heard: json['heard'] as bool? ?? false,
  );

  final String id;
  final String title;
  final String? text;
  final String from;
  final DateTime at;
  final bool forMe;
  final bool voice;

  /// The delay of the company deleted the sound.
  final bool erased;
  final bool heard;
}
