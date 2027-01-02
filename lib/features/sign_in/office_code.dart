import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/session/providers.dart';
import '../../core/ui/number_keys.dart';
import '../../core/ui/tokens.dart';

/// The digits that the office reads aloud, in two groups. The last one sends:
/// no button to look for. One box for everybody: the code of a subcontractor
/// begins with 9 and is longer, so nobody has to say who he is (T435).
class OfficeCode extends StatefulWidget {
  const OfficeCode({required this.busy, required this.onFull, super.key});

  final bool busy;
  final ValueChanged<String> onFull;

  @override
  State<OfficeCode> createState() => _OfficeCodeState();
}

class _OfficeCodeState extends State<OfficeCode> {
  String _typed = '';

  /// As the server writes them: `PhoneCodes.OUTSIDE` (TP11).
  int get _all => _typed.startsWith('9') ? Session.hisDigits : 8;

  void _add(String digit) {
    if (widget.busy) return;
    // A full code that did not enter: the next digit begins a new one.
    final before = _typed.length == _all ? '' : _typed;
    setState(() => _typed = '$before$digit');
    if (_typed.length == _all) widget.onFull(_typed);
  }

  void _erase() {
    if (widget.busy || _typed.isEmpty) return;
    setState(() => _typed = _typed.substring(0, _typed.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return Column(
      spacing: Hy.s4,
      children: [
        Semantics(
          liveRegion: true,
          label: _typed.split('').join(' '),
          excludeSemantics: true,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              spacing: Hy.s1,
              children: [
                for (var i = 0; i < _all; i++) ...[
                  if (i == _all ~/ 2) const SizedBox(width: Hy.s2),
                  Expanded(child: _digit(i)),
                ],
              ],
            ),
          ),
        ),
        NumberKeys(
          eraseLabel: words.erase,
          onKey: _add,
          onErase: _erase,
          onClear: () => setState(() => _typed = ''),
        ),
      ],
    );
  }

  Widget _digit(int i) => DecoratedBox(
    decoration: BoxDecoration(
      color: Hy.surface,
      borderRadius: BorderRadius.circular(Hy.s2),
      border: i == _typed.length
          ? Border.all(color: Hy.brand, width: Hy.s1)
          : Border.all(color: Hy.fieldLine),
    ),
    child: SizedBox(
      height: Hy.touch,
      child: Center(
        child: FittedBox(
          child: Text(
            i < _typed.length ? _typed[i] : ' ',
            style: const TextStyle(
              fontSize: Hy.number,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ),
  );
}
