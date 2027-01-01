import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_state.dart';
import '../../core/entries/providers.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// « Ce que j'ai envoyé »: his last messages and their answer (T384).
class HisSent extends ConsumerWidget {
  const HisSent({super.key});

  static const _shown = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final mine = (ref.watch(myEntriesProvider).value ?? const <Entry>[]).take(
      _shown,
    );
    if (mine.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s2,
      children: [
        const SizedBox(height: Hy.s2),
        Semantics(
          header: true,
          child: Text(words.hisSent, style: text.titleMedium),
        ),
        for (final e in mine) ...[
          Text(_name(words, e.draft)),
          _state(words, e),
        ],
      ],
    );
  }

  static String _name(L10n words, EntryDraft draft) {
    final day = words.dayOnly(draft.capturedAt.toLocal());
    return draft.kind == EntryKind.problem
        ? words.hisSentProblem(day)
        : words.hisSentTeam(day);
  }

  static Widget _state(L10n words, Entry entry) {
    final (tone, said) = switch (entry.state) {
      EntryState.saved => (StatusTone.wait, words.hisStatePhone),
      EntryState.sent => (StatusTone.wait, words.hisStateWaits),
      EntryState.accepted => (StatusTone.ok, words.hisStateYes),
      EntryState.refused => (
        StatusTone.bad,
        words.hisStateNo(_reason(words, entry)),
      ),
      EntryState.stopped => (
        StatusTone.bad,
        words.hisStateStopped(words.own(entry.reason ?? '')),
      ),
    };
    return StatusChip(tone: tone, label: said);
  }

  static String _reason(L10n words, Entry entry) =>
      switch (entry.answer.reasonCode) {
        'COUNT' => words.hisNoCount,
        'ABSENT' => words.hisNoAbsent,
        'KNOWN' => words.hisNoKnown,
        'REPLACED' => words.hisNoReplaced,
        'SILENT' => words.hisNoSilent,
        _ => words.own(entry.reason ?? ''),
      };
}
