import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/models/manage_answer.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/form/behind_lock.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/photo_page.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/tokens.dart';
import 'decision_card.dart';
import 'manage_controller.dart';
import 'manage_words.dart';
import 'server_photo.dart';
import 'warning_card.dart';

/// Gestion (T382): what waits for this person, four figures, the photos of the
/// day. Two touches to decide, with internet only.
class ManagePage extends StatelessWidget {
  const ManagePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: PicTitle(pic: Pic.office, label: L10n.of(context).manageTitle),
    ),
    body: const BehindLock(child: _Management()),
  );
}

class _Management extends ConsumerStatefulWidget {
  const _Management();

  @override
  ConsumerState<_Management> createState() => _ManagementState();
}

class _ManagementState extends ConsumerState<_Management> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_read());
    });
  }

  Future<void> _read() => ref.read(manageControllerProvider.notifier).read();

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final page = ref.watch(manageProvider).value;
    final reading = ref.watch(manageControllerProvider);
    if (page == null) {
      return reading == Reading.offline
          ? EmptyState(icon: Icons.wifi_off, text: words.manageFirst)
          : const Center(child: CircularProgressIndicator());
    }
    final seen = ref.watch(manageSeenProvider).value;
    final cards = [
      for (final step in page.steps) DecisionCard.step(step),
      for (final work in page.works) DecisionCard.work(work),
    ];
    return RefreshIndicator(
      onRefresh: _read,
      child: ListView(
        padding: const EdgeInsets.all(Hy.s4),
        children: [
          if (reading == Reading.offline) ...[
            NoticeBar(
              text: words.manageOffline,
              tone: StatusTone.wait,
              icon: Icons.wifi_off,
            ),
            const SizedBox(height: Hy.s3),
          ],
          _Figures(page.figures),
          _Title(words.manageDecide),
          if (cards.isEmpty)
            NoticeBar(text: words.manageNothing, tone: StatusTone.ok),
          for (final card in cards) ...[card, const SizedBox(height: Hy.s3)],
          if (page.office > 0) Text(words.manageOffice(page.office)),
          if (page.warnings.isNotEmpty) ...[
            _Title(words.warnTitle),
            for (final w in page.warnings) ...[
              WarningCard(w),
              const SizedBox(height: Hy.s3),
            ],
          ],
          _Title(words.managePhotos),
          if (page.photos.isEmpty)
            Text(words.manageNoPhotos)
          else
            _Photos(page.photos),
          const SizedBox(height: Hy.s4),
          if (seen != null)
            Text(
              words.manageSeen(words.dayAndHour(seen.toLocal())),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Hy.s5, bottom: Hy.s3),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// Four at most, two on a line; the office calculated them.
class _Figures extends StatelessWidget {
  const _Figures(this.figures);

  static const _most = 4;
  final List<ManageFigure> figures;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final shown = [
      for (final f in figures)
        if (words.figure(f.code) case final label?) (f, label),
    ].take(_most).toList();
    return Column(
      spacing: Hy.s2,
      children: [
        for (var i = 0; i < shown.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Hy.s2,
              children: [
                for (final (f, label) in shown.skip(i).take(2))
                  Expanded(child: _Figure(f, label)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.figure, this.label);

  final ManageFigure figure;
  final String label;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final value = figure.code == 'BANKS'
        ? words.money(figure.value)
        : figure.of == null
        ? words.number(figure.value)
        : '${words.number(figure.value)} / ${words.number(figure.of!)}';
    return HyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: Hy.title,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One line that slides: a photo is read only when it comes on the screen.
class _Photos extends StatelessWidget {
  const _Photos(this.photos);

  final List<DayPhoto> photos;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Hy.picture,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: photos.length,
      separatorBuilder: (_, _) => const SizedBox(width: Hy.s2),
      itemBuilder: (context, i) => ServerPhoto(
        path: photoPath(photos[i].id),
        onOpen: (image) => unawaited(
          seePhoto(context, image, proof: _proof(context, photos[i])),
        ),
      ),
    ),
  );

  static String _proof(BuildContext context, DayPhoto photo) {
    final words = L10n.of(context);
    return [
      words.own(photo.site),
      if (photo.what case final what? when what.isNotEmpty) words.own(what),
      if (photo.who case final who?) words.own(who),
      words.dayAndHour(photo.at.toLocal()),
    ].join(' · ');
  }
}
