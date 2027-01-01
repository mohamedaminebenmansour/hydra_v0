import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Our own drawings (`assets/pictures/<name>.svg`), the same as on the website.
/// A work is a person who works, not a tool: people who do not read understand
/// it better (RESEARCH.md).
enum Pic {
  work,
  delivery,
  problem,
  paper,
  team,
  money,
  site,
  home,
  sent(followsReading: true),
  phone,
  office,
  yes,
  no,
  clock,
  labour,
  cam,
  mic,
  stop,
  allthere,
  lack,
  receipt,
  invoice,
  bl,
  missing,
  broken,
  absent,
  rain,
  access,
  plan,
  other,
  listen,
  count,
  scan,
  digits,
  // Trades and works: the server chooses one by its name (SV12).
  mason,
  pipeman,
  digger,
  driver,
  concrete,
  layPipe,
  dig,
  backfill,
  manhole,
  valve,
  pump,
  test,
  say,
  danger,
  // Under the ground: earth, rock, sand (T369).
  earth,
  rock,
  earthRock,
  sand,
  // « Matériel » (T371).
  need,
  took,
  evening,
  damaged,
  // A big work (T393).
  tank,
  // Where the rock begins and ends (T398).
  rockBegin(followsReading: true),
  rockEnd(followsReading: true);

  const Pic({this.followsReading = false});

  /// Turned over in Arabic: it shows a direction.
  final bool followsReading;

  /// The picture that the server names. One that this version does not know
  /// becomes [otherwise].
  static Pic named(String? name, {required Pic otherwise}) =>
      values.asNameMap()[name] ?? otherwise;
}

/// A drawing in two colours. The word is always beside it, so a person who
/// listens to the screen hears the word only.
class Picture extends StatelessWidget {
  const Picture(
    this.pic, {
    this.size = Hy.icon,
    this.color = Hy.ink,
    this.light = Hy.picture2,
    this.ground = Hy.surface,
    super.key,
  });

  final Pic pic;
  final double size;
  final Color color;
  final Color light;

  /// What is behind: the parts cut out of the drawing.
  final Color ground;

  @override
  Widget build(BuildContext context) => SvgPicture(
    SvgAssetLoader(
      'assets/pictures/${pic.name}.svg',
      colorMapper: _Colors(color, light, ground),
    ),
    width: size,
    height: size,
    matchTextDirection: pic.followsReading,
    excludeFromSemantics: true,
  );
}

/// The title of a page: the picture touched on the home page, and its word.
class PicTitle extends StatelessWidget {
  const PicTitle({
    required this.pic,
    required this.label,
    this.tone,
    super.key,
  });

  final Pic pic;
  final String label;
  final Tone? tone;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Hy.s3,
    children: [
      Picture(
        pic,
        size: Hy.bigIcon * .8,
        color: tone?.color ?? Hy.ink,
        ground: Hy.ground,
      ),
      // With a large text the title becomes a little smaller, never « Mes e… ».
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(label),
        ),
      ),
    ],
  );
}

/// The three colours of the files; the green and red marks keep theirs.
@immutable
class _Colors extends ColorMapper {
  const _Colors(this.main, this.second, this.ground);

  static const _main = Hy.ink;
  static const _second = Hy.picture2;
  static const _ground = Hy.ground;

  final Color main;
  final Color second;
  final Color ground;

  @override
  Color substitute(String? id, String element, String attribute, Color color) =>
      switch (color) {
        _main => main,
        _second => second,
        _ground => ground,
        _ => color,
      };

  // The drawing is read again only when a colour changes.
  @override
  bool operator ==(Object other) =>
      other is _Colors &&
      other.main == main &&
      other.second == second &&
      other.ground == ground;

  @override
  int get hashCode => Object.hash(main, second, ground);
}
