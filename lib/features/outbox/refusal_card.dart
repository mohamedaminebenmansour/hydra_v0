import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/capture/ports.dart';
import '../../core/capture/providers.dart';
import '../../core/entries/entry.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// Why the office refused: a picture, words in the language of the person, and
/// the voice of the office. What to do next, never a blame.
class RefusalCard extends StatelessWidget {
  const RefusalCard({required this.entry, super.key});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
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
        if (entry.answer.hasVoice) _OfficeVoice(entryId: entry.draft.id),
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

/// One touch to listen, one to stop.
class _OfficeVoice extends ConsumerStatefulWidget {
  const _OfficeVoice({required this.entryId});

  final String entryId;

  @override
  ConsumerState<_OfficeVoice> createState() => _OfficeVoiceState();
}

class _OfficeVoiceState extends ConsumerState<_OfficeVoice> {
  // Kept: the page may close while the voice plays.
  late final SpeakerPort _speaker = ref.read(speakerProvider);
  bool _plays = false;

  @override
  void dispose() {
    if (_plays) unawaited(_speaker.stop());
    super.dispose();
  }

  Future<void> _listen() async {
    if (_plays) return _speaker.stop();
    final words = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _plays = true);
    final path = await ref
        .read(syncProvider.notifier)
        .officeVoice(widget.entryId);
    if (path == null) {
      messenger.showSnackBar(SnackBar(content: Text(words.officeVoiceLater)));
    } else if (mounted) {
      await _speaker.play(path);
    }
    if (mounted) setState(() => _plays = false);
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return PicTile(
      pic: _plays ? Pic.stop : Pic.listen,
      picColor: _plays ? Hy.bad : Hy.brand,
      label: _plays ? words.officeVoiceStop : words.officeVoice,
      onTap: _listen,
    );
  }
}
