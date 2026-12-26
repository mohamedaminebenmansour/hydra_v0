import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/hydra_api.dart';
import '../../core/session/providers.dart';

@immutable
class SignInState {
  const SignInState({
    this.busy = false,
    this.needsCode = false,
    this.officeCode,
    this.offline = false,
    this.refused,
    this.message,
  });

  final bool busy;

  /// The person uses the sign-in in two steps.
  final bool needsCode;

  /// The code of the office that waits for the second step.
  final String? officeCode;
  final bool offline;

  /// The code of the refusal, and the words of the server when it gave some.
  final String? refused;
  final String? message;
}

final signInProvider =
    NotifierProvider.autoDispose<SignInViewModel, SignInState>(
      SignInViewModel.new,
    );

class SignInViewModel extends Notifier<SignInState> {
  @override
  SignInState build() => const SignInState();

  void restart() => state = const SignInState();

  /// True when the person is signed in.
  Future<bool> withPassword(String email, String password, String second) =>
      _try(
        (code) => ref
            .read(sessionProvider.notifier)
            .signIn(email, password, state.needsCode ? code : null),
        second,
      );

  /// The text of the image, or the digits. True when the person is signed in.
  Future<bool> withCode(String officeCode, [String second = '']) => _try(
    (code) => ref
        .read(sessionProvider.notifier)
        .signInWithCode(officeCode, state.needsCode ? code : null),
    second,
    officeCode,
  );

  Future<bool> _try(
    Future<void> Function(String code) enter,
    String second, [
    String? officeCode,
  ]) async {
    if (state.busy) return false;
    final asked = state.needsCode;
    state = SignInState(busy: true, needsCode: asked, officeCode: officeCode);
    try {
      await enter(second.trim());
      return true;
    } on CodeNeeded {
      _set(SignInState(needsCode: true, officeCode: officeCode));
    } on HydraUnreachable {
      _set(
        SignInState(needsCode: asked, officeCode: officeCode, offline: true),
      );
    } on HydraRefusal catch (e) {
      // A code of the office that is over: back to the choice, for a new one.
      final over = e.code == 'WRONG_PHONE_CODE';
      _set(
        SignInState(
          needsCode: asked && !over,
          officeCode: over ? null : officeCode,
          refused: e.code,
          message: e.message,
        ),
      );
    }
    return false;
  }

  void _set(SignInState next) {
    if (ref.mounted) state = next;
  }
}
