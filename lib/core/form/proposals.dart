import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../entries/entry_draft.dart';
import '../l10n/app_localizations.dart';
import '../l10n/dates.dart';
import '../l10n/languages.dart';
import '../session/providers.dart';
import '../ui/cards.dart';
import '../ui/number_pad.dart';
import '../ui/pick_sheet.dart';
import 'entry_form.dart';

/// The article of the last time, always shown: a mistake here changes a bill.
class ArticleField extends ConsumerWidget {
  const ArticleField({required this.form, super.key});

  final EntryKind form;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final state = ref.watch(entryFormProvider(form)).requireValue;
    final site = ref.watch(startProvider).value?.site(state.draft.siteId);
    final articles = site?.articles ?? const [];
    if (articles.isEmpty) return const SizedBox.shrink();
    final article = site!.article(state.draft.articleId);
    return PickCard(
      label: words.article,
      value: article == null ? null : words.own(article.label),
      hint: article == null
          ? words.articleChoose
          : state.proposed
          ? words.articleSame
          : words.change,
      onTap: () async {
        final chosen = await pickOne(
          context,
          title: words.articleChoose,
          searchLabel: words.search,
          choices: [
            for (final a in articles)
              Choice(a, words.own(a.label), words.own(a.lot)),
          ],
        );
        if (chosen == null) return;
        ref
            .read(entryFormProvider(form).notifier)
            .change(
              (d) => d.copyWith(
                articleId: () => chosen.id,
                unit: () => chosen.unit,
              ),
            );
      },
    );
  }
}

/// The number of an entry, with the keys of the app.
class NumberField extends ConsumerWidget {
  const NumberField({
    required this.form,
    required this.label,
    required this.value,
    required this.onChanged,
    this.unit,
    super.key,
  });

  final EntryKind form;
  final String label;
  final String? unit;
  final num? Function(EntryDraft draft) value;
  final EntryDraft Function(EntryDraft draft, num? value) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final provider = entryFormProvider(form);
    final draft = ref.watch(provider).requireValue.draft;
    return NumberPad(
      // Another entry begins with its own number.
      key: ValueKey('number-${draft.id}'),
      label: label,
      value: value(draft),
      unit: unit,
      comma: words.comma,
      eraseLabel: words.erase,
      onChanged: (v) =>
          ref.read(provider.notifier).change((d) => onChanged(d, v)),
    );
  }
}
