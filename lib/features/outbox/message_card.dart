import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_state.dart';
import '../../core/entries/office_message.dart';
import '../../core/entries/providers.dart';
import '../../core/form/voice_play.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// What the office did with a message: a question to answer, what it became,
/// its answer. Never an amount.
class MessageCard extends ConsumerWidget {
  const MessageCard({required this.entry, super.key});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final message = entry.answer.message;
    if (message == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        // While it waits, the state of the card says it.
        if (message.heardBy case final name?
            when entry.state != EntryState.sent)
          Text(words.messageHeardBy(words.own(name))),
        if (message.asked case final asked?)
          _Question(entry: entry, asked: asked),
        for (final b in message.became)
          Row(
            spacing: Hy.s3,
            children: [
              Picture(b.isProblem ? Pic.problem : Pic.delivery, size: Hy.icon),
              Expanded(child: Text(words.own(b.title))),
              StatusChip(
                label: b.isDone
                    ? words.becameDone
                    : b.isRefused
                    ? words.becameRefused
                    : words.becameWaiting,
                tone: b.isDone
                    ? StatusTone.ok
                    : b.isRefused
                    ? StatusTone.bad
                    : StatusTone.wait,
              ),
            ],
          ),
        if (message.answer case final answer?)
          _Office(said: answer, label: words.officeVoice),
      ],
    );
  }
}

/// « On vous demande une précision »: heard, then answered by voice. An answer
/// that still waits on the phone is said, so nobody answers twice.
class _Question extends ConsumerWidget {
  const _Question({required this.entry, required this.asked});

  final Entry entry;
  final OfficeSaid asked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final entries = ref.watch(myEntriesProvider).value ?? const <Entry>[];
    final answered = entries.any(
      (e) =>
          e.draft.kind == EntryKind.reply &&
          e.draft.said.repliesTo == entry.draft.id &&
          (asked.at == null || e.draft.capturedAt.isAfter(asked.at!)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(
          words.messageAsked,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        _Office(said: asked, label: words.messageQuestion),
        if (answered)
          Text(words.replySaved)
        else
          MainButton(
            label: words.reply,
            pic: Pic.mic,
            onPressed: () {
              ref.read(askedMessageProvider.notifier).choose(entry.draft.id);
              context.push('/reply');
            },
          ),
      ],
    );
  }
}

class _Office extends ConsumerWidget {
  const _Office({required this.said, required this.label});

  final OfficeSaid said;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Hy.s3,
    children: [
      if (said.words case final text?)
        Text(
          L10n.of(context).own(text),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      if (said.erased) Text(L10n.of(context).soundErased),
      if (said.voice case final voice?)
        VoicePlay(
          label: label,
          path: () => ref.read(syncProvider.notifier).officeVoice(voice),
        ),
    ],
  );
}
