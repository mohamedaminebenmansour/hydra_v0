import 'dart:math';

import 'package:flutter/foundation.dart';

/// `GET /api/mobile/places`: where the work is, for the hours without
/// internet. Never an amount.
@immutable
class PlacesAnswer {
  const PlacesAnswer(this.sites, this.messages, {this.bigWorks = const {}});

  factory PlacesAnswer.fromJson(Map<String, dynamic> json) => PlacesAnswer(
    _all(json['sites'], SitePlaces.fromJson),
    _all(json['messages'], LeftMessage.fromJson),
    bigWorks: {
      for (final k in json['bigWorks'] as List? ?? const [])
        WorkKind.of((k as Map)['kind'] as String?): _all(
          k['steps'],
          FreeStep.fromJson,
        ),
    },
  );

  final List<SitePlaces> sites;
  final List<LeftMessage> messages;

  /// The steps of each big work, for what the office has not drawn (T395).
  /// Empty: a server of before, nothing without a plan can be said.
  final Map<WorkKind, List<FreeStep>> bigWorks;

  SitePlaces? site(String id) =>
      sites.where((s) => s.id == id).firstOrNull ??
      (bigWorks.isEmpty ? null : SitePlaces.nothingDrawn(id));
}

List<T> _all<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  for (final one in json as List? ?? const [])
    read(one as Map<String, dynamic>),
];

@immutable
class SitePlaces {
  const SitePlaces.nothingDrawn(this.id)
    : says = true,
      lines = const [],
      pieces = const [],
      works = const [],
      difficult = const [],
      problems = const [],
      solved = const [],
      rocks = null,
      rockToMeasure = const [];

  const SitePlaces({
    required this.id,
    required this.says,
    required this.lines,
    required this.pieces,
    required this.difficult,
    required this.problems,
    required this.solved,
    this.works = const [],
    this.rocks,
    this.rockToMeasure = const [],
  });

  factory SitePlaces.fromJson(Map<String, dynamic> json) => SitePlaces(
    id: json['id'] as String,
    says: json['says'] as bool? ?? false,
    lines: _all(json['lines'], WorkLine.fromJson),
    pieces: [
      for (final s in json['structures'] as List? ?? const [])
        for (final p in (s as Map)['pieces'] as List)
          Piece.fromJson(
            p as Map<String, dynamic>,
            s['name'] as String,
            WorkKind.of(s['kind'] as String?),
          ),
    ],
    difficult: _all(json['difficult'], KnownThing.fromJson),
    problems: _all(json['problems'], KnownThing.fromJson),
    solved: _all(json['solved'], Solved.fromJson),
    works: _all(json['works'], FreeWork.fromJson),
    rocks: json['rocks'] == null
        ? null
        : _all(json['rocks'], OpenRock.fromJson),
    rockToMeasure: _all(
      json['rockToMeasure'],
      (r) => (
        lineId: r['lineId'] as String,
        from: r['from'] as num,
        to: r['to'] as num,
      ),
    ),
  );

  final String id;

  /// This person may say how far the work came.
  final bool says;
  final List<WorkLine> lines;
  final List<Piece> pieces;

  /// Works of the chantier without a line and without a piece (T395).
  final List<FreeWork> works;
  final List<KnownThing> difficult;
  final List<KnownThing> problems;
  final List<Solved> solved;

  /// Rocks begun and not ended (T398). Null: a server of before.
  final List<OpenRock>? rocks;

  /// Said and not measured (T400): a reason is asked before it is covered.
  final List<RockThere> rockToMeasure;

  /// The metres of it under a stretch of this line.
  num rockUnder(String? lineId, num from, num to) => rockToMeasure
      .where((r) => r.lineId == lineId)
      .map((r) => min(r.to, to) - max(r.from, from))
      .where((metres) => metres > 0)
      .fold(0, (all, metres) => all + metres);

  bool get isEmpty => lines.isEmpty && pieces.isEmpty;
  WorkLine? line(String? id) => lines.where((l) => l.id == id).firstOrNull;
  Piece? piece(String? id) => pieces.where((p) => p.id == id).firstOrNull;
}

/// « Le rocher commence ici », and nobody said yet where it ends.
@immutable
class OpenRock {
  const OpenRock(this.id, this.lineId, this.pk, this.day);

  factory OpenRock.fromJson(Map<String, dynamic> json) => OpenRock(
    json['id'] as String,
    json['lineId'] as String,
    json['pk'] as num,
    DateTime.parse(json['day'] as String),
  );

  final String id;
  final String lineId;
  final num pk;
  final DateTime day;
}

/// A big work of a chantier (T393). A server of before does not say it.
enum WorkKind {
  pipe('PIPE'),
  tank('TANK'),
  station('STATION'),
  other('OTHER');

  const WorkKind(this.code);
  final String code;

  static WorkKind of(String? code) =>
      values.where((k) => k.code == code).firstOrNull ?? other;
}

/// A step of a big work, with its picture.
@immutable
class FreeStep {
  const FreeStep(this.label, this.picture);

  factory FreeStep.fromJson(Map<String, dynamic> json) =>
      FreeStep(json['label'] as String, json['picture'] as String?);

  final String label;
  final String? picture;
}

/// A work of the chantier that the office has not drawn.
@immutable
class FreeWork {
  const FreeWork(this.id, this.name, this.kind);

  factory FreeWork.fromJson(Map<String, dynamic> json) => FreeWork(
    json['id'] as String,
    json['name'] as String,
    WorkKind.of(json['kind'] as String?),
  );

  final String id;
  final String name;
  final WorkKind kind;
}

/// A point of the plan with its place on the earth.
typedef LinePoint = ({num pk, double lat, double lng});

/// Rock said on a line, from its start.
typedef RockThere = ({String lineId, num from, num to});

/// Metres of a line, from its start.
typedef Stretch = ({num from, num to});

@immutable
class WorkLine {
  const WorkLine({
    required this.id,
    required this.name,
    required this.from,
    required this.to,
    required this.points,
    required this.steps,
    this.drawn = const [],
  });

  factory WorkLine.fromJson(Map<String, dynamic> json) => WorkLine(
    id: json['id'] as String,
    name: json['name'] as String,
    from: json['from'] as num,
    to: json['to'] as num,
    points: [
      for (final p in json['points'] as List)
        (label: (p as Map)['label'] as String, pk: p['pk'] as num),
    ],
    steps: _all(json['steps'], LineStep.fromJson),
    drawn: [
      for (final p in json['points'] as List)
        if ((p as Map)['lat'] case final num lat)
          if (p['lng'] case final num lng)
            (pk: p['pk'] as num, lat: lat.toDouble(), lng: lng.toDouble()),
    ],
  );

  final String id;
  final String name;
  final num from;
  final num to;
  final List<({String label, num pk})> points;
  final List<LineStep> steps;

  /// The points placed on the map, in order: where the person stands is found
  /// on them.
  final List<LinePoint> drawn;

  LineStep? step(String? label) =>
      steps.where((s) => s.label == label).firstOrNull;
}

@immutable
class LineStep {
  const LineStep({
    required this.label,
    required this.nature,
    required this.next,
    required this.holes,
    this.asksGround = false,
    this.hidesRock = false,
    this.picture,
  });

  factory LineStep.fromJson(Map<String, dynamic> json) => LineStep(
    label: json['label'] as String,
    nature: json['nature'] as String,
    next: json['next'] as num,
    holes: [
      for (final h in json['holes'] as List? ?? const [])
        (from: (h as Map)['from'] as num, to: h['to'] as num),
    ],
    asksGround: json['asksGround'] as bool? ?? false,
    hidesRock: json['hidesRock'] as bool? ?? false,
    picture: json['picture'] as String?,
  );

  final String label;

  /// `WORK`, `PROOF` or `COVER`.
  final String nature;

  /// Where the work goes on.
  final num next;

  /// What was jumped.
  final List<Stretch> holes;

  /// It is dug: earth or rock, and sand (T369). A server of before never asks.
  final bool asksGround;

  /// The pipe or the earth goes over the rock (T400).
  final bool hidesRock;

  /// Its picture, chosen by the server (T394).
  final String? picture;
}

@immutable
class Piece {
  const Piece({
    required this.id,
    required this.name,
    required this.done,
    required this.beforePour,
    this.kind = WorkKind.other,
  });

  factory Piece.fromJson(
    Map<String, dynamic> json,
    String structure,
    WorkKind kind,
  ) => Piece(
    id: json['id'] as String,
    kind: kind,
    name: '$structure — ${json['label']}',
    done: {for (final s in json['done'] as List) s as String},
    beforePour: {
      for (final s in json['beforePour'] as List? ?? const []) s as String,
    },
  );

  static const steps = ['STEEL', 'FORM', 'POUR', 'DONE'];

  final String id;
  final String name;
  final Set<String> done;

  /// What is still missing before the concrete: `STEEL_PHOTO`, `BELOW`.
  final Set<String> beforePour;

  /// Of its structure (T393).
  final WorkKind kind;
}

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
