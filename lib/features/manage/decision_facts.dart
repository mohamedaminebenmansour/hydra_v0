import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/manage_answer.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/ui/photo_page.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'manage_controller.dart';
import 'manage_words.dart';
import 'server_photo.dart';

/// What a payment, an order or a request says. [short]: in front of « Oui ».
class StepFacts extends StatelessWidget {
  const StepFacts(this.step, {this.short = false, super.key});

  final ManageStep step;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    String? own(String? said) =>
        said == null || said.isEmpty ? null : words.own(said);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s2,
      children: [
        Text(
          [words.stepType(step.type), ?own(step.site)].join(' · '),
          style: text.bodySmall,
        ),
        if (step.amount case final amount?)
          Text(
            words.exactMoney(amount),
            style: const TextStyle(
              fontSize: Hy.number,
              fontWeight: FontWeight.w700,
            ),
          ),
        if (own(step.who) case final who?) Text(who, style: text.titleMedium),
        if (!short) ...[
          if ([?own(step.what), ?own(step.invoice)] case final what
              when what.isNotEmpty)
            Text(what.join(' · ')),
          if (own(step.work) case final work?) Text(work),
          if (own(step.note) case final note?) Text(note),
          Text(
            [
              if (step.askedBy case final who?)
                words.manageAskedBy(words.own(who)),
              if (step.since case final since?)
                words.dayAndHour(since.toLocal()),
            ].join(' · '),
            style: text.bodySmall,
          ),
        ],
        if (step.insteadOf case final who?)
          StatusChip(
            label: words.manageInsteadOf(words.own(who)),
            tone: StatusTone.wait,
            icon: Icons.person_outline,
          ),
        if (step.late && !short)
          StatusChip(label: words.manageIsLate, tone: StatusTone.bad),
        for (final code in step.looks)
          StatusChip(
            label: words.look(code),
            tone: StatusTone.wait,
            icon: Icons.warning_amber,
          ),
        if (!short && step.lines.isNotEmpty) _Lines(step.lines),
        if (!short && step.photo)
          _Paper(step.id)
        else if (!short && step.paper)
          Text(words.managePaperOffice, style: text.bodySmall),
      ],
    );
  }
}

/// What the site did, where, and what it gives in each article.
class WorkFacts extends StatelessWidget {
  const WorkFacts(this.work, {this.short = false, super.key});

  final ManageWork work;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final title = [
      if (work.step case final step?) words.own(step),
      if (work.line case final line?) words.own(line),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s2,
      children: [
        Text(words.own(work.site), style: text.bodySmall),
        if (title.isNotEmpty) Text(title.join(' · '), style: text.titleMedium),
        if (work.metres != null || work.where != null)
          Text(
            [
              if (work.metres case final m?) '${words.number(m)} m',
              if (work.where case final where?) words.own(where),
            ].join(' · '),
          ),
        for (final line in work.articles)
          Text(words.line(line), style: text.titleMedium),
        if (work.team case final team?) Text(words.manageBy(words.own(team))),
        if (!short) ...[
          if (work.note case final note? when note.isNotEmpty)
            Text(words.own(note)),
          Text(
            [
              if (work.who case final who?) words.own(who),
              words.dayAndHour(work.at.toLocal()),
            ].join(' · '),
            style: text.bodySmall,
          ),
          if (work.photos.isNotEmpty) _Photos(work.photos),
        ],
        // The checks are sentences of the server, in French.
        for (final said in work.says)
          StatusChip(
            label: words.own(said),
            tone: StatusTone.wait,
            icon: Icons.warning_amber,
          ),
      ],
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos(this.ids);

  final List<String> ids;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Hy.square,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: ids.length,
      separatorBuilder: (_, _) => const SizedBox(width: Hy.s2),
      itemBuilder: (context, i) => ServerPhoto(
        path: photoPath(ids[i]),
        size: Hy.square,
        onOpen: (image) => unawaited(seePhoto(context, image)),
      ),
    ),
  );
}

/// The lines of an order: all of them can be read before the decision.
class _Lines extends StatefulWidget {
  const _Lines(this.lines);

  final List<OrderedLine> lines;

  @override
  State<_Lines> createState() => _LinesState();
}

class _LinesState extends State<_Lines> {
  static const _few = 4;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final all = _all || widget.lines.length <= _few;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Hy.s1,
      children: [
        for (final line in widget.lines.take(all ? widget.lines.length : _few))
          Text(words.line(line)),
        if (!all)
          TextButton(
            onPressed: () => setState(() => _all = true),
            child: Text(words.manageAllLines(widget.lines.length)),
          ),
      ],
    );
  }
}

class _Paper extends ConsumerWidget {
  const _Paper(this.step);

  final String step;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OutlinedButton.icon(
    onPressed: () async {
      // Kept alive until the whole page is open.
      final read = ref.listenManual(
        managePictureProvider(paperPath(step)),
        (_, _) {},
      );
      final bytes = await ref.read(
        managePictureProvider(paperPath(step)).future,
      );
      if (context.mounted) {
        await seePhoto(context, bytes == null ? null : MemoryImage(bytes));
      }
      read.close();
    },
    icon: const Icon(Icons.description_outlined),
    label: Text(L10n.of(context).managePaper),
  );
}
