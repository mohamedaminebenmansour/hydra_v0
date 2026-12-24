import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/hydra_api.dart';
import '../../core/session/providers.dart';

@immutable
class SignInState {
  const SignInState({
    this.busy = false,
    this.needsCode = false,
    this.offline = false,
    this.refused = false,
    this.message,
  });

  final bool busy;

  /// The person uses the sign-in in two steps.
  final bool needsCode;
  final bool offline;
  final bool refused;

  /// The words of the server, when it gave some.
  final String? message;
}

final signInProvider =
    NotifierProvider.autoDispose<SignInViewModel, SignInState>(
      SignInViewModel.new,
    );

class SignInViewModel extends Notifier<SignInState> {
  @override
  SignInState build() => const SignInState();

  /// True when the person is signed in.
  Future<bool> signIn(String email, String password, String code) async {
    final needsCode = state.needsCode;
    state = SignInState(busy: true, needsCode: needsCode);
    try {
      await ref
          .read(sessionProvider.notifier)
          .signIn(email, password, needsCode ? code.trim() : null);
      return true;
    } on CodeNeeded {
      _set(const SignInState(needsCode: true));
    } on HydraUnreachable {
      _set(SignInState(needsCode: needsCode, offline: true));
    } on HydraRefusal catch (e) {
      _set(
        SignInState(needsCode: needsCode, refused: true, message: e.message),
      );
    }
    return false;
  }

  void _set(SignInState next) {
    if (ref.mounted) state = next;
  }
}
