import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'photos.dart';
import 'tokens.dart';

/// One photo, the whole screen, two fingers to come nearer (T396). True when
/// the person wants to take it again: only while it is not sent.
Future<bool> seePhoto(
  BuildContext context,
  ImageProvider? image, {
  String? proof,
  bool again = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _PhotoPage(image: image, proof: proof, again: again),
    ) ??
    false;

class _PhotoPage extends StatelessWidget {
  const _PhotoPage({
    required this.image,
    required this.proof,
    required this.again,
  });

  final ImageProvider? image;

  /// Its hour and its position, in the words of the office.
  final String? proof;
  final bool again;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final screen = MediaQuery.sizeOf(context);
    final dots = MediaQuery.devicePixelRatioOf(context);
    return Dialog.fullscreen(
      backgroundColor: Hy.camera,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: InteractiveViewer(
                maxScale: 5,
                child: SizedBox.expand(
                  child: image == null
                      ? const PhotoGone()
                      : Image(
                          // Twice the screen: a number on a paper stays sharp.
                          image: ResizeImage(
                            image!,
                            width: (screen.width * dots * 2).round(),
                            policy: ResizeImagePolicy.fit,
                          ),
                          semanticLabel: words.photo,
                          errorBuilder: (_, _, _) => const PhotoGone(),
                        ),
                ),
              ),
            ),
            if (proof != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Hy.s4),
                child: Text(
                  proof!,
                  style: const TextStyle(
                    fontSize: Hy.textSmall,
                    color: Hy.onBrand,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(Hy.s4),
              child: Row(
                spacing: Hy.s3,
                children: [
                  if (again)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.pop(context, true),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(words.photoAgain),
                      ),
                    ),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(words.photoKeep),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
