import 'package:flutter/foundation.dart';

/// What nobody said today on this site. A word that this version does not know
/// is left out: the person may close the day anyway.
enum EveningGap {
  people('PEOPLE'),
  machines('MACHINES'),
  work('WORK'),
  files('FILES');

  const EveningGap(this.word);
  final String word;
}

/// `GET /api/mobile/evening`: what HYDRA holds of one day of one site (T374).
/// The server counts; the phone shows.
@immutable
class Evening {
  const Evening({
    this.people,
    this.machines,
    this.works = const [],
    this.photos = 0,
    this.deliveries = 0,
    this.problems = 0,
    this.needs = 0,
    this.missing = const [],
    this.closed,
  });

  factory Evening.fromJson(Map<String, dynamic> json) {
    final missing = json['missing'] as List? ?? const [];
    final closed = json['closed'] as Map<String, dynamic>?;
    return Evening(
      people: json['people'] as num?,
      machines: json['machines'] as num?,
      works: [
        for (final w in json['works'] as List? ?? const [])
          EveningWork.fromJson(w as Map<String, dynamic>),
      ],
      photos: json['photos'] as int? ?? 0,
      deliveries: json['deliveries'] as int? ?? 0,
      problems: json['problems'] as int? ?? 0,
      needs: json['needs'] as int? ?? 0,
      missing: [
        for (final gap in EveningGap.values)
          if (missing.contains(gap.word)) gap,
      ],
      closed: closed == null
          ? null
          : (
              by: closed['by'] as String? ?? '',
              at: DateTime.parse(closed['at'] as String),
            ),
    );
  }

  /// Null: nobody said it. Never shown as zero.
  final num? people;
  final num? machines;
  final List<EveningWork> works;
  final int photos;
  final int deliveries;
  final int problems;
  final int needs;
  final List<EveningGap> missing;
  final ({String by, DateTime at})? closed;
}

@immutable
class EveningWork {
  const EveningWork({
    required this.what,
    this.quantity,
    this.unit,
    this.exact = true,
  });

  factory EveningWork.fromJson(Map<String, dynamic> json) => EveningWork(
    what: json['what'] as String? ?? '',
    quantity: json['quantity'] as num?,
    unit: json['unit'] as String?,
    exact: json['exact'] as bool? ?? true,
  );

  final String what;
  final num? quantity;
  final String? unit;

  /// False: « environ ».
  final bool exact;
}
