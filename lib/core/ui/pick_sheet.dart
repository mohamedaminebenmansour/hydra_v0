import 'package:material_ui/material_ui.dart';

import 'pictures.dart';
import 'tokens.dart';

class Choice<T> {
  const Choice(this.value, this.label, [this.detail, this.pic]);
  final T value;
  final String label;
  final String? detail;
  final Pic? pic;
}

/// A list to choose from, with a search when it is long. With [create], a
/// name that is not in the list can be added.
Future<T?> pickOne<T>(
  BuildContext context, {
  required String title,
  required String searchLabel,
  required List<Choice<T>> choices,
  Choice<T> Function(String typed)? create,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _PickSheet(
    title: title,
    searchLabel: searchLabel,
    choices: choices,
    create: create,
  ),
);

class _PickSheet<T> extends StatefulWidget {
  const _PickSheet({
    required this.title,
    required this.searchLabel,
    required this.choices,
    this.create,
  });

  final String title;
  final String searchLabel;
  final List<Choice<T>> choices;

  /// What was typed becomes a choice, when no choice has this name.
  final Choice<T> Function(String typed)? create;

  @override
  State<_PickSheet<T>> createState() => _PickSheetState<T>();
}

class _PickSheetState<T> extends State<_PickSheet<T>> {
  static const _longList = 8;
  String _typed = '';

  /// All the words typed, in any order: « dn110 pose » finds « Pose DN110 ».
  bool _matches(Choice<T> choice) {
    final text = '${choice.label} ${choice.detail ?? ''}'.toLowerCase();
    return _typed.toLowerCase().split(' ').every(text.contains);
  }

  @override
  Widget build(BuildContext context) {
    final create = widget.create;
    final isNew =
        create != null &&
        _typed.length > 1 &&
        !widget.choices.any(
          (c) => c.label.toLowerCase() == _typed.toLowerCase(),
        );
    final found = [
      ...widget.choices.where(_matches),
      if (isNew) create(_typed),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Hy.s4,
        Hy.s4,
        Hy.s4,
        MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s3,
        children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          if (create != null || widget.choices.length > _longList)
            TextField(
              onChanged: (typed) => setState(() => _typed = typed.trim()),
              decoration: InputDecoration(
                labelText: widget.searchLabel,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: found.length,
              itemBuilder: (context, i) => ListTile(
                minTileHeight: Hy.touch,
                contentPadding: EdgeInsets.zero,
                leading: switch (found[i].pic) {
                  final pic? => Picture(pic, size: Hy.bigIcon),
                  null => null,
                },
                title: Text(found[i].label),
                subtitle: (found[i].detail ?? '').isEmpty
                    ? null
                    : Text(found[i].detail!),
                onTap: () => Navigator.pop(context, found[i].value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
