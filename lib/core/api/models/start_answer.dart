import 'package:flutter/foundation.dart';

/// `GET /api/mobile/start`: what the app needs to work without internet.
@immutable
class StartAnswer {
  const StartAnswer({
    required this.personId,
    required this.personName,
    required this.rights,
    required this.sites,
    required this.problems,
    required this.setting,
  });

  factory StartAnswer.fromJson(Map<String, dynamic> json) => StartAnswer(
    personId: json['personId'] as String,
    personName: json['personName'] as String,
    rights: {...(json['rights'] as List).cast<String>()},
    sites: [
      for (final s in json['sites'] as List)
        Site.fromJson(s as Map<String, dynamic>),
    ],
    problems: [
      for (final p in json['problems'] as List)
        ProblemKind(
          code: (p as Map<String, dynamic>)['code'] as String,
          label: p['label'] as String,
        ),
    ],
    setting: CompanySetting.fromJson(json['setting'] as Map<String, dynamic>),
  );

  final String personId;
  final String personName;
  final Set<String> rights;
  final List<Site> sites;
  final List<ProblemKind> problems;
  final CompanySetting setting;

  Site? site(String? id) => sites.where((s) => s.id == id).firstOrNull;
}

@immutable
class Site {
  const Site({required this.id, required this.name, required this.articles});

  factory Site.fromJson(Map<String, dynamic> json) => Site(
    id: json['id'] as String,
    name: json['name'] as String,
    articles: [
      for (final a in json['articles'] as List)
        Article.fromJson(a as Map<String, dynamic>),
    ],
  );

  final String id;
  final String name;
  final List<Article> articles;

  Article? article(String? id) => articles.where((a) => a.id == id).firstOrNull;
}

@immutable
class Article {
  const Article({
    required this.id,
    required this.label,
    required this.lot,
    this.unit,
  });

  factory Article.fromJson(Map<String, dynamic> json) => Article(
    id: json['id'] as String,
    label: json['label'] as String,
    lot: json['lot'] as String? ?? '',
    unit: json['unit'] as String?,
  );

  final String id;
  final String label;
  final String lot;
  final String? unit;
}

@immutable
class ProblemKind {
  const ProblemKind({required this.code, required this.label});

  final String code;
  final String label;
}

/// What the company chose. The defaults serve until the first contact (A9).
@immutable
class CompanySetting {
  const CompanySetting({
    this.voiceSeconds = 60,
    this.photosOnWifi = false,
    this.reminderHour = 18,
  });

  factory CompanySetting.fromJson(Map<String, dynamic> json) => CompanySetting(
    voiceSeconds: json['voiceSeconds'] as int? ?? 60,
    photosOnWifi: json['photosOnWifi'] as bool? ?? false,
    reminderHour: json['reminderHour'] as int?,
  );

  final int voiceSeconds;
  final bool photosOnWifi;

  /// Hour of « some entries have not left ». Null: the company wants none.
  final int? reminderHour;
}
