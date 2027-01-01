import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/ui/photos.dart';
import '../../core/ui/tokens.dart';
import 'manage_controller.dart';

String photoPath(String id) => '/api/mobile/manage/photos/$id';
String paperPath(String step) => '/api/mobile/manage/papers/$step';

/// A photo that is on the server. Without internet, a frame keeps its place.
class ServerPhoto extends ConsumerWidget {
  const ServerPhoto({
    required this.path,
    required this.onOpen,
    this.size = Hy.picture,
    super.key,
  });

  final String path;
  final double size;
  final ValueChanged<ImageProvider?> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final bytes = ref.watch(managePictureProvider(path)).value;
    final image = bytes == null ? null : MemoryImage(bytes);
    return PhotoThumb(
      image: image,
      label: words.photo,
      size: size,
      openLabel: words.see,
      onOpen: () => onOpen(image),
    );
  }
}
