import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/hydra_api.dart';
import '../../core/api/models/manage_answer.dart';
import '../../core/api/models/manage_warning.dart';
import '../../core/api/providers.dart';
import '../../core/session/providers.dart';

/// « Gestion », as last given by the server.
final manageProvider = StreamProvider<ManageAnswer?>(
  (ref) => ref.watch(keptAnswersProvider)?.watchManage() ?? Stream.value(null),
);

/// When the server last gave it, or said that nothing changed.
final manageSeenProvider = StreamProvider<DateTime?>(
  (ref) =>
      ref
          .watch(keptAnswersProvider)
          ?.watch(HydraPage.manage)
          .map((kept) => kept?.at) ??
      Stream.value(null),
);

/// A picture of the server: read when it is shown, never kept on the phone.
final managePictureProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>((ref, path) async {
      final token = ref.watch(sessionProvider)?.token;
      if (token == null) return null;
      try {
        final bytes = await ref.read(hydraApiProvider).picture(token, path);
        return Uint8List.fromList(bytes);
      } on HydraUnreachable {
        return null;
      } on HydraRefusal {
        return null;
      }
    }, retry: (_, _) => null);

enum Decided { done, changed, gone, before, office, offline, refused }

class DecisionResult {
  const DecisionResult(this.what, [this.said]);
  final Decided what;

  /// The sentence of the server, in French: « Déjà décidé par … ».
  final String? said;
}

enum Reading { idle, busy, offline }

/// Reads and decides with internet only: nothing here is ever kept to be sent
/// later, because the thing may have changed in between (GT6).
final manageControllerProvider = NotifierProvider<ManageController, Reading>(
  ManageController.new,
);

class ManageController extends Notifier<Reading> {
  @override
  Reading build() => Reading.idle;

  Future<void> read() async {
    final token = ref.read(sessionProvider)?.token;
    final kept = ref.read(keptAnswersProvider);
    if (token == null || kept == null || state == Reading.busy) return;
    state = Reading.busy;
    var next = Reading.idle;
    try {
      final answer = await ref
          .read(hydraApiProvider)
          .fetch(
            token,
            HydraPage.manage,
            etag: await kept.etag(HydraPage.manage),
          );
      answer == null
          ? await kept.seen(HydraPage.manage)
          : await kept.keep(HydraPage.manage, answer);
    } on HydraUnreachable {
      next = Reading.offline;
    } on HydraRefusal catch (e) {
      if (e.mustSignIn) await ref.read(sessionProvider.notifier).end();
    }
    if (ref.mounted) state = next;
  }

  Future<DecisionResult> decide(ManageDecision decision) async {
    final token = ref.read(sessionProvider)?.token;
    if (token == null) return const DecisionResult(Decided.offline);
    try {
      await ref.read(hydraApiProvider).decide(token, decision);
    } on HydraUnreachable {
      // The answer may be lost on the way: reading again says the truth.
      await read();
      return const DecisionResult(Decided.offline);
    } on HydraRefusal catch (e) {
      if (e.mustSignIn) {
        await ref.read(sessionProvider.notifier).end();
      } else {
        await read();
      }
      return DecisionResult(_why(e.code), e.message);
    }
    await read();
    return const DecisionResult(Decided.done);
  }

  /// « Pas utile », or [back] with « Annuler » (T385). False: no internet, or
  /// the warning is gone; the page is read again.
  Future<bool> say(ManageWarning warning, {bool back = false}) async {
    final token = ref.read(sessionProvider)?.token;
    if (token == null) return false;
    var done = true;
    try {
      await ref.read(hydraApiProvider).warningWord(token, warning, back: back);
    } on HydraUnreachable {
      done = false;
    } on HydraRefusal catch (e) {
      if (e.mustSignIn) {
        await ref.read(sessionProvider.notifier).end();
        return false;
      }
      done = false;
    }
    await read();
    return done;
  }

  static Decided _why(String code) => switch (code) {
    'MANAGE_CHANGED' => Decided.changed,
    'MANAGE_GONE' => Decided.gone,
    'MANAGE_DECIDED' => Decided.before,
    'MANAGE_OFFICE' => Decided.office,
    _ => Decided.refused,
  };
}
