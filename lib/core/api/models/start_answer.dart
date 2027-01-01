import 'package:flutter/foundation.dart';

import 'speaker.dart';
import 'sub_proposal.dart';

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
    this.trades = const [],
    this.tradeLooks = const {},
    this.machines,
    this.news = const NewsHours(),
    this.things,
    this.manages = false,
  });

  factory StartAnswer.fromJson(Map<String, dynamic> json) => StartAnswer(
    personId: json['personId'] as String,
    personName: json['personName'] as String,
    rights: {...(json['rights'] as List).cast<String>()},
    sites: [
      for (final s in json['sites'] as List)
        Site.fromJson(s as Map<String, dynamic>),
    ],
    trades: [...(json['trades'] as List? ?? const []).cast<String>()],
    tradeLooks: {
      for (final t in json['tradeLooks'] as List? ?? const [])
        (t as Map<String, dynamic>)['name'] as String: TradeLook.fromJson(t),
    },
    machines: (json['machines'] as List?)?.cast<String>(),
    problems: [
      for (final p in json['problems'] as List)
        ProblemKind(
          code: (p as Map<String, dynamic>)['code'] as String,
          label: p['label'] as String,
        ),
    ],
    setting: CompanySetting.fromJson(json['setting'] as Map<String, dynamic>),
    // A server of before does not say it: the usual hours.
    news: json.containsKey('news')
        ? NewsHours.of(json['news'])
        : const NewsHours(),
    things: json['things'] == null
        ? null
        : [
            for (final t in json['things'] as List)
              Thing.fromJson(t as Map<String, dynamic>),
          ],
    manages: json['manages'] as bool? ?? false,
  );

  final String personId;

  /// « Gestion » is for this person; a server of before never says it.
  final bool manages;
  final String personName;
  final Set<String> rights;
  final List<Site> sites;

  /// The trades of the company, for « Équipe ».
  final List<String> trades;

  /// How to show a trade, by its French name. Empty with an older server.
  final Map<String, TradeLook> tradeLooks;

  /// The machines of the company, for « Équipe ». Null: an older server, which
  /// would lose what is said of a machine.
  final List<String>? machines;
  final List<ProblemKind> problems;
  final CompanySetting setting;

  /// The materials of the company, for « Matériel ». Null: a server of before,
  /// which would lose a request (T371).
  final List<Thing>? things;

  /// Null: the company wants no notification.
  final NewsHours? news;

  Site? site(String? id) => sites.where((s) => s.id == id).firstOrNull;
}

/// A material of the company: never a price, never what is left of it.
@immutable
class Thing {
  const Thing({required this.id, required this.name, this.unit, this.picture});

  factory Thing.fromJson(Map<String, dynamic> json) => Thing(
    id: json['id'] as String,
    name: json['name'] as String,
    unit: json['unit'] as String?,
    picture: json['picture'] as String?,
  );

  final String id;
  final String name;
  final String? unit;
  final String? picture;
}

/// A trade for people who do not read, or do not read French.
@immutable
class TradeLook {
  const TradeLook({this.picture, this.arabic, this.english});

  factory TradeLook.fromJson(Map<String, dynamic> json) => TradeLook(
    picture: json['picture'] as String?,
    arabic: json['ar'] as String?,
    english: json['en'] as String?,
  );

  final String? picture;

  /// Null when neither HYDRA nor the company has a word.
  final String? arabic;
  final String? english;
}

@immutable
class Site {
  const Site({
    required this.id,
    required this.name,
    required this.articles,
    this.team = const [],
    this.speakers = const [],
    this.companies = const [],
    this.machines = const [],
    this.usual = const [],
    this.awaited = const [],
    this.proposals = const [],
  });

  factory Site.fromJson(Map<String, dynamic> json) => Site(
    id: json['id'] as String,
    name: json['name'] as String,
    articles: [
      for (final a in json['articles'] as List)
        Article.fromJson(a as Map<String, dynamic>),
    ],
    team: [
      for (final l in json['team'] as List? ?? const [])
        LastTeam.fromJson(l as Map<String, dynamic>),
    ],
    speakers: [
      for (final s in json['speakers'] as List? ?? const [])
        Speaker.fromJson(s as Map<String, dynamic>),
    ],
    companies: [
      for (final c in json['companies'] as List? ?? const [])
        Company.fromJson(c as Map<String, dynamic>),
    ],
    machines: [
      for (final m in json['machines'] as List? ?? const [])
        LastMachine.fromJson(m as Map<String, dynamic>),
    ],
    usual: [...(json['usual'] as List? ?? const []).cast<String>()],
    awaited: [
      for (final o in json['awaited'] as List? ?? const [])
        Awaited.fromJson(o as Map<String, dynamic>),
    ],
    proposals: [
      for (final p in json['proposals'] as List? ?? const [])
        SubProposal.fromJson(p as Map<String, dynamic>),
    ],
  );

  final String id;
  final String name;
  final List<Article> articles;

  /// The people of the last sheet of the day.
  final List<LastTeam> team;

  /// Who may have said a voice shared from this phone. Empty with an older
  /// server: a name is typed.
  final List<Speaker> speakers;

  /// The subcontractors of this site. Empty with an older server.
  final List<Company> companies;

  /// The machines of the last sheet of the day.
  final List<LastMachine> machines;

  /// The materials asked or taken here most often, by id.
  final List<String> usual;

  /// The orders this site still waits for, the first awaited first (T372).
  final List<Awaited> awaited;

  /// What his subcontractors say, to confirm (T384).
  final List<SubProposal> proposals;

  /// The name of the subcontractor of this contract.
  String? companyName(String? contractId) {
    if (contractId == null) return null;
    final now = companies.where((c) => c.contractId == contractId).firstOrNull;
    final last = team.where((l) => l.contractId == contractId).firstOrNull;
    return now?.name ?? last?.company;
  }

  Article? article(String? id) => articles.where((a) => a.id == id).firstOrNull;
}

/// An order on its way: what is left to come, never a price.
@immutable
class Awaited {
  const Awaited({required this.id, required this.name, required this.lines});

  factory Awaited.fromJson(Map<String, dynamic> json) => Awaited(
    id: json['id'] as String,
    name: [
      json['supplier'] as String?,
      json['label'] as String?,
    ].nonNulls.join(' · '),
    lines: [
      for (final l in json['lines'] as List? ?? const [])
        AwaitedLine(
          item: (l as Map<String, dynamic>)['item'] as String,
          left: l['left'] as num,
          unit: l['unit'] as String?,
        ),
    ],
  );

  final String id;

  /// Who brings it, and the number of the order.
  final String name;
  final List<AwaitedLine> lines;
}

@immutable
class AwaitedLine {
  const AwaitedLine({required this.item, required this.left, this.unit});

  final String item;
  final num left;
  final String? unit;
}

/// A subcontractor of the site, with what he already had here (T354).
@immutable
class Company {
  const Company({
    required this.contractId,
    required this.name,
    this.trades = const [],
    this.machines = const [],
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    contractId: json['contractId'] as String,
    name: json['company'] as String,
    trades: [...(json['trades'] as List? ?? const []).cast<String>()],
    machines: [...(json['machines'] as List? ?? const []).cast<String>()],
  );

  final String contractId;
  final String name;
  final List<String> trades;
  final List<String> machines;
}

/// A machine of the last sheet of the day (T355).
@immutable
class LastMachine {
  const LastMachine({required this.name, this.count = 1, this.contractId});

  factory LastMachine.fromJson(Map<String, dynamic> json) => LastMachine(
    name: json['name'] as String,
    count: json['count'] as num? ?? 1,
    contractId: json['contractId'] as String?,
  );

  final String name;
  final num count;

  /// The subcontractor of this machine. Null: ours.
  final String? contractId;
}

@immutable
class LastTeam {
  const LastTeam({
    required this.trade,
    required this.count,
    required this.hours,
    this.contractId,
    this.company,
  });

  factory LastTeam.fromJson(Map<String, dynamic> json) => LastTeam(
    trade: json['trade'] as String,
    count: json['count'] as num,
    hours: json['hours'] as num,
    contractId: json['contractId'] as String?,
    company: json['company'] as String?,
  );

  final String trade;
  final num count;
  final num hours;

  /// The subcontractor of these people. Null: ours.
  final String? contractId;
  final String? company;
}

@immutable
class Article {
  const Article({
    required this.id,
    required this.label,
    required this.lot,
    this.unit,
    this.picture,
  });

  factory Article.fromJson(Map<String, dynamic> json) => Article(
    id: json['id'] as String,
    label: json['label'] as String,
    lot: json['lot'] as String? ?? '',
    unit: json['unit'] as String?,
    picture: json['picture'] as String?,
  );

  final String id;
  final String label;
  final String lot;
  final String? unit;

  /// The picture of this work, chosen by the server.
  final String? picture;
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

/// When the phone may say « le bureau a répondu » (T184), in minutes of the
/// day.
@immutable
class NewsHours {
  const NewsHours({this.from = 7 * 60, this.to = 19 * 60, this.sunday = false});

  static NewsHours? of(Object? json) => json is! Map<String, dynamic>
      ? null
      : NewsHours(
          from: _minutes(json['from'], 7 * 60),
          to: _minutes(json['to'], 19 * 60),
          sunday: json['sunday'] as bool? ?? false,
        );

  /// « 07:30 ». A company that ends before it begins cannot exist: the server
  /// refuses it.
  static int _minutes(Object? hour, int usual) {
    final parts = '$hour'.split(':').map(int.tryParse).toList();
    return parts.length < 2 || parts[0] == null || parts[1] == null
        ? usual
        : parts[0]! * 60 + parts[1]!;
  }

  final int from;
  final int to;
  final bool sunday;
}
