import 'package:material_ui/material_ui.dart';

import 'pic_choice.dart';
import 'pictures.dart';
import 'tokens.dart';

/// A photo of the phone, decoded at the size shown (PERFORMANCE.md §4).
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({
    required this.image,
    required this.label,
    this.size = Hy.picture,
    this.onRemove,
    this.removeLabel,
    super.key,
  });

  /// Null: the file has left the phone, a frame keeps its place.
  final ImageProvider? image;
  final String label;
  final double size;
  final VoidCallback? onRemove;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(Hy.radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image == null)
            const _Gone()
          else
            Image(
              image: ResizeImage(
                image!,
                width: (size * MediaQuery.devicePixelRatioOf(context)).round(),
              ),
              fit: BoxFit.cover,
              semanticLabel: label,
              errorBuilder: (_, _, _) => const _Gone(),
            ),
          if (onRemove != null)
            RemoveButton(label: removeLabel ?? '', onPressed: onRemove!),
        ],
      ),
    ),
  );
}

/// The cross at the corner of a photo or of the voice.
class RemoveButton extends StatelessWidget {
  const RemoveButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topEnd,
    child: IconButton.filled(
      onPressed: onPressed,
      tooltip: label,
      style: IconButton.styleFrom(backgroundColor: Hy.ink),
      icon: const Icon(Icons.close, color: Hy.onBrand),
    ),
  );
}

class _Gone extends StatelessWidget {
  const _Gone();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Hy.line,
    child: Icon(Icons.photo_outlined, color: Hy.ink2, size: Hy.icon),
  );
}

/// The photos of the entry, « + Photo », then what [last] adds: the voice.
class PhotoSquares extends StatelessWidget {
  const PhotoSquares({
    required this.images,
    required this.photoLabel,
    required this.addLabel,
    required this.removeLabel,
    required this.onAdd,
    required this.onRemove,
    required this.last,
    super.key,
  });

  final List<ImageProvider?> images;
  final String photoLabel;
  final String addLabel;
  final String removeLabel;

  /// Null when the entry holds all the photos it can.
  final VoidCallback? onAdd;
  final ValueChanged<int> onRemove;
  final Widget last;

  @override
  Widget build(BuildContext context) => SquareGrid(
    children: [
      for (final (i, image) in images.indexed)
        PhotoThumb(
          image: image,
          label: photoLabel,
          size: Hy.square,
          removeLabel: removeLabel,
          onRemove: () => onRemove(i),
        ),
      if (onAdd != null) PicTile(pic: Pic.cam, label: addLabel, onTap: onAdd),
      last,
    ],
  );
}
