import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/api/models/speaker.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/entry_form.dart';
import '../../core/form/voice_play.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/photos.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// A voice of WhatsApp shared into the app. One question only: who spoke.
final sharedAction = EntryAction(
  kind: EntryKind.shared,
  path: '/shared',
  pic: Pic.say,
  tone: Tone.team,
  right: 'FIELD_CREATE',
  touches: 3,
  camera: false,
  position: false,
  onHome: false,
  label: (words) => words.sharedTitle,
  nothingYet: (words) => words.sharedWho,
  fields: const SharedFields(),
);

/// The answer to « On vous demande une précision ».
final replyAction = EntryAction(
  kind: EntryKind.reply,
  path: '/reply',
  pic: Pic.say,
  tone: Tone.team,
  right: 'FIELD_CREATE',
  touches: 3,
  camera: false,
  voice: true,
  position: false,
  onHome: false,
  after: '/mine',
  label: (words) => words.reply,
  nothingYet: (words) => words.sayNothing,
  fields: const SizedBox.shrink(),
);

class SharedFields extends ConsumerWidget {
  const SharedFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final form = entryFormProvider(EntryKind.shared);
    final draft = ref.watch(form).requireValue.draft;
    final site = ref.watch(startProvider).value?.site(draft.siteId);
    final notifier = ref.read(form.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        if (site != null)
          PickCard(
            pic: Pic.site,
            label: words.site,
            value: words.own(site.name),
            hint: words.changeSite,
            onTap: () => _chooseSite(context, ref),
          ),
        for (final voice in draft.voices)
          Stack(
            fit: StackFit.passthrough,
            children: [
              VoicePlay(
                key: ValueKey(voice.id),
                label: words.sharedListen,
                path: () async => voice.path,
              ),
              RemoveButton(
                label: words.voiceRemove,
                onPressed: () => notifier.removeFile(voice.id),
              ),
            ],
          ),
        PickCard(
          pic: Pic.labour,
          label: words.sharedWho,
          value: switch (draft.said.speaker) {
            final s? => words.own(s.label),
            null => null,
          },
          hint: words.choose,
          onTap: () async {
            final who = await pickOne(
              context,
              title: words.sharedWho,
              searchLabel: words.sharedName,
              choices: [
                for (final s in site?.speakers ?? const <Speaker>[])
                  Choice(
                    s,
                    words.own(s.name ?? ''),
                    s.company,
                    s.partyId != null && s.company == null
                        ? Pic.team
                        : Pic.labour,
                  ),
              ],
              create: (typed) =>
                  Choice(Speaker(name: typed), typed, null, Pic.other),
            );
            if (who != null) {
              notifier.change((d) => d.copyWith(said: d.said.by(who)));
            }
          },
        ),
      ],
    );
  }

  /// The people of another chantier are others: who spoke is asked again.
  Future<void> _chooseSite(BuildContext context, WidgetRef ref) async {
    final words = L10n.of(context);
    final chosen = await pickOne(
      context,
      title: words.site,
      searchLabel: words.search,
      choices: [
        for (final s in ref.read(startProvider).value?.sites ?? const [])
          Choice<String>(s.id, words.own(s.name)),
      ],
    );
    if (chosen == null) return;
    ref
        .read(entryFormProvider(EntryKind.shared).notifier)
        .change(
          (d) => d.siteId == chosen
              ? d
              : d.copyWith(siteId: chosen, said: d.said.by(null)),
        );
  }
}
