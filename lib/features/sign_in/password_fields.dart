import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/ui/tokens.dart';

/// E-mail and password, for a person who has them.
class PasswordFields extends StatefulWidget {
  const PasswordFields({
    required this.email,
    required this.password,
    required this.onDone,
    super.key,
  });

  final TextEditingController email;
  final TextEditingController password;
  final VoidCallback onDone;

  @override
  State<PasswordFields> createState() => _PasswordFieldsState();
}

class _PasswordFieldsState extends State<PasswordFields> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return AutofillGroup(
      child: Column(
        spacing: Hy.s4,
        children: [
          TextField(
            key: const Key('email'),
            controller: widget.email,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.username],
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: words.email),
          ),
          TextField(
            key: const Key('password'),
            controller: widget.password,
            textDirection: TextDirection.ltr,
            obscureText: _hidden,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => widget.onDone(),
            decoration: InputDecoration(
              labelText: words.password,
              suffixIcon: IconButton(
                tooltip: words.showPassword,
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
