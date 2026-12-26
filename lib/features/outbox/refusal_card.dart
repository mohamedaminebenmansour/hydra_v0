import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry.dart';
import '../../core/form/voice_play.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Why the office refused: a picture, words in the language of the person, and
/// the voice of the office. What to do next, never a blame.
class RefusalCard extends ConsumerWidget {
  const RefusalCard({required this.entry, super.key});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final said = _said(words, entry.answer.reasonCode);
    // A reason that this version does not know keeps the words of the office.
    final note = said == null ? entry.reason : entry.answer.reasonNote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        if (said != null)
          Row(
            spacing: Hy.s3,
            children: [
              Picture(said.pic, size: Hy.bigIcon, color: Hy.bad),
              Expanded(
                child: Text(
                  said.word,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        if (note != null) Text(words.own(note)),
        if (entry.answer.voiceErased) Text(words.soundErased),
        if (entry.answer.hasVoice)
          VoicePlay(
            label: words.officeVoice,
            path: () =>
                ref.read(syncProvider.notifier).officeVoice(entry.draft.id),
          ),
      ],
    );
  }

  static PicWord? _said(L10n words, String? code) => switch (code) {
    'PHOTO_UNCLEAR' => PicWord(Pic.cam, words.refusePhoto),
    'QUANTITY' => PicWord(Pic.count, words.refuseQuantity),
    'ARTICLE' => PicWord(Pic.work, words.refuseArticle),
    'PAPER_MISSING' => PicWord(Pic.paper, words.refusePaper),
    'WRONG_SITE' => PicWord(Pic.site, words.refuseSite),
    'TICKETS_FIRST' => PicWord(Pic.receipt, words.refuseTickets),
    'AMOUNT' => PicWord(Pic.money, words.refuseAmount),
    'ALREADY_SENT' => PicWord(Pic.sent, words.refuseAlready),
    'CALL' => PicWord(Pic.phone, words.refuseCall),
    _ => null,
  };
}
