import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// White card with a line around: the ground of every piece of a form.
class HyCard extends StatelessWidget {
  const HyCard({
    required this.child,
    this.onTap,
    this.lineColor = Hy.line,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color lineColor;

  @override
  Widget build(BuildContext context) => Material(
    color: Hy.surface,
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
    super.key,
  });

  final String label;
  final String? value;

  /// « Le même que la dernière fois · changer », or « Choisir ».
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HyCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.bodySmall),
                if (value != null) Text(value!, style: text.titleMedium),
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

/// One number, large, with the keyboard of numbers and its unit.
class NumberCard extends StatefulWidget {
  const NumberCard({
    required this.label,
    required this.value,
    required this.onChanged,
    this.unit,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final num? value;
  final String? unit;
  final bool autofocus;
  final ValueChanged<num?> onChanged;

  @override
  State<NumberCard> createState() => _NumberCardState();
}

class _NumberCardState extends State<NumberCard> {
  late final _text = TextEditingController(
    text: widget.value?.toString().replaceFirst('.', ',') ?? '',
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// « 48,5 » and « 48.5 » are the same number.
  void _changed(String typed) =>
      widget.onChanged(num.tryParse(typed.replaceAll(',', '.').trim()));

  @override
  Widget build(BuildContext context) => TextField(
    controller: _text,
    autofocus: widget.autofocus,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: _changed,
    style: const TextStyle(
      fontSize: Hy.number,
      fontWeight: FontWeight.w700,
      color: Hy.ink,
    ),
    decoration: InputDecoration(
      labelText: widget.label,
      suffixText: widget.unit,
      suffixStyle: const TextStyle(fontSize: Hy.title, color: Hy.ink2),
    ),
  );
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

/// Yes or no, touched anywhere on the line.
class SwitchCard extends StatelessWidget {
  const SwitchCard({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => HyCard(
    onTap: () => onChanged(!value),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

/// A number changed one by one with the thumb: people of a trade, hours.
class StepCard extends StatelessWidget {
  const StepCard({
    required this.label,
    required this.value,
    required this.lessLabel,
    required this.moreLabel,
    required this.onLess,
    required this.onMore,
    this.detail,
    super.key,
  });

  final String label;
  final String? detail;
  final String value;
  final String lessLabel;
  final String moreLabel;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Hy.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Hy.radius),
        side: const BorderSide(color: Hy.line),
      ),
      child: Row(
        children: [
          const SizedBox(width: Hy.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.titleMedium),
                if (detail != null) Text(detail!, style: text.bodySmall),
              ],
            ),
          ),
          _button(Icons.remove, lessLabel, onLess),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: Hy.s5 * 2),
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: Hy.title,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _button(Icons.add, moreLabel, onMore),
        ],
      ),
    );
  }

  Widget _button(IconData icon, String name, VoidCallback? onPressed) =>
      IconButton(
        onPressed: onPressed,
        tooltip: '$label : $name',
        iconSize: Hy.icon,
        color: Hy.brand,
        constraints: const BoxConstraints.tightFor(
          width: Hy.touch,
          height: Hy.touch,
        ),
        icon: Icon(icon),
      );
}
