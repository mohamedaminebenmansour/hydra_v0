import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models/places_answer.dart';
import '../capture/captured.dart';
import '../capture/photo_image.dart';
import '../entries/entry.dart';
import '../entries/entry_draft.dart';
import '../entries/providers.dart';
import '../l10n/app_localizations.dart';
import '../session/providers.dart';
import '../ui/photos.dart';
import '../ui/tokens.dart';
import 'entry_form.dart';
import 'place_here.dart';

/// The photo this phone took before of the same work, in a corner of the
/// camera: the next one is taken from the same side (T373). Only what is still
/// on the phone: seven days after it was sent (docs/SYNC.md §8).
class PhotoBefore extends ConsumerWidget {
  const PhotoBefore({required this.form, super.key});

  final EntryForm form;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final site = ref.watch(placesProvider).value?.site(form.draft.siteId);
    final mine = ref.watch(myEntriesProvider).value ?? const <Entry>[];
    final path = site == null
        ? null
        : photoBefore(mine, form.draft, site, ref.watch(lastStepsProvider));
    if (path == null) return const SizedBox.shrink();
    final words = L10n.of(context);
    return ColoredBox(
      color: Hy.camera,
      child: Padding(
        padding: const EdgeInsets.all(Hy.s1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhotoThumb(
              image: photoImage(path),
              label: words.photoBefore,
              size: Hy.square,
            ),
            Text(
              words.photoBefore,
              style: const TextStyle(fontSize: Hy.textSmall, color: Hy.onBrand),
            ),
          ],
        ),
      ),
    );
  }
}

/// The newest photo of the same line and step: where the person stands, else
/// the work of the last time. Two lines near: nothing is guessed.
String? photoBefore(
  List<Entry> mine,
  EntryDraft now,
  SitePlaces site,
  Map<String, String> lastSteps,
) {
  final at = now.position;
  final near = at == null ? const <NearLine>[] : linesNear(site.lines, at);
  if (now.place == null && near.length > 1) return null;
  final work = [
    for (final e in mine)
      if (e.draft.kind == EntryKind.work &&
          e.draft.siteId == now.siteId &&
          e.draft.place != null)
        e,
  ];
  final line = now.place?.lineId ?? near.firstOrNull?.line.id;
  final piece = now.place?.pieceId;
  final last = line == null && piece == null
      ? work.firstOrNull?.draft.place
      : null;
  final step = now.place?.step ?? (line == null ? last?.step : lastSteps[line]);
  for (final e in work) {
    final place = e.draft.place!;
    if (place.lineId != (line ?? last?.lineId)) continue;
    if (place.pieceId != (piece ?? last?.pieceId)) continue;
    if (step != null && place.step != step) continue;
    for (final m in e.media) {
      if (m.kind == MediaKind.photo && m.path != null) return m.path;
    }
  }
  return null;
}
