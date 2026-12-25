import 'package:material_ui/material_ui.dart';

import 'pictures.dart';
import 'tokens.dart';

/// White card with a line around: the ground of every piece of a form.
class HyCard extends StatelessWidget {
  const HyCard({
    required this.child,
    this.onTap,
    this.lineColor = Hy.line,
    this.color = Hy.surface,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color lineColor;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Hy.radius),
      side: BorderSide(color: lineColor),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: Hy.touch,
          minWidth: double.infinity,
        ),
        child: Padding(padding: const EdgeInsets.all(Hy.s4), child: child),
      ),
    ),
  );
}

/// What HYDRA proposes (site, article, supplier), and « changer ».
class PickCard extends StatelessWidget {
  const PickCard({
    required this.label,
    required this.value,
    required this.hint,
    required this.onTap,
    this.pic,
    this.detail,
    super.key,
  });

  final Pic? pic;
  final String label;
  final String? value;

  /// The exact name of the company, under a [value] in another language.
  final String? detail;

  /// « Le même que la dernière fois · changer », or « Choisir ».
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HyCard(
      onTap: onTap,
      child: Row(
        spacing: Hy.s3,
        children: [
          if (pic case final pic?) Picture(pic, size: Hy.bigIcon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.bodySmall),
                if (value != null) Text(value!, style: text.titleMedium),
                if (detail != null) Text(detail!),
                Text(hint, style: text.bodySmall?.copyWith(color: Hy.brand)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: Hy.icon, color: Hy.ink2),
        ],
      ),
    );
  }
}

/// One line of words: supplier, number of the paper, note.
class WordsCard extends StatefulWidget {
  const WordsCard({
    required this.label,
    required this.value,
    required this.onChanged,
    this.lines = 1,
    super.key,
  });

  final String label;
  final String? value;
  final int lines;
  final ValueChanged<String?> onChanged;

  @override
  State<WordsCard> createState() => _WordsCardState();
}

class _WordsCardState extends State<WordsCard> {
  late final _text = TextEditingController(text: widget.value ?? '');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _text,
    minLines: 1,
    maxLines: widget.lines,
    textCapitalization: TextCapitalization.sentences,
    onChanged: (typed) =>
        widget.onChanged(typed.trim().isEmpty ? null : typed.trim()),
    decoration: InputDecoration(labelText: widget.label),
  );
}

/// Yes or no, touched anywhere on the line. Yes is a warning here: red.
class SwitchCard extends StatelessWidget {
  const SwitchCard({
    required this.pic,
    required this.label,
    required this.value,
    required this.onChanged,
    this.warns = true,
    super.key,
  });

  final Pic pic;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// The yes is a warning: red. Else it is a simple choice.
  final bool warns;

  Color get _yes => warns ? Hy.bad : Hy.brand;

  @override
  Widget build(BuildContext context) => HyCard(
    lineColor: value ? _yes : Hy.fieldLine,
    color: value && warns ? Hy.badSoft : Hy.surface,
    onTap: () => onChanged(!value),
    child: Row(
      spacing: Hy.s3,
      children: [
        Picture(pic, size: Hy.bigIcon, color: value ? _yes : Hy.ink2),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        Switch(value: value, onChanged: onChanged, activeTrackColor: _yes),
      ],
    ),
  );
}

/// A number changed one by one with the thumb: people of a trade, hours.
class StepCard extends StatelessWidget {
  const StepCard({
    required this.pic,
    required this.label,
    required this.value,
    required this.lessLabel,
    required this.moreLabel,
    required this.onLess,
    required this.onMore,
    this.detail,
    super.key,
  });

  final Pic pic;
  final String label;
  final String? detail;
  final String value;
  final String lessLabel;
  final String moreLabel;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => HyCard(
    child: Row(
      spacing: Hy.s1,
      children: [
        Expanded(child: _name(Theme.of(context).textTheme)),
        _button(Icons.remove, lessLabel, onLess, Hy.ground, Hy.brand),
        SizedBox(
          width: Hy.bigIcon,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: Hy.number,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        _button(Icons.add, moreLabel, onMore, Hy.brand, Hy.onBrand),
      ],
    ),
  );

  Widget _name(TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Picture(pic, size: Hy.bigIcon),
      Text(label, style: text.titleMedium),
      if (detail != null) Text(detail!, style: text.bodySmall),
    ],
  );

  Widget _button(
    IconData icon,
    String name,
    VoidCallback? onPressed,
    Color ground,
    Color color,
  ) => IconButton.filled(
    onPressed: onPressed,
    tooltip: '$label : $name',
    iconSize: Hy.number,
    style: IconButton.styleFrom(
      backgroundColor: ground,
      foregroundColor: color,
      side: const BorderSide(color: Hy.fieldLine),
      fixedSize: const Size.square(Hy.touch),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Hy.radius),
      ),
    ),
    icon: Icon(icon),
  );
}
