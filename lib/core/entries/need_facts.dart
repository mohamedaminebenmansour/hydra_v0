import 'package:flutter/foundation.dart';

/// What is needed, or what was taken in the store (T371).
enum NeedKind {
  material('MATERIAL'),
  machine('MACHINE'),
  people('PEOPLE'),
  other('OTHER');

  const NeedKind(this.word);
  final String word;
}

/// « Il me faut » and « J'ai pris »: the request that exists at the office
/// (`hydraManagmnet/docs/modules/field/besoin.md`).
@immutable
class NeedFacts {
  const NeedFacts({
    required this.kind,
    this.itemId,
    this.words,
    this.neededOn,
    this.urgent = false,
  });

  factory NeedFacts.fromJson(Map<String, dynamic> json) => NeedFacts(
    kind: NeedKind.values.firstWhere(
      (k) => k.word == json['kind'],
      orElse: () => NeedKind.other,
    ),
    itemId: json['itemId'] as String?,
    words: json['words'] as String?,
    neededOn: json['neededOn'] as String?,
    urgent: json['urgent'] as bool? ?? false,
  );

  final NeedKind kind;

  /// A material of the list of the company.
  final String? itemId;

  /// Its name as it was seen: said even when the list changed since.
  final String? words;

  /// `2026-12-30`. Null: as soon as possible.
  final String? neededOn;
  final bool urgent;

  /// « Autre chose » alone says nothing.
  bool get saysSomething => kind != NeedKind.other || words != null;

  /// Another thing keeps the day and « urgent ».
  NeedFacts of(NeedKind kind, {String? itemId, String? words}) => NeedFacts(
    kind: kind,
    itemId: itemId,
    words: words,
    neededOn: neededOn,
    urgent: urgent,
  );

  NeedFacts when({required String? neededOn, required bool urgent}) =>
      NeedFacts(
        kind: kind,
        itemId: itemId,
        words: words,
        neededOn: neededOn,
        urgent: urgent,
      );

  Map<String, dynamic> toServer({required bool taken}) => {
    'kind': kind.word,
    'itemId': itemId,
    'words': words,
    'neededOn': taken ? null : neededOn,
    'urgent': urgent && !taken ? true : null,
    'taken': taken ? true : null,
  }..removeWhere((_, value) => value == null);
}
