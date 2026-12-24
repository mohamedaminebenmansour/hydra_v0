import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/languages.dart';
import 'buttons.dart';
import 'tokens.dart';

/// The languages side by side, each in its own letters.
class LanguageChoice extends StatelessWidget {
  const LanguageChoice({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => ChoiceRow<String>(
    choices: languages,
    value: Localizations.localeOf(context).languageCode,
    onChanged: onChanged,
  );
}

/// The switch at the top of the home page. Two touches, and a person lost in a
/// language they do not read finds their own.
class LanguageButton extends StatelessWidget {
  const LanguageButton({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: L10n.of(context).language,
    iconSize: Hy.icon,
    constraints: const BoxConstraints.tightFor(
      width: Hy.touch,
      height: Hy.touch,
    ),
    icon: const Icon(Icons.translate),
    onPressed: () async {
      final chosen = await showModalBottomSheet<String>(
        context: context,
        useSafeArea: true,
        builder: (_) => const _Languages(),
      );
      if (chosen != null) onChanged(chosen);
    },
  );
}

class _Languages extends StatelessWidget {
  const _Languages();

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.all(Hy.s4),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Hy.s3,
        children: [
          for (final MapEntry(key: code, value: name) in languages.entries)
            MainButton(
              label: name,
              icon: code == Localizations.localeOf(context).languageCode
                  ? Icons.check_circle
                  : null,
              onPressed: () => Navigator.pop(context, code),
            ),
        ],
      ),
    ),
  );
}
