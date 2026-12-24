import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Large keys in the order of a telephone, from left to right in Arabic too.
class NumberKeys extends StatelessWidget {
  const NumberKeys({
    required this.eraseLabel,
    required this.onKey,
    required this.onErase,
    required this.onClear,
    this.comma,
    super.key,
  });

  /// The key of the decimals: « , » or « . ». Null: whole digits only.
  final String? comma;
  final String eraseLabel;

  /// A digit, or a point for the decimals.
  final ValueChanged<String> onKey;
  final VoidCallback onErase;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Column(
      spacing: Hy.s2,
      children: [
        for (final line in const ['123', '456', '789', '.0<'])
          Row(
            spacing: Hy.s2,
            children: [
              for (final key in line.split(''))
                Expanded(
                  child: key == '.' && comma == null
                      ? const SizedBox.shrink()
                      : _key(key),
                ),
            ],
          ),
      ],
    ),
  );

  Widget _key(String key) {
    final erase = key == '<';
    void press() {
      HapticFeedback.selectionClick();
      erase ? onErase() : onKey(key);
    }

    return OutlinedButton(
      key: Key('key-$key'),
      onPressed: press,
      onLongPress: erase ? onClear : null,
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
          ? Icon(Icons.backspace, size: Hy.icon, semanticLabel: eraseLabel)
          : Text(key == '.' ? comma! : key),
    );
  }
}
