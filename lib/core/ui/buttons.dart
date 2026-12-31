import 'package:material_ui/material_ui.dart';

import 'pictures.dart';
import 'tokens.dart';

/// A button of the home page: picture and word (rule U5).
class BigTile extends StatelessWidget {
  const BigTile({
    required this.pic,
    required this.label,
    required this.tone,
    required this.onTap,
    this.wide = false,
    super.key,
  });

  final Pic pic;
  final String label;
  final Tone tone;
  final VoidCallback onTap;

  /// Alone on its line: picture beside the word.
  final bool wide;

  @override
  Widget build(BuildContext context) => Material(
    color: tone.color,
    borderRadius: BorderRadius.circular(Hy.radius),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, box) =>
            _content(beside: wide || box.maxHeight < Hy.touch * 1.5),
      ),
    ),
  );

  /// On a low screen the picture goes beside the word: it stays big enough.
  Widget _content({required bool beside}) => Padding(
    padding: EdgeInsets.all(beside ? Hy.s2 : Hy.s3),
    child: Flex(
      direction: beside ? Axis.horizontal : Axis.vertical,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: beside ? (wide ? Hy.s5 : Hy.s3) : Hy.s1,
      children: [
        // The picture takes the room that the word leaves.
        Flexible(
          child: Picture(
            pic,
            size: Hy.hugeIcon,
            color: Hy.onBrand,
            light: tone.light,
            ground: tone.color,
          ),
        ),
        _word(beside: beside),
      ],
    ),
  );

  Widget _word({required bool beside}) {
    final word = Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: Hy.title,
        height: 1.2,
        color: Hy.onBrand,
        fontWeight: FontWeight.w700,
      ),
    );
    return beside
        ? Flexible(child: FittedBox(child: word))
        : FittedBox(child: word);
  }
}

/// The one big button of a screen, always at the bottom.
class MainButton extends StatelessWidget {
  const MainButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.pic,
    this.sends = false,
    this.busy = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final Pic? pic;

  /// Green: the fact leaves the phone. Blue: everything else.
  final bool sends;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(Hy.mainButton),
      // Two or three lines in a large text do not touch the edge.
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      backgroundColor: sends ? Hy.ok : Hy.brand,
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
              if (pic case final pic?) ...[
                Picture(
                  pic,
                  size: Hy.title * 1.5,
                  // Asleep, the button is grey and its word dark.
                  color: onPressed == null ? Hy.fieldLine : Hy.onBrand,
                  light: onPressed == null ? Hy.asleep : Hy.okSoft,
                  ground: sends ? Hy.ok : Hy.brand,
                ),
                const SizedBox(width: Hy.s3),
              ],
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
