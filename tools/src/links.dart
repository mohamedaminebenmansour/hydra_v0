import 'dart:convert';

/// Two groups of files that change together (`tools/links.json`).
class Link {
  Link({
    required this.id,
    required this.isMust,
    required this.when,
    required this.also,
    required this.why,
  });

  factory Link.fromJson(Map<String, dynamic> json) => Link(
    id: json['id'] as String,
    isMust: json['level'] == 'MUST',
    when: _patterns(json['when']),
    also: _patterns(json['also']),
    why: json['why'] as String,
  );

  final String id;
  final bool isMust;
  final List<String> when;
  final List<String> also;
  final String why;

  bool concerns(Iterable<String> files) =>
      when.any((pattern) => files.any((file) => fits(pattern, file)));

  /// What was not touched yet.
  List<String> missing(Iterable<String> files) => [
    for (final pattern in also)
      if (!files.any((file) => fits(pattern, file))) pattern,
  ];

  static List<String> _patterns(dynamic json) => (json as List).cast<String>();
}

List<Link> readLinks(String json) => [
  for (final link in (jsonDecode(json) as Map<String, dynamic>)['links'])
    Link.fromJson(link as Map<String, dynamic>),
];

/// `*` stays in a folder, `**` crosses folders.
bool fits(String pattern, String path) {
  final expression = RegExp.escape(
    pattern,
  ).replaceAll(r'\*\*', '.*').replaceAll(r'\*', '[^/]*');
  return RegExp('^$expression\$').hasMatch(path);
}

/// Links a commit message answers: « Not concerned (table): only a comment ».
Set<String> excused(String messages) => {
  for (final match in RegExp(
    r'^Not concerned \(([\w-]+)\): *\S.*$',
    multiLine: true,
  ).allMatches(messages))
    match.group(1)!,
};

/// The MUST links that this change forgets.
List<Link> forgotten(
  List<Link> links,
  Iterable<String> files, {
  Set<String> excuses = const {},
}) => [
  for (final link in links)
    if (link.isMust &&
        link.concerns(files) &&
        link.missing(files).isNotEmpty &&
        !excuses.contains(link.id))
      link,
];
