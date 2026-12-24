import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/session/language.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/language_choice.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'sign_in_view_model.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final router = GoRouter.of(context);
    final sync = ref.read(syncProvider.notifier);
    final done = await ref
        .read(signInProvider.notifier)
        .signIn(_email.text, _password.text, _code.text);
    if (!done) return;
    router.go('/');
    await sync.now(byPerson: true);
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final state = ref.watch(signInProvider);
    final error = state.offline
        ? words.offlineSignIn
        : state.refused
        ? state.message ?? words.refusedSignIn
        : null;
    return Scaffold(
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(Hy.s4),
            children: [
              LanguageChoice(onChanged: ref.read(chooseLanguageProvider)),
              const SizedBox(height: Hy.s5),
              Text(
                words.appName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: Hy.s2),
              Text(words.signInHelp),
              const SizedBox(height: Hy.s5),
              ..._fields(words),
              if (state.needsCode) _codeField(words),
              if (error != null) ...[
                NoticeBar(text: error, tone: StatusTone.bad),
                const SizedBox(height: Hy.s4),
              ],
              MainButton(
                label: words.signIn,
                busy: state.busy,
                onPressed: _signIn,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(L10n words) => [
    TextField(
      key: const Key('email'),
      controller: _email,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.username],
      autocorrect: false,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(labelText: words.email),
    ),
    const SizedBox(height: Hy.s4),
    TextField(
      key: const Key('password'),
      controller: _password,
      textDirection: TextDirection.ltr,
      obscureText: _hidden,
      autofillHints: const [AutofillHints.password],
      onSubmitted: (_) => _signIn(),
      decoration: InputDecoration(
        labelText: words.password,
        suffixIcon: IconButton(
          tooltip: words.showPassword,
          onPressed: () => setState(() => _hidden = !_hidden),
          icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
        ),
      ),
    ),
    const SizedBox(height: Hy.s4),
  ];

  Widget _codeField(L10n words) => Padding(
    padding: const EdgeInsets.only(bottom: Hy.s4),
    child: TextField(
      key: const Key('code'),
      controller: _code,
      textDirection: TextDirection.ltr,
      autofocus: true,
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      onSubmitted: (_) => _signIn(),
      decoration: InputDecoration(
        labelText: words.code,
        helperText: words.codeHelp,
      ),
    ),
  );
}
