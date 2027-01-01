import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models/places_answer.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../l10n/app_localizations.dart';
import '../l10n/languages.dart';
import '../ui/cards.dart';
import '../ui/pic_choice.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';
import 'entry_form.dart';
import 'place_choice.dart';
import 'place_here.dart';
import 'rock_field.dart';

/// Where the person stands (T370). One line and a known step: the place is
/// proposed and « Envoyer » says it. Two lines: the phone asks.
class HereCard extends ConsumerWidget {
  const HereCard({required this.site, super.key});

  final SitePlaces site;

  static const _form = EntryKind.work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final form = ref.watch(entryFormProvider(_form)).requireValue;
    final at = form.draft.position;
    // « Le rocher finit ici » was touched: that place comes first.
    if (ref.watch(rockToEndProvider) != null) return const SizedBox.shrink();
    if (at == null || form.draft.place != null || !form.mayProposePlace) {
      return const SizedBox.shrink();
    }
    final near = linesNear(site.lines, at);
    if (near.isEmpty) return const SizedBox.shrink();
    final steps = ref.watch(lastStepsProvider);
    final said = ref.watch(saidHereProvider);
    void take(NearLine n) => ref
        .read(entryFormProvider(_form).notifier)
        .proposePlace(
          upToHere(n, steps, said) ??
              EntryPlace(name: n.line.name, lineId: n.line.id),
        );
    if (near.length > 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s3,
        children: [
          Text(words.hereMany),
          PicChoice<NearLine?>(
            columns: 2,
            choices: {
              for (final n in near)
                n: PicWord(Pic.layPipe, words.own(n.line.name)),
            },
            value: null,
            onChanged: (n) => take(n!),
          ),
        ],
      );
    }
    final only = near.single;
    if (upToHere(only, steps, said) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) take(only);
      });
      return const SizedBox.shrink();
    }
    return PickCard(
      pic: Pic.site,
      label: words.hereOne,
      value: words.own('${only.line.name} · ${placeOn(only.line, only.mark)}'),
      hint: words.choose,
      onTap: () => take(only),
    );
  }
}
