import 'package:material_ui/material_ui.dart';

import '../../core/ui/tokens.dart';

/// « + Ajouter… », on the whole width.
class AddButton extends StatelessWidget {
  const AddButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size.fromHeight(Hy.touch),
      textStyle: const TextStyle(
        fontFamily: Hy.font,
        fontSize: Hy.text,
        fontWeight: FontWeight.w700,
      ),
    ),
    icon: const Icon(Icons.add),
    label: Text(label),
  );
}
