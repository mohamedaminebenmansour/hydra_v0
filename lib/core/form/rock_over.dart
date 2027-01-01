import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models/places_answer.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../l10n/app_localizations.dart';
import '../ui/pic_choice.dart';
import '../ui/pictures.dart';
import '../ui/status.dart';
import '../ui/tokens.dart';
import 'entry_form.dart';

/// The pipe goes over a rock that nobody measured (T400): one picture says why.
/// The site is never stopped: « Envoyer » works without an answer.
class RockOver extends ConsumerWidget {
  const RockOver({
    required this.site,
    required this.line,
    required this.place,
    super.key,
  });

  final SitePlaces site;
  final WorkLine line;
  final EntryPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (from, to) = (place.fromPk, place.toPk);
    final hides = line.step(place.step)?.hidesRock ?? false;
    final metres = hides && from != null && to != null
        ? site.rockUnder(line.id, from, to).round()
        : 0;
    if (metres < 1) return const SizedBox.shrink();
    final words = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        NoticeBar(
          text: words.rockOver(words.placeMetres(metres)),
          tone: StatusTone.wait,
        ),
        PicChoice<String?>(
          choices: {
            'NO_WAIT': PicWord(Pic.clock, words.rockNoWait),
            'CLIENT_SAW': PicWord(Pic.listen, words.rockClientSaw),
            'OFFICE_KNOWS': PicWord(Pic.office, words.rockOfficeKnows),
          },
          value: place.why,
          onChanged: (why) => ref
              .read(entryFormProvider(EntryKind.work).notifier)
              .change((d) => d.copyWith(place: () => place.because(why))),
        ),
      ],
    );
  }
}
