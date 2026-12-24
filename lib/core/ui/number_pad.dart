import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// One number, large, with its own keys under it: the keyboard of the phone is
/// small, covers the page and changes from one phone to another.
class NumberPad extends StatefulWidget {
  const NumberPad({
    required this.label,
    required this.value,
    required this.comma,
    required this.eraseLabel,
    required this.onChanged,
    this.unit,
    super.key,
  });

  final String label;
  final num? value;
  final String? unit;

  /// « , » or « . », by the language.
  final String comma;
  final String eraseLabel;
  final ValueChanged<num?> onChanged;

  @override
  State<NumberPad> createState() => _NumberPadState();
}

class _NumberPadState extends State<NumberPad> {
  static const _mostDigits = 9;
  static const _mostDecimals = 3;

  /// Always with a point; the language only changes what is shown.
  late String _typed = _written(widget.value);

  /// The number of before (a correction): the first digit replaces it, as when
  /// a word already chosen is typed over. « Erase » changes its last digit.
  late bool _before = widget.value != null;

  static String _written(num? value) => switch (value) {
    null => '',
    final v when v == v.roundToDouble() => '${v.round()}',
    final v => '$v',
  };

  void _press(String key) {
    if (_before) _typed = '';
    final [whole, ...decimals] = _typed.split('.');
    if (key == '.') {
      if (decimals.isNotEmpty) return;
      return _set(_typed.isEmpty ? '0.' : '$_typed.');
    }
    if (decimals.isEmpty && whole.length >= _mostDigits) return;
    if (decimals.isNotEmpty && decimals.single.length >= _mostDecimals) return;
    _set(_typed == '0' ? key : '$_typed$key');
  }

  void _erase() {
    if (_typed.isNotEmpty) _set(_typed.substring(0, _typed.length - 1));
  }

  void _set(String typed) {
    _before = false;
    HapticFeedback.selectionClick();
    setState(() => _typed = typed);
    widget.onChanged(num.tryParse(typed));
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: Hy.s2,
    children: [
      _shown(context),
      // A telephone counts from left to right in Arabic too.
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(spacing: Hy.s2, children: _keys()),
      ),
    ],
  );

  Widget _shown(BuildContext context) => Semantics(
    liveRegion: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Hy.surface,
        borderRadius: BorderRadius.circular(Hy.radius),
        border: Border.all(
          color: _typed.isEmpty ? Hy.fieldLine : Hy.brand,
          width: _typed.isEmpty ? 1 : Hy.s1,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Hy.touch),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Hy.s4,
            vertical: Hy.s1,
          ),
          child: Row(
            spacing: Hy.s3,
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: _number(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _number() => Row(
    spacing: Hy.s2,
    children: [
      Text(
        _typed.replaceFirst('.', widget.comma),
        style: const TextStyle(
          fontSize: Hy.number,
          fontWeight: FontWeight.w700,
        ),
      ),
      if (widget.unit case final unit?)
        Text(
          unit,
          style: const TextStyle(fontSize: Hy.title, color: Hy.ink2),
        ),
    ],
  );

  List<Widget> _keys() => [
    for (final line in const ['123', '456', '789', '.0<'])
      Row(
        spacing: Hy.s2,
        children: [
          for (final key in line.split('')) Expanded(child: _key(key)),
        ],
      ),
  ];

  Widget _key(String key) {
    final erase = key == '<';
    return OutlinedButton(
      key: Key('key-$key'),
      onPressed: erase ? _erase : () => _press(key),
      onLongPress: erase ? () => _set('') : null,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(Hy.touch),
        padding: EdgeInsets.zero,
        backgroundColor: Hy.surface,
        foregroundColor: Hy.ink,
        side: const BorderSide(color: Hy.fieldLine),
        textStyle: const TextStyle(
          fontFamily: Hy.font,
          fontSize: Hy.number,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Hy.radius),
        ),
      ),
      child: erase
          ? Icon(
              Icons.backspace,
              size: Hy.icon,
              semanticLabel: widget.eraseLabel,
            )
          : Text(key == '.' ? widget.comma : key),
    );
  }
}
