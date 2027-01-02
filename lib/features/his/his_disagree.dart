import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/hydra_api.dart';
import '../../core/api/models/his_work.dart';
import '../../core/entries/entry_repository.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/api/providers.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// What he may contest: a deduction, a payment, an attachement (T431). The
/// reasons are chosen, never typed.
enum HisSide {
  taken('CHARGE'),
  paid('PAYMENT'),
  paper('ATTACHMENT');

  const HisSide(this.code);
  final String code;

  List<String Function(L10n)> get reasons => switch (this) {
    HisSide.taken => [
      (w) => w.hisNoNotTaken,
      (w) => w.hisNoQuantity,
      (w) => w.hisNoPrice,
    ],
    HisSide.paid => [(w) => w.hisNoNotReceived, (w) => w.hisNoAmount],
    HisSide.paper => [(w) => w.hisNoWorkMissing, (w) => w.hisNoPrice],
  };
}

/// Under one line of his account: « Je ne suis pas d'accord », or what he said
/// and what the office answered.
class HisDisagree extends ConsumerStatefulWidget {
  const HisDisagree({
    required this.contractId,
    required this.side,
    required this.lineId,
    required this.said,
    this.counted = true,
    super.key,
  });

  final String contractId;
  final HisSide side;
  final String lineId;
  final HisNo? said;
  final bool counted;

  @override
  ConsumerState<HisDisagree> createState() => _HisDisagreeState();
}

class _HisDisagreeState extends ConsumerState<HisDisagree> {
  /// Pressed again after a bad network, the same « no » keeps its number.
  final _id = EntryRepository.newId();
  bool _busy = false;

  Future<void> _say() async {
    final words = L10n.of(context);
    final told = ScaffoldMessenger.of(context);
    final reason = await pickOne<String Function(L10n)>(
      context,
      title: words.hisNoWhy,
      searchLabel: words.hisNoWhy,
      choices: [for (final one in widget.side.reasons) Choice(one, one(words))],
    );
    final token = ref.read(sessionProvider)?.token;
    if (reason == null || token == null || !mounted) return;
    setState(() => _busy = true);
    String said;
    try {
      await ref
          .read(hydraApiProvider)
          .sayNo(
            token,
            contractId: widget.contractId,
            id: _id,
            kind: widget.side.code,
            lineId: widget.lineId,
            // The office reads French, whatever the language of the phone.
            reason: reason(lookupL10n(const Locale('fr'))),
          );
      said = words.hisNoSent;
      await ref.read(syncProvider.notifier).now(byPerson: true);
    } on HydraUnreachable {
      said = words.offlineSignIn;
    } on HydraRefusal catch (no) {
      if (no.mustSignIn) await ref.read(sessionProvider.notifier).end();
      said = no.message ?? words.hisWrong;
    }
    told.showSnackBar(SnackBar(content: Text(said)));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final said = widget.said;
    if (said == null) {
      return TextButton(
        onPressed: _busy ? null : _say,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: EdgeInsets.zero,
          alignment: AlignmentDirectional.centerStart,
        ),
        child: Text(words.hisDisagree),
      );
    }
    final answer = words.own(said.answer ?? '');
    return Padding(
      padding: const EdgeInsets.only(top: Hy.s1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Hy.s1,
        children: [
          switch (said.state) {
            'KEPT' => NoticeBar(
              tone: StatusTone.bad,
              text: words.hisKept(answer),
            ),
            'CORRECTED' => NoticeBar(
              tone: StatusTone.ok,
              text: words.hisRight(answer),
            ),
            _ => NoticeBar(
              tone: StatusTone.wait,
              text: words.hisContested(words.own(said.reason)),
            ),
          },
          if (said.state == 'OPEN' && !widget.counted)
            Text(words.hisNotCounted),
        ],
      ),
    );
  }
}
