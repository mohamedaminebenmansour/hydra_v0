import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/places_answer.dart';
import '../../core/form/place_seen.dart';
import '../../core/form/voice_play.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/heard_voices.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// What the owner or the office left on the map for this person. The voices
/// came with the last network, so they play without it.
class LeftPage extends ConsumerWidget {
  const LeftPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final messages = ref.watch(leftForMeProvider);
    return Scaffold(
      appBar: AppBar(
        title: PicTitle(pic: Pic.listen, label: words.leftTitle),
      ),
      body: messages.isEmpty
          ? EmptyState(pic: Pic.listen, text: words.leftNone)
          : ListView(
              padding: const EdgeInsets.all(Hy.s4),
              children: [
                for (final m in messages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Hy.s3),
                    child: _Message(message: m),
                  ),
                const PlaceSeen(),
              ],
            ),
    );
  }
}

class _Message extends ConsumerWidget {
  const _Message({required this.message});

  final LeftMessage message;

  Future<String?> _path(WidgetRef ref) async {
    final heard = ref.read(heardVoicesProvider);
    final sync = ref.read(syncProvider.notifier);
    final path = await sync.officeVoice(message.id);
    if (path != null && !message.heard) unawaited(heard.played(message.id));
    return path;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final unheard = ref.watch(unheardProvider).contains(message.id);
    return HyCard(
      lineColor: unheard ? Hy.wait : Hy.line,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s3,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(words.own(message.from), style: text.titleMedium),
              Text(
                words.dayAndHour(message.at.toLocal()),
                style: text.bodySmall,
              ),
            ],
          ),
          if (message.text case final said?)
            Text(words.own(said), style: text.bodyLarge),
          if (message.erased) Text(words.soundErased),
          if (message.voice) ...[
            VoicePlay(label: words.leftListen, path: () => _path(ref)),
            StatusChip(
              label: unheard ? words.leftNew : words.messageHeard,
              tone: unheard ? StatusTone.wait : StatusTone.ok,
            ),
          ],
        ],
      ),
    );
  }
}
