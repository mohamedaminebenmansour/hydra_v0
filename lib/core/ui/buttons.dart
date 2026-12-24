import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// A button of the home page: icon and word (rule U5).
class BigTile extends StatelessWidget {
  const BigTile({
    required this.icon,
    required this.label,
    required this.tone,
    required this.onTap,
    this.wide = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final Tone tone;
  final VoidCallback onTap;

  /// Alone on its line: icon beside the word.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final parts = [
      Icon(icon, size: Hy.bigIcon, color: Hy.onBrand),
      const SizedBox.square(dimension: Hy.s3),
      Flexible(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: Hy.title,
            color: Hy.onBrand,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ];
    return Material(
      color: tone.color,
      borderRadius: BorderRadius.circular(Hy.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Hy.s3),
          child: Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            mainAxisAlignment: MainAxisAlignment.center,
            children: parts,
          ),
        ),
      ),
    );
  }
}

/// The one big button of a screen, always at the bottom.
class MainButton extends StatelessWidget {
  const MainButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(Hy.mainButton),
      backgroundColor: Hy.brand,
      foregroundColor: Hy.onBrand,
      textStyle: const TextStyle(
        fontFamily: Hy.font,
        fontSize: Hy.title,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Hy.radius),
      ),
    ),
    child: busy
        ? const SizedBox.square(
            dimension: Hy.icon,
            child: CircularProgressIndicator(color: Hy.brand),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: Hy.icon),
                const SizedBox(width: Hy.s3),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          ),
  );
}

/// A choice among two or three words, seen all together.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    required this.choices,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<T, String> choices;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Hy.s2,
    children: [
      for (final MapEntry(key: choice, value: label) in choices.entries)
        Expanded(
          child: Semantics(
            selected: choice == value,
            child: OutlinedButton(
              onPressed: () => onChanged(choice),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(Hy.touch),
                padding: const EdgeInsets.symmetric(horizontal: Hy.s2),
                backgroundColor: choice == value ? Hy.brand : Hy.surface,
                foregroundColor: choice == value ? Hy.onBrand : Hy.ink,
                side: const BorderSide(color: Hy.fieldLine),
                textStyle: const TextStyle(
                  fontFamily: Hy.font,
                  fontSize: Hy.text,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Hy.radius),
                ),
              ),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
        ),
    ],
  );
}
