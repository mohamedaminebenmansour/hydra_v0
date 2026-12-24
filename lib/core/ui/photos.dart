import 'package:material_ui/material_ui.dart';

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
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: IconButton.filled(
                onPressed: onRemove,
                tooltip: removeLabel,
                style: IconButton.styleFrom(backgroundColor: Hy.ink),
                icon: const Icon(Icons.close, color: Hy.onBrand),
              ),
            ),
        ],
      ),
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

/// The photos of the entry, then « + Photo ».
class PhotoStrip extends StatelessWidget {
  const PhotoStrip({
    required this.images,
    required this.photoLabel,
    required this.addLabel,
    required this.removeLabel,
    required this.onAdd,
    required this.onRemove,
    super.key,
  });

  final List<ImageProvider?> images;
  final String photoLabel;
  final String addLabel;
  final String removeLabel;

  /// Null when the entry holds all the photos it can.
  final VoidCallback? onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Hy.picture,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final (i, image) in images.indexed)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Hy.s3),
            child: PhotoThumb(
              image: image,
              label: photoLabel,
              removeLabel: removeLabel,
              onRemove: () => onRemove(i),
            ),
          ),
        if (onAdd != null)
          OutlinedButton.icon(
            onPressed: onAdd,
            style: OutlinedButton.styleFrom(
              fixedSize: const Size.square(Hy.picture),
              padding: const EdgeInsets.all(Hy.s2),
              foregroundColor: Hy.ink,
              side: const BorderSide(color: Hy.fieldLine),
              textStyle: const TextStyle(
                fontFamily: Hy.font,
                fontSize: Hy.textSmall,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Hy.radius),
              ),
            ),
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(addLabel),
          ),
      ],
    ),
  );
}
