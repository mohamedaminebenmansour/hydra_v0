import 'package:hydra_v0/core/api/models/speaker.dart';
import 'package:hydra_v0/core/capture/captured.dart';
import 'package:hydra_v0/core/entries/arrival_facts.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/entry_place.dart';
import 'package:hydra_v0/core/entries/team_line.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/ground.dart';
import 'package:hydra_v0/core/entries/message_facts.dart';
import 'package:hydra_v0/core/entries/need_facts.dart';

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

/// « Dire », or a voice shared: one sound.
EntryDraft sayDraft({
  String? id,
  EntryKind kind = EntryKind.message,
  DateTime? at,
  String? repliesTo,
}) {
  final voice = EntryRepository.newId();
  return EntryDraft(
    id: id ?? EntryRepository.newId(),
    kind: kind,
    siteId: siteId,
    capturedAt: at ?? DateTime(2026, 12, 24, 8),
    files: [
      CapturedFile(
        id: voice,
        kind: MediaKind.voice,
        path: 'media/$voice.m4a',
        sha256: 'sha-$voice',
      ),
    ],
    said: MessageFacts(
      speaker: kind == EntryKind.shared ? const Speaker(name: 'Voisin') : null,
      repliesTo: repliesTo,
    ),
  );
}

/// Work said on the line of `places-response.json`.
EntryDraft placedDraft({
  String step = 'Pose',
  num from = 40,
  num to = 60,
  DateTime? at,
  bool? rock,
}) => workDraft(at: at ?? DateTime(2026, 12, 23, 16)).copyWith(
  place: () => EntryPlace(name: 'Conduite 1', lineId: lineId, step: step)
      .between(from, to)
      .inGround([
        if (rock != null)
          GroundStretch(rock ? GroundKind.rock : GroundKind.earth, from, to),
      ]),
);

/// « Il me faut », or « J'ai pris ».
EntryDraft needDraft({bool taken = false, DateTime? at}) => EntryDraft(
  id: EntryRepository.newId(),
  kind: taken ? EntryKind.took : EntryKind.need,
  siteId: siteId,
  capturedAt: at ?? DateTime(2026, 12, 24, 8),
  quantity: 12,
  unit: 'ML',
  need: const NeedFacts(kind: NeedKind.material, words: "Tuyau d'essai"),
  files: [photo()],
);

/// « C'est arrivé », with the photo of the paper.
EntryDraft arrivalDraft({DateTime? at}) => EntryDraft(
  id: EntryRepository.newId(),
  kind: EntryKind.delivery,
  siteId: siteId,
  capturedAt: at ?? DateTime(2026, 12, 24, 9),
  arrival: const ArrivalFacts(
    orderId: '00000000-0000-4000-8000-0000000000e1',
    arrived: Arrived.all,
  ),
  files: [photo()],
);

/// Four people of the company, today.
EntryDraft teamDraft({DateTime? at}) => EntryDraft(
  id: EntryRepository.newId(),
  kind: EntryKind.team,
  siteId: siteId,
  capturedAt: at ?? DateTime(2026, 12, 24, 8),
  team: const [TeamLine(trade: 'Maçon', count: 4, hours: 8)],
);

/// « C'est ça ».
EntryDraft dayDraft({required DateTime at}) => EntryDraft(
  id: EntryRepository.newId(),
  kind: EntryKind.day,
  siteId: siteId,
  capturedAt: at,
);
