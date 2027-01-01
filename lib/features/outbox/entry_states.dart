import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_state.dart';
import '../../core/entries/providers.dart';
import '../../core/form/entry_action.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// Where an entry is, in one word: on the phone, at the office, answered.
class EntryStates extends StatelessWidget {
  const EntryStates({required this.entry, super.key});

  final Entry entry;

  /// Where the money that was asked is.
  String? _step(L10n words) => switch (entry.answer.step) {
    'DRAFT' => words.moneyGranted,
    'IN_TRANSIT' => words.moneyComing,
    'POSTED' => words.moneyGot,
    'VOID' => words.moneyCancelled,
    EntryState.noted => words.stateNoted,
    // A request: in French the office also says who has it.
    'DECIDE' => _office(words) ?? words.needDecide,
    'SERVE' => _office(words) ?? words.needServe,
    'ORDER_VISA' => _office(words) ?? words.needVisa,
    'ORDERED' => _office(words) ?? words.needOrdered,
    'DONE' => _office(words) ?? words.needDone,
    _ => null,
  };

  /// The words of the office are French; its codes are said in any language.
  String? _office(L10n words) =>
      words.localeName == 'fr' ? entry.stateLabel : null;

  /// A message is not accepted or refused: it is heard, then something is made
  /// of it.
  String? _message(L10n words) {
    if (entry.draft.kind == EntryKind.day) {
      return entry.state == EntryState.accepted ? words.dayClosed : null;
    }
    if (entry.draft.kind == EntryKind.proposal) {
      final yes = entry.draft.sub?.accepted ?? false;
      return entry.state != EntryState.accepted
          ? null
          : yes
          ? words.subYesSaid
          : words.subNoSaid;
    }
    if (entry.draft.kind == EntryKind.reply) {
      return entry.state == EntryState.accepted ? words.replyGone : null;
    }
    final message = entry.answer.message;
    if (message == null ||
        (entry.state == EntryState.sent &&
            !message.heard &&
            message.asked == null)) {
      return entry.state == EntryState.sent && entry.draft.kind.isMessage
          ? words.messageSent
          : null;
    }
    return switch (entry.state) {
      EntryState.accepted => words.messageDone,
      EntryState.refused => words.messageClosed,
      EntryState.sent when message.asked != null => words.messageAsked,
      EntryState.sent => switch (message.heardBy) {
        final name? => words.messageHeardBy(words.own(name)),
        null => words.messageHeard,
      },
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final fromOffice = _message(words) ?? _step(words) ?? _office(words);
    final (label, tone, icon) = switch (entry.state) {
      EntryState.saved => (
        words.stateSaved,
        StatusTone.wait,
        Icons.phone_android,
      ),
      EntryState.sent => (fromOffice ?? words.stateSent, StatusTone.wait, null),
      EntryState.accepted => (
        fromOffice ?? words.stateAccepted,
        StatusTone.ok,
        null,
      ),
      EntryState.refused => (
        _message(words) ?? words.stateRefused,
        StatusTone.bad,
        null,
      ),
      EntryState.stopped => (
        words.stateStopped,
        StatusTone.bad,
        Icons.error_outline,
      ),
    };
    final waiting = entry.state == EntryState.saved ? 0 : entry.filesWaiting;
    return Wrap(
      spacing: Hy.s2,
      runSpacing: Hy.s1,
      children: [
        StatusChip(label: label, tone: tone, icon: icon),
        if (waiting > 0)
          StatusChip(
            label: words.filesWaiting(waiting),
            tone: StatusTone.wait,
            icon: Icons.photo_outlined,
          ),
        if (entry.hasStuckFile)
          StatusChip(label: words.filesStuck, tone: StatusTone.bad),
      ],
    );
  }
}

/// What the person can still do with it: correct it, or send its files again.
class EntryButtons extends ConsumerWidget {
  const EntryButtons({required this.entry, required this.action, super.key});

  final Entry entry;
  final EntryAction? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final action = this.action;
    // A message closed by the office is said again, not corrected.
    final canCorrect =
        (entry.state == EntryState.refused && !entry.draft.kind.isMessage) ||
        entry.state == EntryState.stopped;
    if (canCorrect && action != null) {
      return _button(words.correct, Icons.edit, () async {
        final router = GoRouter.of(context);
        await ref.read(entryRepositoryProvider).beginCorrection(entry);
        await router.push(action.path);
      });
    }
    if (entry.hasStuckFile) {
      return _button(words.retry, Icons.refresh, () async {
        await ref.read(outboxProvider).retryFiles(entry.draft.id);
        await ref.read(syncProvider.notifier).now(byPerson: true);
      });
    }
    return const SizedBox.shrink();
  }

  Widget _button(String label, IconData icon, VoidCallback onPressed) =>
      FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(Hy.touch, Hy.touch),
          textStyle: const TextStyle(
            fontFamily: Hy.font,
            fontSize: Hy.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: Icon(icon),
        label: Text(label),
      );
}
