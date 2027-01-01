import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/his_answer.dart';
import '../../core/capture/providers.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_repository.dart';
import '../../core/entries/providers.dart';
import '../../core/entries/sub_facts.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/tokens.dart';

/// Null before the first reading.
final hisAnswerProvider = StreamProvider<HisAnswer?>(
  (ref) => ref.watch(keptAnswersProvider)?.watchHis() ?? Stream.value(null),
);

/// Saves what he says on the phone, then goes back to his home. It leaves like
/// every entry: at once, or when the network is back.
Future<void> sendHis(
  BuildContext context,
  WidgetRef ref,
  HisContract contract,
  EntryDraft Function(EntryDraft draft) fill,
) async {
  final words = L10n.of(context);
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final draft = fill(
    EntryDraft(
      id: EntryRepository.newId(),
      kind: EntryKind.team,
      siteId: contract.siteId!,
      capturedAt: ref.read(clockProvider)(),
      sub: SubFacts.his(contract.id),
    ),
  );
  try {
    await ref.read(entryRepositoryProvider).save(draft);
  } on Exception {
    final full = await ref.read(fileStoreProvider).isFull();
    messenger.showSnackBar(
      SnackBar(content: Text(full ? words.phoneFull : words.notSaved)),
    );
    return;
  }
  ref.read(syncProvider.notifier).afterSave();
  unawaited(HapticFeedback.mediumImpact());
  router.go('/his');
  messenger.showSnackBar(SnackBar(content: Text(words.saved)));
}

/// « Envoyer », and what is missing above it.
class HisSendBar extends StatelessWidget {
  const HisSendBar({required this.help, required this.onSend, super.key});

  /// Null: it can be sent.
  final String? help;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(Hy.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Hy.s2,
        children: [
          if (help case final said?) Text(said, textAlign: TextAlign.center),
          MainButton(
            label: L10n.of(context).send,
            sends: true,
            onPressed: help == null ? onSend : null,
          ),
        ],
      ),
    ),
  );
}
