import 'package:hydra_v0/core/capture/captured.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';

import 'phone.dart';

CapturedFile photo([String? id]) {
  final name = id ?? EntryRepository.newId();
  return CapturedFile(
    id: name,
    kind: MediaKind.photo,
    path: 'media/$name.jpg',
    sha256: 'sha-$name',
  );
}

EntryDraft workDraft({
  String? id,
  int photos = 1,
  DateTime? at,
  num? quantity,
}) => EntryDraft(
  id: id ?? EntryRepository.newId(),
  kind: EntryKind.work,
  siteId: siteId,
  capturedAt: at ?? DateTime(2026, 12, 24, 8),
  articleId: articleId,
  unit: 'ML',
  quantity: quantity,
  files: [for (var i = 0; i < photos; i++) photo()],
);
