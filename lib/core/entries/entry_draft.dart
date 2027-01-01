import 'package:flutter/foundation.dart';

import '../capture/captured.dart';
import 'arrival_facts.dart';
import 'entry_place.dart';
import 'machine_line.dart';
import 'message_facts.dart';
import 'need_facts.dart';
import 'sub_facts.dart';
import 'team_line.dart';

/// What the server calls each kind of fact.
enum EntryKind {
  work('WORK'),
  delivery('RECEPTION'),
  cash('CASH'),
  paper('PAPER'),
  problem('PROBLEM'),
  team('TEAM'),
  money('MONEY'),

  /// « Dire ».
  message('MESSAGE'),

  /// A voice of WhatsApp, said by somebody else and shared into the app.
  shared('SHARED'),

  /// The answer to a question of the office.
  reply('REPLY'),

  /// « Il me faut » (T371).
  need('NEED'),

  /// « J'ai pris »: the same request, already served.
  took('TOOK'),

  /// « Fin de journée »: the day of a site is said complete (T374).
  day('DAY'),

  /// Our foreman answers what a subcontractor proposes (T384).
  proposal('PROPOSAL');

  const EntryKind(this.word);

  /// Its name on this phone.
  final String word;

  /// The three kinds of message are one for the server.
  bool get isMessage => this == message || this == shared || this == reply;
  bool get isNeed => this == need || this == took;

  /// Received is the end: the office has nothing to answer.
  bool get isEnd => this == reply || this == day || this == proposal;
  String get sentAs => isMessage
      ? message.word
      : isNeed
      ? need.word
      : word;

  static EntryKind? ofWord(String word) =>
      values.where((k) => k.word == word).firstOrNull;
}

/// Everything a person can say in one entry. A new one is made at each change
/// (rule K6); it becomes a fact in `EntryRepository.save`.
@immutable
class EntryDraft {
  const EntryDraft({
    required this.id,
    required this.kind,
    required this.siteId,
    required this.capturedAt,
    this.files = const [],
    this.position,
    this.place,
    this.articleId,
    this.quantity,
    this.unit,
    this.amount,
    this.partyName,
    this.paperRef,
    this.paperKind,
    this.category,
    this.blocking = false,
    this.missing,
    this.team = const [],
    this.machines = const [],
    this.boxId,
    this.note,
    this.correctsId,
    this.said = const MessageFacts(),
    this.need,
    this.arrival = const ArrivalFacts(),
    this.sub,
  });

  factory EntryDraft.fromJson(Map<String, dynamic> json) => EntryDraft(
    id: json['id'] as String,
    kind: _kindOf(json),
    siteId: json['projectId'] as String,
    capturedAt: DateTime.parse(json['capturedAt'] as String),
    files: [
      for (final f in json['media'] as List? ?? const [])
        CapturedFile.fromJson(f as Map<String, dynamic>),
    ],
    position: json['position'] == null
        ? null
        : PhonePosition.fromJson(json['position'] as Map<String, dynamic>),
    place: json['place'] == null
        ? null
        : EntryPlace.fromJson(
            json['place'] as Map<String, dynamic>,
            (json['own'] as Map?)?['place'] as String?,
          ),
    articleId: json['articleId'] as String?,
    quantity: json['quantity'] as num?,
    unit: json['uom'] as String?,
    amount: json['amount'] as num?,
    partyName: json['partyName'] as String?,
    paperRef: json['paperRef'] as String?,
    paperKind: json['paperKind'] as String?,
    category: json['category'] as String?,
    blocking: json['blocking'] as bool? ?? false,
    team: [
      for (final l in json['team'] as List? ?? const [])
        TeamLine.fromJson(l as Map<String, dynamic>),
    ],
    machines: [
      for (final l in json['machines'] as List? ?? const [])
        MachineLine.fromJson(l as Map<String, dynamic>),
    ],
    boxId: json['boxId'] as String?,
    missing: (json['own'] as Map?)?['missing'] as String?,
    note: (json['own'] as Map? ?? json)['note'] as String?,
    correctsId: json['correctsId'] as String?,
    said: MessageFacts.fromJson(
      (json['own'] as Map?)?['said'] as Map<String, dynamic>?,
    ),
    need: json['need'] == null
        ? null
        : NeedFacts.fromJson(json['need'] as Map<String, dynamic>),
    arrival: ArrivalFacts.fromJson(json),
    sub: SubFacts.of(json),
  );

  /// `taken`: beside the need, or on a line of the server.
  static EntryKind _kindOf(Map<String, dynamic> json) {
    final own = (json['own'] as Map?)?['kind'] as String?;
    final kind = EntryKind.ofWord(own ?? json['kind'] as String)!;
    final taken = (json['need'] as Map?)?['taken'] ?? json['taken'];
    return kind == EntryKind.need && taken == true ? EntryKind.took : kind;
  }

  /// Made on the phone at the first photo (rule A1).
  final String id;
  final EntryKind kind;
  final String siteId;
  final DateTime capturedAt;
  final List<CapturedFile> files;
  final PhonePosition? position;

  /// Travail and Problème, when the person chose it.
  final EntryPlace? place;
  final String? articleId;
  final num? quantity;
  final String? unit;
  final num? amount;
  final String? partyName;
  final String? paperRef;

  /// INVOICE, DELIVERY or OTHER.
  final String? paperKind;
  final String? category;
  final bool blocking;

  /// Null: all is there. Empty: something is missing, not said yet.
  final String? missing;

  /// Équipe: who is present. The other kinds leave it empty.
  final List<TeamLine> team;

  /// Équipe: the machines that were touched, and only those.
  final List<MachineLine> machines;

  /// Demander de l'argent: the box to fill.
  final String? boxId;
  final String? note;
  final String? correctsId;

  /// Messages only.
  final MessageFacts said;

  /// « Il me faut » and « J'ai pris » only.
  final NeedFacts? need;

  /// « C'est arrivé » only.
  final ArrivalFacts arrival;

  /// Between a subcontractor and our foreman only.
  final SubFacts? sub;

  Iterable<CapturedFile> get photos =>
      files.where((f) => f.kind == MediaKind.photo);
  CapturedFile? get voice =>
      files.where((f) => f.kind == MediaKind.voice).firstOrNull;

  Iterable<CapturedFile> get voices =>
      files.where((f) => f.kind == MediaKind.voice);

  /// Nothing said yet: there is nothing to keep.
  bool get isEmpty => place == null && _saysNothing;

  bool get _saysNothing =>
      files.isEmpty &&
      quantity == null &&
      amount == null &&
      note == null &&
      team.isEmpty &&
      machines.isEmpty &&
      need == null &&
      arrival.arrived == null;

  /// What gives the entry its sense is there (rule 4 of DESIGN.md).
  bool get canSend => switch (kind) {
    // What is missing is said on the page; closing is never refused.
    EntryKind.day || EntryKind.proposal => true,
    EntryKind.team => team.isNotEmpty || machines.isNotEmpty,
    EntryKind.shared => voices.isNotEmpty && said.speaker != null,
    EntryKind.money => (amount ?? 0) > 0 && boxId != null,
    // The place says the work; a problem needs more than its place.
    EntryKind.work => !isEmpty && !needsPlace,
    EntryKind.need || EntryKind.took =>
      (need?.saysSomething ?? false) || files.isNotEmpty || note != null,
    _ => !_saysNothing,
  };

  /// A place begun: the step or « jusqu'où » is missing.
  bool get needsPlace =>
      kind == EntryKind.work && place != null && !place!.isWorkSaid;

  /// A function that returns null empties a field; no function keeps it.
  EntryDraft copyWith({
    String? id,
    EntryKind? kind,
    String? siteId,
    DateTime? capturedAt,
    List<CapturedFile>? files,
    PhonePosition? position,
    bool? blocking,
    List<TeamLine>? team,
    List<MachineLine>? machines,
    MessageFacts? said,
    NeedFacts? Function()? need,
    ArrivalFacts? arrival,
    EntryPlace? Function()? place,
    String? Function()? boxId,
    String? Function()? articleId,
    num? Function()? quantity,
    String? Function()? unit,
    num? Function()? amount,
    String? Function()? partyName,
    String? Function()? paperRef,
    String? Function()? paperKind,
    String? Function()? category,
    String? Function()? missing,
    String? Function()? note,
    String? Function()? correctsId,
  }) => EntryDraft(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    siteId: siteId ?? this.siteId,
    capturedAt: capturedAt ?? this.capturedAt,
    files: files ?? this.files,
    position: position ?? this.position,
    blocking: blocking ?? this.blocking,
    team: team ?? this.team,
    machines: machines ?? this.machines,
    said: said ?? this.said,
    need: need == null ? this.need : need(),
    arrival: arrival ?? this.arrival,
    sub: sub,
    place: place == null ? this.place : place(),
    boxId: boxId == null ? this.boxId : boxId(),
    articleId: articleId == null ? this.articleId : articleId(),
    quantity: quantity == null ? this.quantity : quantity(),
    unit: unit == null ? this.unit : unit(),
    amount: amount == null ? this.amount : amount(),
    partyName: partyName == null ? this.partyName : partyName(),
    paperRef: paperRef == null ? this.paperRef : paperRef(),
    paperKind: paperKind == null ? this.paperKind : paperKind(),
    category: category == null ? this.category : category(),
    missing: missing == null ? this.missing : missing(),
    note: note == null ? this.note : note(),
    correctsId: correctsId == null ? this.correctsId : correctsId(),
  );

  /// The names of `contract/examples/entries-request.json`.
  Map<String, dynamic> toServer() => {
    'id': id,
    'projectId': siteId,
    'kind': kind.sentAs,
    'capturedAt': capturedAt.toUtc().toIso8601String(),
    'articleId': articleId,
    'quantity': quantity,
    'uom': unit,
    'amount': amount,
    'partyName': partyName,
    'paperRef': paperRef,
    'paperKind': paperKind,
    'category': category,
    if (kind == EntryKind.problem) 'blocking': blocking,
    'team': team.isEmpty ? null : [for (final l in team) l.toJson()],
    'machines': machines.isEmpty
        ? null
        : [for (final m in machines) m.toJson()],
    'boxId': boxId,
    'orderId': arrival.orderId,
    'arrived': arrival.arrived?.word,
    'note': _noteForOffice,
    'correctsId': correctsId,
    'files': files.length,
    'position': position?.toJson(),
    'place': _placeForServer,
    if (kind == EntryKind.day) 'day': _day,
    ...?sub?.toServer(),
    if (kind.isMessage) ..._messageForServer,
    if (kind.isNeed) 'need': need?.toServer(taken: kind == EntryKind.took),
  }..removeWhere((_, value) => value == null);

  /// The day on the clock of the person, not that of London.
  String get _day =>
      capturedAt.toLocal().toIso8601String().substring(0, 'yyyy-MM-dd'.length);

  Map<String, dynamic>? get _placeForServer => place == null
      ? null
      : {
          ...place!.toServer(),
          if (kind == EntryKind.work && photos.isNotEmpty) 'pictured': true,
        };

  Map<String, dynamic> get _messageForServer => {
    'source': kind == EntryKind.shared ? 'WHATSAPP' : 'SAID',
    'speaker': said.speaker?.toServer(),
    'saidFrom': said.dayFromFile ? 'FILE' : null,
    'repliesTo': said.repliesTo,
    // Known before they arrive: the same voice from two phones is one message.
    'prints': [for (final v in voices) v.sha256],
  };

  /// The office reads French and has one text for an entry: what is missing
  /// comes first, whatever the language of the phone.
  String? get _noteForOffice {
    final lines = [
      if (missing case final m?) m.isEmpty ? 'Il manque' : 'Il manque : $m',
      ?note,
    ];
    return lines.isEmpty ? null : lines.join('\n');
  }

  /// What the phone adds and the server never sees.
  static const ownKeys = {'media', 'own', 'answer'};

  /// On the phone: the same, with the files and the words as they were typed.
  Map<String, dynamic> toJson() => {
    ...toServer(),
    'media': [for (final f in files) f.toJson()],
    'own': {
      'note': note,
      'missing': missing,
      'place': ?place?.name,
      if (kind.isMessage) 'kind': kind.word,
      if (kind.isMessage) 'said': said.toJson(),
    },
  };
}
