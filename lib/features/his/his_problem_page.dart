import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/entries/entry_draft.dart';
import '../../core/form/looks.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'his_send.dart';

/// « Un problème » of a subcontractor (T384): its kind, and a few words if he
/// wants. It becomes a problem of the site with the yes of our foreman.
class HisProblemPage extends ConsumerStatefulWidget {
  const HisProblemPage({required this.contractId, super.key});

  final String contractId;

  @override
  ConsumerState<HisProblemPage> createState() => _HisProblemPageState();
}

class _HisProblemPageState extends ConsumerState<HisProblemPage> {
  String? _kind;
  String? _note;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final his = ref.watch(hisAnswerProvider).value;
    final contract = his?.contracts
        .where((c) => c.id == widget.contractId)
        .firstOrNull;
    final kinds = his?.words?.problems ?? const [];
    if (contract?.siteId == null || kinds.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(text: words.hisNoContract, pic: Pic.problem),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: PicTitle(pic: Pic.problem, label: words.hisProblem),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Hy.s4),
        children: [
          Text(
            words.own(contract!.site),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: Hy.s2),
          Text(words.hisDayHelp),
          const SizedBox(height: Hy.s4),
          PicChoice<String?>(
            choices: {for (final k in kinds) k.code: words.problemWord(k)},
            value: _kind,
            onChanged: (code) => setState(() => _kind = code),
          ),
          const SizedBox(height: Hy.s4),
          WordsCard(
            label: words.hisNoteHint,
            value: _note,
            onChanged: (said) => _note = said,
          ),
        ],
      ),
      bottomNavigationBar: HisSendBar(
        help: _kind == null ? words.hisNotSaid : null,
        onSend: () => unawaited(
          sendHis(
            context,
            ref,
            contract,
            (d) => d.copyWith(
              kind: EntryKind.problem,
              category: () => _kind,
              note: () => _note,
            ),
          ),
        ),
      ),
    );
  }
}
