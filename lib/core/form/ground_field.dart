import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../entries/entry_draft.dart';
import '../entries/entry_place.dart';
import '../entries/ground.dart';
import '../l10n/app_localizations.dart';
import '../ui/cards.dart';
import '../ui/pic_choice.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';
import 'entry_form.dart';

enum _Dug { earth, rock, both }

/// « Terre / Rocher / Les deux », and the sand under the pipe (T369). Never
/// compulsory: what is not said is asked by the office.
class GroundField extends ConsumerStatefulWidget {
  const GroundField({required this.place, super.key});

  final EntryPlace place;

  @override
  ConsumerState<GroundField> createState() => _GroundFieldState();
}

class _GroundFieldState extends ConsumerState<GroundField> {
  _Dug? _dug;
  var _rock = <int>{};
  var _sand = false;

  num get _from => widget.place.fromPk!;
  num get _to => widget.place.toPk!;
  List<({num from, num to})> get _pieces => fifths(_from, _to);

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(GroundField old) {
    super.didUpdateWidget(old);
    // Another stretch: the question begins again.
    if (old.place.fromPk != _from || old.place.toPk != _to) {
      setState(_read);
    }
  }

  /// What a draft already says.
  void _read() {
    final all = widget.place.grounds;
    final rock = all.where((g) => g.kind == GroundKind.rock);
    _rock = {
      for (final (i, p) in _pieces.indexed)
        if (rock.any((g) => g.from <= p.from && g.to >= p.to)) i,
    };
    _sand = all.any((g) => g.kind == GroundKind.sand);
    _dug = all.isEmpty
        ? null
        : _rock.isEmpty
        ? _Dug.earth
        : _rock.length == _pieces.length
        ? _Dug.rock
        : _Dug.both;
  }

  void _say(VoidCallback change) {
    setState(change);
    final rock = switch (_dug) {
      _Dug.rock => {for (var i = 0; i < _pieces.length; i++) i},
      _Dug.both => _rock,
      _ => <int>{},
    };
    // « Les deux » without a piece says nothing yet.
    final said = _dug != null && (_dug != _Dug.both || rock.isNotEmpty);
    ref
        .read(entryFormProvider(EntryKind.work).notifier)
        .change(
          (d) => d.copyWith(
            place: () => d.place?.inGround(
              said ? groundsOf(_from, _to, rock: rock, sand: _sand) : const [],
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        Text(words.groundAsk),
        PicChoice<_Dug?>(
          choices: {
            _Dug.earth: PicWord(Pic.earth, words.groundEarth),
            _Dug.rock: PicWord(Pic.rock, words.groundRock),
            if (_pieces.length > 1)
              _Dug.both: PicWord(Pic.earthRock, words.groundBoth),
          },
          value: _dug,
          onChanged: (d) => _say(() {
            _dug = d;
            _rock = {};
          }),
        ),
        if (_dug == _Dug.both) ...[
          Text(words.groundWhere),
          SquareGrid(
            columns: 2,
            children: [
              for (final (i, p) in _pieces.indexed)
                PicTile(
                  pic: _rock.contains(i) ? Pic.rock : Pic.earth,
                  label: words.groundPiece(
                    words.placeMetres(p.from.round()),
                    words.placeMetres(p.to.round()),
                  ),
                  chosen: _rock.contains(i),
                  onTap: () => _say(
                    () => _rock.contains(i) ? _rock.remove(i) : _rock.add(i),
                  ),
                ),
            ],
          ),
        ],
        if (_dug != null)
          SwitchCard(
            pic: Pic.sand,
            label: _dug == _Dug.both ? words.groundSandRock : words.groundSand,
            value: _sand,
            warns: false,
            onChanged: (v) => _say(() => _sand = v),
          ),
      ],
    );
  }
}
