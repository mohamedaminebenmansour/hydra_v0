import 'package:material_ui/material_ui.dart';

/// The only place where a colour, a size or a space is a number. The values
/// are those of HYDRA (`hydraManagmnet/frontend/src/styles/_tokens.scss`):
/// brand = what can be touched; ok, wait, bad = states, with icon and word.
abstract final class Hy {
  static const brand = Color(0xFF0369A1);
  static const brandDark = Color(0xFF024871);
  static const brandSoft = Color(0xFFE6F1F8);
  static const onBrand = Color(0xFFFFFFFF);
  static const ink = Color(0xFF12222D);
  static const ink2 = Color(0xFF516472);
  static const ground = Color(0xFFF6F8F9);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFDFE6EA);
  static const fieldLine = Color(0xFF7D919E);
  static const ok = Color(0xFF15803D);
  static const okSoft = Color(0xFFE7F5EC);
  static const wait = Color(0xFFA65308);
  static const waitSoft = Color(0xFFFDF1DD);
  static const bad = Color(0xFFC22525);
  static const badSoft = Color(0xFFFCEBEA);

  // Second colour of our pictures, beside ink; on white when it is asleep.
  static const picture2 = Color(0xFF5B9CC4);
  static const asleep = Color(0xFFB4C0C8);
  static const camera = Color(0xFF000000);

  /// Said in the styles of the theme and the buttons: they do not inherit it.
  static const font = 'Roboto';

  // Text (DESIGN.md §3): read at arm's length, in the sun.
  static const text = 18.0;
  static const textSmall = 16.0;
  static const title = 24.0;
  static const number = 32.0;

  // Spaces and corners.
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 24.0;
  static const radius = 14.0;

  // A finger with a glove.
  static const touch = 64.0;
  static const mainButton = 72.0;
  static const shutter = 88.0;
  static const icon = 28.0;
  static const bigIcon = 52.0;
  static const hugeIcon = 96.0;
  static const picture = 120.0;
  static const square = 104.0;
}

/// The colour of a button of the home page: one for each, always the same.
/// [light] is the second colour of its picture.
enum Tone {
  work(Color(0xFF0C5C80), Color(0xFF9CC9E0)),
  delivery(Color(0xFF17713A), Color(0xFFA5DBB9)),
  problem(Color(0xFFB3261E), Color(0xFFFFFFFF)),
  paper(Color(0xFF7C4A03), Color(0xFFF1CF9B)),
  team(Color(0xFF3D4A9B), Color(0xFFBAC2F2));

  const Tone(this.color, this.light);
  final Color color;
  final Color light;
}
