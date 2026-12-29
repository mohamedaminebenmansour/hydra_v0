import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';

/// « Matériel »: one button of the home page, three pictures (T371). It took
/// the place of « Livraison », which is « C'est arrivé » here.
class MaterialChoicePage extends ConsumerWidget {
  const MaterialChoicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final choices = [
      (Pic.need, words.need, Tone.team, '/need'),
      (Pic.delivery, words.needArrived, Tone.delivery, '/delivery'),
      (Pic.took, words.needTook, Tone.paper, '/took'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: PicTitle(
          pic: Pic.delivery,
          label: words.material,
          tone: Tone.delivery,
        ),
      ),
      body: SafeArea(
        minimum: const EdgeInsets.all(Hy.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Hy.s3,
          children: [
            for (final (pic, label, tone, path) in choices)
              Expanded(
                child: BigTile(
                  pic: pic,
                  label: label,
                  tone: tone,
                  onTap: () => context.pushReplacement(path),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
