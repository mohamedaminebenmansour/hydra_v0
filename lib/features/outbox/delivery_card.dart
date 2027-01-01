import 'package:material_ui/material_ui.dart';

import '../../core/entries/delivery_answer.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/languages.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';

/// « Il manque », « Abîmé » (T391): a named person has it, then the answer.
class DeliveryCard extends StatelessWidget {
  const DeliveryCard({required this.answer, super.key});

  final DeliveryAnswer answer;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final who = switch (answer.who) {
      final name? => words.arrivedWith(words.own(name)),
      null => words.arrivedWithOffice,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Row(
          spacing: Hy.s3,
          children: [
            const Picture(Pic.problem, size: Hy.icon),
            Expanded(child: Text(who)),
            StatusChip(
              label: answer.solved ? words.becameDone : words.becameWaiting,
              tone: answer.solved ? StatusTone.ok : StatusTone.wait,
            ),
          ],
        ),
        if (answer.said case final said?)
          Text(words.own(said), style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
