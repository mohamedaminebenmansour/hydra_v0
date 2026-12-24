import 'package:material_ui/material_ui.dart';

import 'pictures.dart';
import 'tokens.dart';

/// Equal squares, three on a line; two when the text of the phone is large.
class SquareGrid extends StatelessWidget {
  const SquareGrid({required this.children, this.columns = 3, super.key});

  final List<Widget> children;
  final int columns;

  static const _largeText = 1.3;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(1) > _largeText;
    final across = large && columns > 2 ? columns - 1 : columns;
    return Column(
      spacing: Hy.s3,
      children: [
        for (var i = 0; i < children.length; i += across)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Hy.s3,
              children: [
                for (var j = i; j < i + across; j++)
                  Expanded(
                    child: j < children.length
                        ? children[j]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A picture with its word, to touch. Chosen: thick line and a mark.
class PicTile extends StatelessWidget {
  const PicTile({
    required this.pic,
    required this.label,
    required this.onTap,
    this.chosen = false,
    this.tone = Hy.brand,
    this.soft = Hy.brandSoft,
    this.picColor = Hy.ink,
    this.size = Hy.bigIcon,
    super.key,
  });

  final Pic pic;
  final String label;
  final VoidCallback? onTap;
  final bool chosen;
  final Color tone;
  final Color soft;
  final Color picColor;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: chosen,
    button: true,
    child: Material(
      color: chosen ? soft : Hy.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Hy.radius),
        side: chosen
            ? BorderSide(color: tone, width: Hy.s1)
            : const BorderSide(color: Hy.fieldLine),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          alignment: AlignmentDirectional.topEnd,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: Hy.square,
                minWidth: double.infinity,
              ),
              child: Padding(
                padding: const EdgeInsets.all(Hy.s2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: Hy.s1,
                  children: [
                    Picture(
                      pic,
                      size: size,
                      color: picColor,
                      ground: chosen ? soft : Hy.surface,
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: Hy.textSmall,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (chosen)
              Padding(
                padding: const EdgeInsets.all(Hy.s2),
                child: Icon(Icons.check_circle, size: Hy.title, color: tone),
              ),
          ],
        ),
      ),
    ),
  );
}

/// One answer among a few, all seen together, each with its picture.
class PicChoice<T> extends StatelessWidget {
  const PicChoice({
    required this.choices,
    required this.value,
    required this.onChanged,
    this.columns = 3,
    super.key,
  });

  final Map<T, PicWord> choices;
  final T value;
  final ValueChanged<T> onChanged;
  final int columns;

  @override
  Widget build(BuildContext context) => SquareGrid(
    columns: columns,
    children: [
      for (final MapEntry(key: choice, value: said) in choices.entries)
        PicTile(
          pic: said.pic,
          label: said.word,
          tone: said.tone,
          soft: said.soft,
          size: columns > 2 ? Hy.bigIcon : Hy.hugeIcon,
          chosen: choice == value,
          onTap: () => onChanged(choice),
        ),
    ],
  );
}

/// What a choice shows. The tone says good or bad; by default it says nothing.
@immutable
class PicWord {
  const PicWord(
    this.pic,
    this.word, {
    this.tone = Hy.brand,
    this.soft = Hy.brandSoft,
  });

  const PicWord.good(this.pic, this.word) : tone = Hy.ok, soft = Hy.okSoft;
  const PicWord.bad(this.pic, this.word) : tone = Hy.bad, soft = Hy.badSoft;

  final Pic pic;
  final String word;
  final Color tone;
  final Color soft;
}
