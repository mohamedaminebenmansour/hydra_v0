import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/start_answer.dart';
import '../../core/api/models/sub_proposal.dart';
import '../../core/capture/providers.dart';
import '../../core/entries/entry.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_repository.dart';
import '../../core/entries/entry_state.dart';
import '../../core/entries/machine_line.dart';
import '../../core/entries/providers.dart';
import '../../core/entries/sub_facts.dart';
import '../../core/form/looks.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/tokens.dart';

/// What a subcontractor says of his day (T384): one touch and it counts. One
/// at a time, the oldest first.
class SubBar extends ConsumerWidget {
  const SubBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final site = ref.watch(siteProvider);
    final answered = {
      for (final e in ref.watch(myEntriesProvider).value ?? const <Entry>[])
        // Refused by the server: it is asked again.
        if (e.state != EntryState.stopped) ?e.draft.sub?.proposalId,
    };
    final waits = [
      for (final p in site?.proposals ?? const <SubProposal>[])
        if (!answered.contains(p.id)) p,
    ];
    if (waits.isEmpty) return const SizedBox.shrink();
    return _Card(site: site!, proposal: waits.first, more: waits.length - 1);
  }
}

class _Card extends ConsumerWidget {
  const _Card({required this.site, required this.proposal, required this.more});

  final Site site;
  final SubProposal proposal;
  final int more;

  Future<void> _answer(
    BuildContext context,
    WidgetRef ref, {
    required bool yes,
    String? no,
  }) async {
    final words = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final entries = ref.read(entryRepositoryProvider);
    final sync = ref.read(syncProvider.notifier);
    final id = EntryRepository.newId();
    await entries.save(
      EntryDraft(
        id: id,
        kind: EntryKind.proposal,
        siteId: site.id,
        capturedAt: ref.read(clockProvider)(),
        sub: SubFacts.answer(proposal.id, accepted: yes, reason: no),
      ),
    );
    unawaited(HapticFeedback.mediumImpact());
    sync.afterSave();
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(yes ? words.subYesSaid : words.subNoSaid),
          duration: EntryRepository.undoTime,
          persist: false,
          action: SnackBarAction(
            label: words.undo,
            onPressed: () => unawaited(entries.undo(id)),
          ),
        ),
      );
  }

  Future<void> _refuse(BuildContext context, WidgetRef ref) async {
    final words = L10n.of(context);
    // « Annuler » of the answer before would cover the last reason.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final why = await pickOne(
      context,
      title: words.subWhy,
      searchLabel: words.subWhy,
      choices: [
        if (proposal.problem == null) Choice('COUNT', words.subNoCount),
        Choice('ABSENT', words.subNoAbsent),
        Choice('KNOWN', words.subNoKnown),
      ],
    );
    if (why != null && context.mounted) {
      await _answer(context, ref, yes: false, no: why);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final start = ref.watch(startProvider).value;
    final text = Theme.of(context).textTheme;
    return HyCard(
      color: Hy.waitSoft,
      lineColor: Hy.wait,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Hy.s2,
        children: [
          Text(
            words.subSays(
              words.own(proposal.company),
              words.dayOnly(proposal.day),
            ),
            style: text.titleMedium,
          ),
          for (final line in _lines(words, start)) Text(line),
          Row(
            spacing: Hy.s3,
            children: [
              Expanded(
                flex: 2,
                child: MainButton(
                  label: proposal.problem == null
                      ? words.subConfirm
                      : words.subConfirmProblem,
                  onPressed: () => unawaited(_answer(context, ref, yes: true)),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => unawaited(_refuse(context, ref)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(Hy.mainButton),
                    backgroundColor: Hy.surface,
                  ),
                  child: Text(words.subNo),
                ),
              ),
            ],
          ),
          if (more > 0) Text(words.subMore(more), style: text.bodySmall),
        ],
      ),
    );
  }

  List<String> _lines(L10n words, StartAnswer? start) => [
    for (final l in proposal.team)
      words.subTradeLine(
        words.number(l.count),
        words.tradeName(start, l.trade),
        words.number(l.hours),
      ),
    for (final m in proposal.machines)
      words.subMachineLine(words.own(m.name), switch (Idle.ofWord(m.idle)) {
        null => words.machineWorks,
        Idle.breakdown => words.machineBroken,
        Idle.waiting => words.machineWaits,
        Idle.rain => words.machineRain,
      }),
    if (proposal.problem case final kind?) words.own(kind),
    if (proposal.note case final note?) words.own(note),
  ];
}
