import 'package:material_ui/material_ui.dart';

import '../api/models/places_answer.dart';
import '../entries/entry_place.dart';
import '../l10n/app_localizations.dart';
import '../l10n/languages.dart';
import '../ui/cards.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';
import 'place_choice.dart';

/// « À savoir ici »: what is difficult and the problems still open, read again
/// at the place itself, without internet.
class PlaceKnown extends StatelessWidget {
  const PlaceKnown({required this.site, required this.place, super.key});

  final SitePlaces site;
  final EntryPlace place;

  static const _most = 3;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final said = [
      for (final d in knownAt(site.difficult, place))
        (Pic.danger, d.kind, [?d.note, ..._missing(words, d)]),
      for (final p in knownAt(site.problems, place))
        (Pic.problem, words.placeProblem(p.kind), [?p.note]),
    ];
    if (said.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return HyCard(
      color: Hy.waitSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s2,
        children: [
          Text(words.placeKnown, style: text.titleMedium),
          for (final (pic, title, lines) in said.take(_most))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Hy.s3,
              children: [
                Picture(pic, size: Hy.icon, ground: Hy.waitSoft),
                Expanded(
                  child: Text([title, ...lines].map(words.own).join('\n')),
                ),
              ],
            ),
        ],
      ),
    );
  }

  static List<String> _missing(L10n words, KnownThing d) => [
    if (d.missing.isNotEmpty) words.placeMissing(d.missing.join(', ')),
  ];
}
