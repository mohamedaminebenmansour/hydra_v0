import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/manage_warning.dart';
import '../../core/api/models/start_answer.dart';
import '../../core/capture/providers.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_repository.dart';
import '../../core/entries/need_facts.dart';
import '../../core/entries/providers.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';
import 'manage_controller.dart';

/// One warning (T385): what, where, why, and one press to what settles it.
class WarningCard extends ConsumerWidget {
  const WarningCard(this.warning, {super.key});

  final ManageWarning warning;

  /// The site, when this person may write on it from this phone.
  Site? _site(StartAnswer? start) =>
      start == null || !start.rights.contains('FIELD_CREATE')
      ? null
      : start.sites.where((s) => s.id == warning.projectId).firstOrNull;

  Future<void> _ask(BuildContext context, WidgetRef ref, Site site) async {
    final router = GoRouter.of(context);
    final entries = ref.read(entryRepositoryProvider);
    ref.read(siteProvider.notifier).choose(site);
    // A request already begun is never replaced.
    if (await entries.readDraft(EntryKind.need) == null) {
      await entries.saveDraft(
        EntryDraft(
          id: EntryRepository.newId(),
          kind: EntryKind.need,
          siteId: site.id,
          capturedAt: ref.read(clockProvider)(),
          unit: warning.unit,
          need: NeedFacts(
            kind: NeedKind.material,
            itemId: warning.subjectId,
            words: warning.what,
          ),
        ),
      );
    }
    unawaited(router.push('/need'));
  }

  Future<void> _useless(BuildContext context, WidgetRef ref) async {
    final words = L10n.of(context);
    final told = ScaffoldMessenger.of(context);
    final controller = ref.read(manageControllerProvider.notifier);
    final done = await controller.say(warning);
    told.showSnackBar(
      SnackBar(
        content: Text(done ? words.warnAside : words.warnNotSaid),
        persist: false,
        action: done
            ? SnackBarAction(
                label: words.undo,
                onPressed: () => unawaited(controller.say(warning, back: true)),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final start = ref.watch(startProvider).value;
    final site = _site(start);
    final what = words.own(warning.what);
    final (pic, title, why) = switch (warning.kind) {
      'STOCK_LOW' => (Pic.need, words.warnStock(what), _stock(words)),
      'FUEL_GAP' => (
        Pic.driver,
        words.warnFuel(what),
        words.warnFuelWhy(
          words.number(warning.litres ?? 0),
          words.number(warning.expected ?? 0),
        ),
      ),
      'MACHINE_SILENT' => (
        Pic.digger,
        words.warnMachine(what),
        words.warnMachineWhy(warning.days ?? 0),
      ),
      _ => (Pic.problem, what, words.own(warning.reason)),
    };
    final open = site == null
        ? null
        : switch (warning.kind) {
            'STOCK_LOW' when start?.things != null => (
              words.warnAsk,
              () => unawaited(_ask(context, ref, site)),
            ),
            'MACHINE_SILENT' => (
              words.warnTeam,
              () {
                ref.read(siteProvider.notifier).choose(site);
                unawaited(context.push('/team'));
              },
            ),
            _ => null,
          };
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s2,
        children: [
          Row(
            spacing: Hy.s3,
            children: [
              Picture(pic, size: Hy.bigIcon),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    Text(words.own(warning.site), style: text.bodySmall),
                    Text(why),
                    if (warning.kind == 'FUEL_GAP') Text(words.warnFuelWhere),
                  ],
                ),
              ),
            ],
          ),
          if (open case (final label, final press))
            MainButton(label: label, onPressed: press),
          TextButton(
            onPressed: () => unawaited(_useless(context, ref)),
            child: Text(words.warnUseless),
          ),
        ],
      ),
    );
  }

  String _stock(L10n words) {
    String much(num? n) =>
        '${words.number(n ?? 0)} ${words.own(warning.unit ?? '')}'.trim();
    return words.warnStockWhy(much(warning.left), much(warning.perDay));
  }
}
