import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/session/language.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/buttons.dart';
import '../../core/ui/language_choice.dart';
import '../../core/ui/pic_choice.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'office_code.dart';
import 'password_fields.dart';
import 'scan_view.dart';
import 'sign_in_view_model.dart';

enum _Way { choice, scan, digits, hisDigits, password }

/// First the code shown by the office, by the camera or by its digits: many
/// people on site have no e-mail (RESEARCH.md). The password stays possible.
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _secondCode = TextEditingController();
  _Way _way = _Way.choice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _secondCode.dispose();
    super.dispose();
  }

  void _go(_Way way) {
    ref.read(signInProvider.notifier).restart();
    _secondCode.clear();
    setState(() => _way = way);
  }

  Future<void> _enter(Future<bool> trying) async {
    final router = GoRouter.of(context);
    final sync = ref.read(syncProvider.notifier);
    if (!await trying) return;
    router.go('/');
    await sync.now(byPerson: true);
  }

  Future<void> _withPassword() => _enter(
    ref
        .read(signInProvider.notifier)
        .withPassword(_email.text, _password.text, _secondCode.text),
  );

  Future<void> _withCode(String code) =>
      _enter(ref.read(signInProvider.notifier).withCode(code));

  Future<void> _found(String code) {
    setState(() => _way = _Way.choice);
    return _withCode(code);
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final state = ref.watch(signInProvider);
    final error = _error(words, state);
    final atStart = _way == _Way.choice && !state.needsCode;
    return PopScope(
      canPop: atStart,
      onPopInvokedWithResult: (left, _) => left ? null : _go(_Way.choice),
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(Hy.s4),
            children: [
              if (atStart)
                LanguageChoice(onChanged: ref.read(chooseLanguageProvider))
              else
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BackButton(onPressed: () => _go(_Way.choice)),
                ),
              const SizedBox(height: Hy.s4),
              // Always here, so that the digits under it are not thrown away.
              if (error == null)
                const SizedBox.shrink()
              else
                _Trouble(
                  text: error,
                  onRetry: state.offline && !state.needsCode
                      ? switch (state.officeCode) {
                          final code? => () => _withCode(code),
                          null => null,
                        }
                      : null,
                ),
              ...state.needsCode ? _secondStep(words, state) : _body(words),
            ],
          ),
        ),
      ),
    );
  }

  /// The server speaks French; the two usual refusals have our own words.
  static String? _error(L10n words, SignInState state) => switch (state) {
    SignInState(offline: true) => words.offlineSignIn,
    SignInState(refused: 'WRONG_PHONE_CODE') => words.codeOver,
    SignInState(refused: 'TOO_MANY_ATTEMPTS') => words.tooManyTries,
    SignInState(refused: _?, :final message?) when words.localeName == 'fr' =>
      message,
    SignInState(refused: _?) => words.refusedSignIn,
    _ => null,
  };

  List<Widget> _body(L10n words) {
    final busy = ref.watch(signInProvider).busy;
    return switch (_way) {
      _Way.choice => _choice(words, busy: busy),
      _Way.scan => [
        ScanView(onFound: _found, onAsleep: () => _go(_Way.choice)),
        const SizedBox(height: Hy.s4),
        Text(words.scanHelp, textAlign: TextAlign.center),
        const SizedBox(height: Hy.s4),
        PicTile(
          pic: Pic.digits,
          label: words.typeCode,
          onTap: () => _go(_Way.digits),
        ),
      ],
      _Way.digits => [
        ..._digits(words, 8, busy: busy),
        const SizedBox(height: Hy.s4),
        TextButton(
          onPressed: () => _go(_Way.hisDigits),
          child: Text(words.hisCode, textAlign: TextAlign.center),
        ),
      ],
      _Way.hisDigits => _digits(words, Session.hisDigits, busy: busy),
      _Way.password => [
        Text(words.signInHelp),
        const SizedBox(height: Hy.s4),
        PasswordFields(
          email: _email,
          password: _password,
          onDone: _withPassword,
        ),
        const SizedBox(height: Hy.s4),
        MainButton(label: words.signIn, busy: busy, onPressed: _withPassword),
      ],
    };
  }

  List<Widget> _digits(L10n words, int digits, {required bool busy}) => [
    Text(words.typeCode, style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: Hy.s4),
    OfficeCode(
      key: ValueKey(digits),
      digits: digits,
      busy: busy,
      onFull: _withCode,
    ),
    if (busy)
      const Padding(
        padding: EdgeInsets.only(top: Hy.s4),
        child: LinearProgressIndicator(),
      ),
  ];

  List<Widget> _choice(L10n words, {required bool busy}) => [
    Text(words.appName, style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: Hy.s2),
    Text(words.codeHelpOffice),
    const SizedBox(height: Hy.s4),
    if (busy)
      const Padding(
        padding: EdgeInsets.all(Hy.s5),
        child: Center(child: CircularProgressIndicator()),
      )
    else ...[
      SquareGrid(
        columns: 2,
        children: [
          PicTile(
            pic: Pic.scan,
            label: words.scanCode,
            size: Hy.square,
            onTap: () => _go(_Way.scan),
          ),
          PicTile(
            pic: Pic.digits,
            label: words.typeCode,
            size: Hy.square,
            onTap: () => _go(_Way.digits),
          ),
        ],
      ),
      const SizedBox(height: Hy.s5),
      TextButton(
        onPressed: () => _go(_Way.password),
        child: Text(
          words.withPassword,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: Hy.text),
        ),
      ),
    ],
  ];

  /// The person uses the sign-in in two steps, whatever the way in.
  List<Widget> _secondStep(L10n words, SignInState state) {
    Future<void> send() => state.officeCode == null
        ? _withPassword()
        : _enter(
            ref
                .read(signInProvider.notifier)
                .withCode(state.officeCode!, _secondCode.text),
          );
    return [
      TextField(
        key: const Key('code'),
        controller: _secondCode,
        textDirection: TextDirection.ltr,
        autofocus: true,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        onSubmitted: (_) => send(),
        decoration: InputDecoration(
          labelText: words.code,
          helperText: words.codeHelp,
        ),
      ),
      const SizedBox(height: Hy.s4),
      MainButton(label: words.signIn, busy: state.busy, onPressed: send),
    ];
  }
}

/// What went wrong, and the way to send the same code again.
class _Trouble extends StatelessWidget {
  const _Trouble({required this.text, required this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Hy.s4),
    child: Column(
      spacing: Hy.s3,
      children: [
        NoticeBar(text: text, tone: StatusTone.bad),
        if (onRetry != null)
          MainButton(label: L10n.of(context).retry, onPressed: onRetry),
      ],
    ),
  );
}
