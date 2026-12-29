import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../entries/entry_draft.dart';
import '../l10n/app_localizations.dart';
import '../ui/cards.dart';
import '../ui/tokens.dart';
import 'entry_action.dart';
import 'entry_form.dart';

/// « Écrire (facultatif) » (T390): everything that a keyboard can add, on one
/// closed line at the end of the page. The photo or the voice says the same,
/// and the office reads the number on the photo.
class WriteField extends ConsumerStatefulWidget {
  const WriteField({required this.form, this.also = const {}, super.key});

  final EntryKind form;
  final Set<Written> also;

  @override
  ConsumerState<WriteField> createState() => _WriteFieldState();
}

class _WriteFieldState extends ConsumerState<WriteField> {
  /// What was written before is never hidden: a draft or a correction opens it.
  late bool _open;

  @override
  void initState() {
    super.initState();
    final d = ref.read(entryFormProvider(widget.form)).requireValue.draft;
    _open = d.note != null || d.partyName != null || d.paperRef != null;
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    if (!_open) {
      return HyCard(
        onTap: () => setState(() => _open = true),
        child: Row(
          spacing: Hy.s3,
          children: [
            const Icon(Icons.edit_outlined, size: Hy.icon, color: Hy.ink2),
            Expanded(child: Text(words.writeOptional)),
            const Icon(Icons.expand_more, size: Hy.icon, color: Hy.ink2),
          ],
        ),
      );
    }
    final provider = entryFormProvider(widget.form);
    final draft = ref.watch(provider).requireValue.draft;
    final change = ref.read(provider.notifier).change;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Hy.s3,
      children: [
        // The order already names its supplier.
        if (widget.also.contains(Written.supplier) &&
            draft.arrival.orderId == null)
          WordsCard(
            key: ValueKey('supplier-${draft.id}'),
            label: words.supplier,
            value: draft.partyName,
            onChanged: (v) => change((d) => d.copyWith(partyName: () => v)),
          ),
        if (widget.also.contains(Written.paperRef))
          WordsCard(
            key: ValueKey('ref-${draft.id}'),
            label: words.deliveryRef,
            value: draft.paperRef,
            onChanged: (v) => change((d) => d.copyWith(paperRef: () => v)),
          ),
        WordsCard(
          key: ValueKey('note-${draft.id}'),
          label: words.note,
          value: draft.note,
          lines: 4,
          onChanged: (v) => change((d) => d.copyWith(note: () => v)),
        ),
      ],
    );
  }
}
