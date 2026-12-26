import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/capture/captured.dart';
import '../core/capture/providers.dart';
import '../core/capture/shared_sound.dart';
import '../core/entries/entry_draft.dart';
import '../core/entries/entry_repository.dart';
import '../core/entries/providers.dart';
import '../core/form/entry_form.dart';
import '../core/session/providers.dart';
import '../features/say/shared_action.dart';
import 'router.dart';

/// What happened to the sounds shared last, for one sentence on the screen.
enum SharedProblem { tooLong, notASound, tooMany }

final sharedSoundsProvider = NotifierProvider<SharedSounds, SharedProblem?>(
  SharedSounds.new,
);

/// « Partager » of WhatsApp. The sounds wait in Android until somebody is
/// signed in and the chantiers are known; then they become a message that asks
/// one thing: who spoke. Off by default ([shareInProvider]): nothing is taken,
/// and a voice that already waits as a draft stays on the home page.
class SharedSounds extends Notifier<SharedProblem?> {
  bool _busy = false;

  @override
  SharedProblem? build() {
    if (!ref.watch(shareInProvider)) return null;
    ref.read(shareProvider).onArrival(() => unawaited(look()));
    ref.listen(siteProvider, (_, _) => unawaited(look()));
    return null;
  }

  Future<void> look() async {
    if (!ref.read(shareInProvider)) return;
    final site = ref.read(siteProvider);
    if (_busy || site == null || ref.read(personIdProvider) == null) return;
    _busy = true;
    try {
      final sounds = await ref.read(shareProvider).take();
      if (sounds.isNotEmpty) await _keep(sounds, site.id);
    } finally {
      _busy = false;
    }
  }

  Future<void> _keep(List<SharedSound> sounds, String siteId) async {
    final files = ref.read(fileStoreProvider);
    final entries = ref.read(entryRepositoryProvider);
    final before = await entries.readDraft(EntryKind.shared);
    var room = _mostSounds - (before?.files.length ?? 0);
    SharedProblem? problem;
    final kept = <CapturedFile>[];
    DateTime? saidAt;
    for (final sound in sounds) {
      if (sound.size > SharedSound.mostBytes) {
        problem = SharedProblem.tooLong;
      } else if (room == 0) {
        problem = SharedProblem.tooMany;
      } else if (await files.keepShared(EntryRepository.newId(), sound.path)
          case final file?) {
        kept.add(file);
        saidAt ??= sound.saidAt;
        room--;
        continue;
      } else {
        problem = SharedProblem.notASound;
      }
      await files.delete(sound.path);
    }
    state = problem;
    if (kept.isEmpty) return;
    await entries.addShared(kept, siteId: siteId, saidAt: saidAt);
    ref.invalidate(entryFormProvider(EntryKind.shared));
    // « Retour » comes back to the home page, it does not close the app.
    final router = ref.read(routerProvider)..go('/');
    unawaited(router.push(sharedAction.path));
  }

  /// The six files that the server takes for one entry.
  static const _mostSounds = 6;

  void said() => state = null;
}
