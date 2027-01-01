import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/his_answer.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// One contract: a press opens his work and his money (T383); under it, what
/// he may say of his day (T384).
class HisContractCard extends StatelessWidget {
  const HisContractCard({
    required this.contract,
    required this.hasWork,
    required this.says,
    super.key,
  });

  final HisContract contract;
  final bool hasWork;

  /// False with a server of before, which would lose what he says.
  final bool says;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    void open(String page) => unawaited(context.push('/his/$page'));
    return Column(
      spacing: Hy.s2,
      children: [
        HyCard(
          onTap: hasWork ? () => open('work/${contract.id}') : null,
          child: Row(
            spacing: Hy.s3,
            children: [
              const Picture(Pic.site, size: Hy.bigIcon),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(words.own(contract.site), style: text.titleMedium),
                    if (contract.title case final title?)
                      Text(words.own(title)),
                    Text(words.own(contract.reference), style: text.bodySmall),
                  ],
                ),
              ),
              if (hasWork) const Picture(Pic.money, size: Hy.icon),
            ],
          ),
        ),
        if (says && contract.siteId != null)
          Row(
            spacing: Hy.s3,
            children: [
              for (final (pic, label, page) in [
                (Pic.team, words.hisDay, 'day'),
                (Pic.problem, words.hisProblem, 'problem'),
              ])
                Expanded(
                  child: HyCard(
                    onTap: () => open('$page/${contract.id}'),
                    child: Column(
                      spacing: Hy.s2,
                      children: [
                        Picture(pic, size: Hy.bigIcon),
                        Text(
                          label,
                          style: text.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: Hy.s2),
      ],
    );
  }
}
