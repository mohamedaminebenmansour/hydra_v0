import 'package:material_ui/material_ui.dart';

import 'pictures.dart';
import 'tokens.dart';

/// How far an entry has gone.
enum Reached { phone, office, accepted, refused }

/// Phone, office, answer: the road of an entry, understood without reading. It
/// runs in the direction of the language.
class StepsTrack extends StatelessWidget {
  const StepsTrack({required this.reached, super.key});

  final Reached reached;

  @override
  Widget build(BuildContext context) {
    final atOffice = reached != Reached.phone;
    final (answer, answerColor) = switch (reached) {
      Reached.accepted => (Pic.yes, Hy.ok),
      Reached.refused => (Pic.no, Hy.bad),
      _ => (Pic.yes, Hy.asleep),
    };
    return Row(
      spacing: Hy.s2,
      children: [
        _stop(Pic.phone, atOffice ? Hy.ok : Hy.wait),
        _road(atOffice ? Hy.ok : Hy.line),
        _stop(Pic.office, atOffice ? Hy.ok : Hy.asleep),
        _road(answerColor == Hy.asleep ? Hy.line : answerColor),
        _stop(answer, answerColor),
      ],
    );
  }

  Widget _stop(Pic pic, Color color) =>
      Picture(pic, color: color, light: color);

  Widget _road(Color color) => Expanded(
    child: Container(
      height: Hy.s2,
      decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    ),
  );
}
