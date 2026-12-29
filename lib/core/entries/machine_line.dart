import 'package:flutter/foundation.dart';

/// Why a machine did not work.
enum Idle {
  breakdown('BREAKDOWN'),
  waiting('WAITING'),
  rain('RAIN');

  const Idle(this.word);

  /// Its name on the server.
  final String word;

  static Idle? ofWord(String? word) =>
      values.where((i) => i.word == word).firstOrNull;
}

/// One machine of the day (T355): it worked, or it did not and why.
@immutable
class MachineLine {
  const MachineLine({
    required this.name,
    required this.hours,
    this.count = 1,
    this.idle,
    this.contractId,
  });

  factory MachineLine.fromJson(Map<String, dynamic> json) => MachineLine(
    name: json['name'] as String,
    count: json['count'] as num? ?? 1,
    hours: json['hours'] as num? ?? 0,
    idle: Idle.ofWord(json['idle'] as String?),
    contractId: json['contractId'] as String?,
  );

  final String name;
  final num count;

  /// Zero when it did not work.
  final num hours;

  /// Null: it worked.
  final Idle? idle;

  /// A machine of this subcontractor. Null: ours.
  final String? contractId;

  bool isSame(MachineLine other) =>
      name == other.name && contractId == other.contractId;

  MachineLine withHours(num hours) => MachineLine(
    name: name,
    count: count,
    hours: idle == null ? hours : 0,
    idle: idle,
    contractId: contractId,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'count': count,
    'hours': hours,
    'idle': ?idle?.word,
    'contractId': ?contractId,
  };
}

extension Machines on List<MachineLine> {
  /// The machine with its new answer. The same answer again takes it away:
  /// nothing is said of it.
  List<MachineLine> touched(MachineLine line) {
    final old = where(line.isSame).firstOrNull;
    final same = old != null && old.idle == line.idle;
    return [
      for (final m in this)
        if (!m.isSame(line)) m else if (!same) line,
      if (old == null) line,
    ];
  }
}
