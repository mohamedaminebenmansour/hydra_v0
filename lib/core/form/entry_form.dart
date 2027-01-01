import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/models/places_answer.dart';
import '../capture/captured.dart';
import '../capture/ports.dart';
import '../capture/providers.dart';
import '../entries/arrival_facts.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../entries/entry_repository.dart';
import '../entries/message_facts.dart';
import '../entries/providers.dart';
import '../session/providers.dart';
import '../sync/providers.dart';

enum PositionSearch { notAsked, searching, done }

@immutable
class EntryForm {
  const EntryForm({
    required this.draft,
    this.restored = false,
    this.proposed = false,
    this.here = false,
    this.placeTouched = false,
    this.big,
    this.position = PositionSearch.notAsked,
  });

  final EntryDraft draft;

  /// Begun before: « Saisie commencée à 10:42 ».
  final bool restored;

  /// The article is the one of the last entry, not yet touched.
  final bool proposed;
  final PositionSearch position;

  /// The place was found by the phone and not changed: « Jusqu'ici ».
  final bool here;

  /// The person chose or refused a place: the phone proposes no more.
  final bool placeTouched;

  /// The big work touched, while its place is not said (T393).
  final WorkKind? big;

  bool get mayProposePlace =>
      !placeTouched && !restored && draft.correctsId == null;

  bool get canSend => draft.canSend;
  bool get canAddPhoto => draft.photos.length < EntryFormNotifier.mostPhotos;

  EntryForm copyWith({
    EntryDraft? draft,
    bool? proposed,
    PositionSearch? position,
    bool? here,
    bool? placeTouched,
    WorkKind? big,
  }) => EntryForm(
    draft: draft ?? this.draft,
    restored: restored,
    proposed: proposed ?? this.proposed,
    position: position ?? this.position,
    here: here ?? this.here,
    placeTouched: placeTouched ?? this.placeTouched,
    big: big ?? this.big,
  );
}

final entryFormProvider = AsyncNotifierProvider.autoDispose
    .family<EntryFormNotifier, EntryForm, EntryKind>(EntryFormNotifier.new);

/// The form that every action shares: photos, voice, position, draft, sending.
/// An action adds its own fields with [change].
class EntryFormNotifier extends AsyncNotifier<EntryForm> {
  EntryFormNotifier(this.kind);

  final EntryKind kind;

  /// With one voice, the six files that the server takes for one entry.
  static const mostPhotos = 5;

  Future<PhonePosition?>? _position;
  Future<void> _writing = Future.value();

  EntryRepository get _entries => ref.read(entryRepositoryProvider);
  FileStore get _files => ref.read(fileStoreProvider);

  @override
  Future<EntryForm> build() async {
    final kept = await _entries.readDraft(kind);
    if (kept != null && !kept.isEmpty && !_isOld(kept)) {
      return EntryForm(
        draft: kept,
        restored: true,
        position: kept.position == null
            ? PositionSearch.notAsked
            : PositionSearch.done,
      );
    }
    return _fresh();
  }

  /// The answer to another question, or the team of yesterday: it must not
  /// become the team of today. A correction keeps its day.
  bool _isOld(EntryDraft kept) {
    if (kind == EntryKind.reply) {
      return kept.said.repliesTo != ref.read(askedMessageProvider);
    }
    if (kind != EntryKind.team || kept.correctsId != null) return false;
    final at = kept.capturedAt.toLocal();
    final now = ref.read(clockProvider)();
    return DateTime(at.year, at.month, at.day) !=
        DateTime(now.year, now.month, now.day);
  }

  Future<EntryForm> _fresh() async {
    final site = ref.read(siteProvider);
    final last = site == null || kind.isMessage
        ? null
        : await _entries.last(kind, site.id);
    // An article stopped at the office is no longer proposed.
    final article = site?.article(last?.articleId);
    final awaited = site?.awaited ?? const [];
    return EntryForm(
      proposed: article != null,
      draft: EntryDraft(
        id: EntryRepository.newId(),
        kind: kind,
        siteId: site?.id ?? '',
        capturedAt: ref.read(clockProvider)(),
        articleId: article?.id,
        unit: article?.unit,
        category: kind == EntryKind.problem ? _usualProblem(last) : null,
        // One truck is awaited: it is this one, until the person says no.
        arrival: ArrivalFacts(
          orderId: kind == EntryKind.delivery && awaited.length == 1
              ? awaited.single.id
              : null,
        ),
        said: MessageFacts(
          repliesTo: kind == EntryKind.reply
              ? ref.read(askedMessageProvider)
              : null,
        ),
      ),
    );
  }

  /// The server needs a kind. « Autre » is never wrong, and stays visible.
  String? _usualProblem(EntryDraft? last) {
    final kinds = ref.read(startProvider).value?.problems ?? const [];
    final codes = [for (final k in kinds) k.code];
    if (codes.contains(last?.category)) return last!.category;
    return codes.contains('AUTRE') ? 'AUTRE' : codes.firstOrNull;
  }

  /// Every change is kept: Android may close the app at any moment (rule U4).
  void change(EntryDraft Function(EntryDraft) edit) {
    final form = state.requireValue;
    final draft = edit(form.draft);
    final before = form.draft.place;
    final samePlace = before?.isLike(draft.place) ?? draft.place == null;
    state = AsyncData(
      form.copyWith(
        draft: draft,
        proposed: form.proposed && draft.articleId == form.draft.articleId,
        here: form.here && samePlace,
        placeTouched: form.placeTouched || !samePlace,
      ),
    );
    _keep(draft);
  }

  /// What the phone found where the person stands. It is kept like the rest,
  /// and shown before it leaves.
  void proposePlace(EntryPlace place) {
    if (!ref.mounted) return;
    final form = state.requireValue;
    if (form.draft.place != null || !form.mayProposePlace) return;
    change((d) => d.copyWith(place: () => place));
    state = AsyncData(state.requireValue.copyWith(here: place.isWorkSaid));
  }

  /// Another big work: what was said of the first one goes with it.
  void chooseBig(WorkKind kind, EntryPlace? place) {
    change((d) => d.copyWith(place: () => place));
    state = AsyncData(
      state.requireValue.copyWith(
        big: kind,
        placeTouched: true,
        here: place?.isWorkSaid ?? false,
      ),
    );
  }

  void _keep(EntryDraft draft) {
    final entries = _entries;
    _writing = _writing
        .then((_) => draft.isEmpty ? null : entries.saveDraft(draft))
        // One draft not written (phone full) must not refuse « Envoyer » for
        // ever: that one writes everything again, and says when it cannot.
        .catchError((Object e) => debugPrint('Draft not written: $e'));
  }

  // ---- Capture --------------------------------------------------------------

  /// Starts with the camera or the microphone, once: all the photos of the
  /// entry share it (rule C2).
  Future<void> findPosition() async {
    if (_position != null || state.requireValue.draft.position != null) return;
    state = AsyncData(
      state.requireValue.copyWith(position: PositionSearch.searching),
    );
    final found = await (_position = ref.read(locationProvider).read());
    if (!ref.mounted) return;
    state = AsyncData(
      state.requireValue.copyWith(position: PositionSearch.done),
    );
    if (found != null) change((d) => d.copyWith(position: found));
  }

  /// [instead]: the photo taken again; it leaves only now that the new one is
  /// here (T396).
  Future<void> addPhoto(String rawPath, {String? instead}) async {
    final now = ref.read(clockProvider)();
    final entries = _entries;
    final draft = state.requireValue.draft;
    final file = await _files.keepPhoto(EntryRepository.newId(), rawPath);
    await _keepFile(file, now, entries, draft, instead: instead);
  }

  /// The page may close while the photo is written or the microphone stops:
  /// the file still joins the draft, which waits under the same button.
  Future<void> _keepFile(
    CapturedFile file,
    DateTime at,
    EntryRepository entries,
    EntryDraft before, {
    String? instead,
  }) async {
    EntryDraft added(EntryDraft d) {
      final others = [...d.files.where((f) => f.id != instead)];
      return d.copyWith(
        files: [...others, file],
        // The fact happened at the first photo, not when the page opened.
        capturedAt: others.isEmpty ? at : d.capturedAt,
      );
    }

    ref.mounted ? change(added) : await entries.saveDraft(added(before));
  }

  /// The file goes with the next cleaning: a draft may still name it.
  void removeFile(String id) =>
      change((d) => d.copyWith(files: [...d.files.where((f) => f.id != id)]));

  /// The id of the recording begun, or null when the microphone is refused.
  Future<String?> startVoice() async {
    final id = EntryRepository.newId();
    final started = await ref
        .read(voiceProvider)
        .start(await _files.newPath('$id.m4a'));
    if (started) unawaited(findPosition());
    return started ? id : null;
  }

  Future<void> stopVoice(String id) async {
    final voice = ref.read(voiceProvider);
    final files = _files;
    final now = ref.read(clockProvider)();
    final entries = _entries;
    final draft = state.requireValue.draft;
    await voice.stop();
    final file = await files.keepVoice(id, await files.newPath('$id.m4a'));
    if (file != null) await _keepFile(file, now, entries, draft);
  }

  // ---- The end --------------------------------------------------------------

  /// « Envoyer »: on the phone, now. The network is not awaited (rule A3).
  Future<String> send() async {
    final draft = state.requireValue.draft;
    final entries = _entries;
    await _writing;
    await entries.save(draft);
    ref.read(syncProvider.notifier).afterSave();
    if (draft.position == null) _positionCanStillCome(entries, draft.id);
    return draft.id;
  }

  /// A quick person sends before the GPS answers: the entry waits for
  /// « Annuler » anyway, so the position can still join it.
  void _positionCanStillCome(EntryRepository entries, String id) {
    unawaited(
      _position?.then((found) async {
        if (found != null) await entries.addPosition(id, found);
      }),
    );
  }

  Future<void> startAgain() async {
    await _writing;
    await _entries.dropDraft(kind);
    _position = null;
    state = AsyncData(await _fresh());
  }
}
