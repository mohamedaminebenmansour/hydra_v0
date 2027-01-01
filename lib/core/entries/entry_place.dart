import 'package:flutter/foundation.dart';

import 'ground.dart';

/// One of the two moments of a rock (T398).
enum RockSide {
  begin('BEGIN'),
  end('END');

  const RockSide(this.code);
  final String code;

  static RockSide? of(String? code) =>
      values.where((s) => s.code == code).firstOrNull;
}

/// Where the fact is: a line with its metres, or a piece of a structure. The
/// server works out everything else (docs/SYNC.md §4).
@immutable
class EntryPlace {
  const EntryPlace({
    required this.name,
    this.lineId,
    this.pieceId,
    this.workKind,
    this.ouvrageId,
    this.step,
    this.fromPk,
    this.toPk,
    this.grounds = const [],
    this.rock,
    this.rockId,
    this.found = false,
    this.why,
  });

  /// [name] is kept beside: the server never sees it.
  factory EntryPlace.fromJson(Map<String, dynamic> json, String? name) =>
      EntryPlace(
        name: name ?? '',
        lineId: json['lineId'] as String?,
        pieceId: json['pieceId'] as String?,
        workKind: json['workKind'] as String?,
        ouvrageId: json['ouvrageId'] as String?,
        step: json['step'] as String?,
        fromPk: json['fromPk'] as num?,
        toPk: json['toPk'] as num?,
        grounds: [
          for (final g in json['grounds'] as List? ?? const [])
            GroundStretch.fromJson(g as Map<String, dynamic>),
        ],
        rock: RockSide.of(json['rock'] as String?),
        rockId: json['rockId'] as String?,
        found: json['found'] as bool? ?? false,
        why: json['why'] as String?,
      );

  /// « Conduite 1 », « Réservoir — Voile 3 »: the words of the company.
  final String name;
  final String? lineId;
  final String? pieceId;

  /// A work that the office has not drawn (T395): `PIPE`, `TANK`, `STATION` or
  /// `OTHER`, and which one when the chantier knows it.
  final String? workKind;
  final String? ouvrageId;

  /// On a line, the words of the company; on a piece, a code (`STEEL`…).
  final String? step;

  /// Metres from the start of the line.
  final num? fromPk;
  final num? toPk;

  /// Earth, rock and sand of this stretch, when the step asks it (T369).
  /// Another stretch begins the question again.
  final List<GroundStretch> grounds;

  /// Here the rock begins or ends, at [toPk] (T398). A place, never a length.
  final RockSide? rock;

  /// The beginning that this end closes.
  final String? rockId;

  /// The phone found the place on the line, the person left it.
  final bool found;

  /// Why the pipe goes over a rock that nobody measured (T400): `NO_WAIT`,
  /// `CLIENT_SAW` or `OFFICE_KNOWS`. Asked, never required.
  final String? why;

  EntryPlace because(String? why) => EntryPlace(
    name: name,
    lineId: lineId,
    step: step,
    fromPk: fromPk,
    toPk: toPk,
    grounds: grounds,
    why: why,
  );

  /// Work is said with its step, and on a line with « jusqu'où ».
  bool get isWorkSaid =>
      step != null && (pieceId != null || workKind != null || toPk != null);

  /// The step begins the question again: the metres go.
  EntryPlace onStep(String code) => EntryPlace(
    name: name,
    lineId: lineId,
    pieceId: pieceId,
    workKind: workKind,
    ouvrageId: ouvrageId,
    step: code,
  );

  EntryPlace between(num from, num to) => EntryPlace(
    name: name,
    lineId: lineId,
    pieceId: pieceId,
    step: step,
    fromPk: from,
    toPk: to,
  );

  /// The same metres of the same work, whatever is said of the ground.
  bool isLike(EntryPlace? other) =>
      other != null &&
      lineId == other.lineId &&
      pieceId == other.pieceId &&
      workKind == other.workKind &&
      ouvrageId == other.ouvrageId &&
      step == other.step &&
      rock == other.rock &&
      rockId == other.rockId &&
      fromPk == other.fromPk &&
      toPk == other.toPk;

  EntryPlace inGround(List<GroundStretch> grounds) => EntryPlace(
    name: name,
    lineId: lineId,
    pieceId: pieceId,
    step: step,
    fromPk: fromPk,
    toPk: toPk,
    grounds: grounds,
  );

  /// The same rock at another place, said by the person.
  EntryPlace rockAt(num pk) => EntryPlace(
    name: name,
    lineId: lineId,
    step: step,
    toPk: pk,
    rock: rock,
    rockId: rockId,
  );

  Map<String, dynamic> toServer() => {
    'lineId': lineId,
    'pieceId': pieceId,
    'workKind': workKind,
    'ouvrageId': ouvrageId,
    'step': step,
    'fromPk': fromPk,
    'toPk': toPk,
    'rock': rock?.code,
    'rockId': rockId,
    'found': found ? true : null,
    'why': why,
    'grounds': grounds.isEmpty ? null : [for (final g in grounds) g.toJson()],
  }..removeWhere((_, value) => value == null);
}
