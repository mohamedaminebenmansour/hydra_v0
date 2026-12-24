import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../entries/entry_draft.dart';
import '../l10n/app_localizations.dart';
import '../session/providers.dart';
import '../ui/cards.dart';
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
      value: article?.label,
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
          choices: [for (final a in articles) Choice(a, a.label, a.lot)],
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
