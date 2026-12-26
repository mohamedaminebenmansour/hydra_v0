import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Dire: a voice that somebody at the office listens to, and turns into a
/// request, a problem or an answer. Alone it changes nothing.
final sayAction = EntryAction(
  kind: EntryKind.message,
  path: '/say',
  pic: Pic.say,
  tone: Tone.team,
  right: 'FIELD_CREATE',
  touches: 3,
  camera: false,
  voice: true,
  main: true,
  // « Mes envois »: « Envoyé », « Écouté par… », then what it became.
  after: '/mine',
  label: (words) => words.say,
  nothingYet: (words) => words.sayNothing,
  fields: const SayFields(EntryKind.message),
);

/// What it is about, when the person wants to say it: one picture. « Danger »
/// goes before the others at the office.
class SayFields extends ConsumerWidget {
  const SayFields(this.kind, {super.key});

  final EntryKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final form = entryFormProvider(kind);
    final draft = ref.watch(form).requireValue.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s3,
      children: [
        Text(words.sayKind),
        PicChoice<String?>(
          choices: {
            'MATERIAL': PicWord(Pic.layPipe, words.sayMaterial),
            'MACHINE': PicWord(Pic.digger, words.sayMachine),
            'PEOPLE': PicWord(Pic.labour, words.sayPeople),
            'PROBLEM': PicWord(Pic.problem, words.problem),
            'DANGER': PicWord.bad(Pic.danger, words.sayDanger),
          },
          value: draft.category,
          // Touched again, it is taken back.
          onChanged: (code) => ref
              .read(form.notifier)
              .change(
                (d) => d.copyWith(
                  category: () => d.category == code ? null : code,
                ),
              ),
        ),
      ],
    );
  }
}
