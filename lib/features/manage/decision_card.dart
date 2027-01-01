import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/manage_answer.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'decision_facts.dart';
import 'manage_controller.dart';
import 'manage_words.dart';

/// One thing to decide. « Accepter » then « Oui », or « Refuser » then a
/// reason: two touches, never one (GT5).
class DecisionCard extends ConsumerStatefulWidget {
  DecisionCard.step(ManageStep this.step)
    : work = null,
      super(key: Key(step.id));
  DecisionCard.work(ManageWork this.work)
    : step = null,
      super(key: Key(work.id));

  final ManageStep? step;
  final ManageWork? work;

  @override
  ConsumerState<DecisionCard> createState() => _DecisionCardState();
}

class _DecisionCardState extends ConsumerState<DecisionCard> {
  bool _busy = false;

  /// Why it cannot be accepted here; null when it can.
  String? _missing(L10n words) {
    if (widget.step case final step?) {
      return step.canApprove ? null : words.manageNeedsPaper;
    }
    final why = widget.work!.why;
    return why == null ? null : words.needs(why);
  }

  ManageDecision _decision({required bool yes, String? code}) {
    if (widget.step case final step?) {
      return ManageDecision.step(step.id, step.seal, yes: yes, code: code);
    }
    final work = widget.work!;
    return ManageDecision.work(work.id, work.seal, yes: yes, code: code);
  }

  Future<void> _accept() async {
    final words = L10n.of(context);
    final sure = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.all(Hy.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Hy.s3,
          children: [
            _facts(short: true),
            MainButton(
              label: words.manageYes,
              icon: Icons.check,
              sends: true,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
    if (sure ?? false) await _send(_decision(yes: true));
  }

  Future<void> _refuse() async {
    final words = L10n.of(context);
    final code = await pickOne<String>(
      context,
      title: words.manageWhy,
      searchLabel: words.manageWhy,
      choices: words.reasons(work: widget.work != null),
    );
    if (code != null) await _send(_decision(yes: false, code: code));
  }

  Future<void> _send(ManageDecision decision) async {
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    final words = L10n.of(context);
    final told = ScaffoldMessenger.of(context);
    final result = await ref
        .read(manageControllerProvider.notifier)
        .decide(decision);
    // The card may be gone with the decision: the sentence stays.
    final said = result.what == Decided.done && !decision.yes
        ? words.manageRefused
        : words.result(result);
    told.showSnackBar(SnackBar(content: Text(said)));
    if (mounted) setState(() => _busy = false);
  }

  Widget _facts({bool short = false}) => switch (widget.step) {
    final step? => StepFacts(step, short: short),
    null => WorkFacts(widget.work!, short: short),
  };

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final missing = _missing(words);
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s3,
        children: [
          _facts(),
          if (missing != null)
            NoticeBar(
              text: missing,
              tone: StatusTone.wait,
              icon: Icons.desktop_windows_outlined,
            ),
          Row(
            spacing: Hy.s2,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : _refuse,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(Hy.mainButton),
                    foregroundColor: Hy.bad,
                    textStyle: const TextStyle(
                      fontFamily: Hy.font,
                      fontSize: Hy.title,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Hy.radius),
                    ),
                  ),
                  child: Text(words.manageRefuse),
                ),
              ),
              if (missing == null)
                Expanded(
                  child: MainButton(
                    label: words.manageAccept,
                    sends: true,
                    busy: _busy,
                    onPressed: _accept,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
