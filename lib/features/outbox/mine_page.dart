import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/capture/captured.dart';
import '../../core/capture/photo_image.dart';
import '../../core/entries/entry.dart';
import '../../core/entries/entry_draft.dart';
import '../../core/entries/entry_place.dart';
import '../../core/entries/entry_state.dart';
import '../../core/entries/need_facts.dart';
import '../../core/entries/providers.dart';
import '../../core/entries/team_line.dart';
import '../../core/form/entry_action.dart';
import '../../core/form/photo_proof.dart';
import '../../core/form/rock_field.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/session/heard_voices.dart';
import '../../core/session/providers.dart';
import '../../core/sync/providers.dart';
import '../../core/ui/cards.dart';
import '../../core/ui/photo_page.dart';
import '../../core/ui/photos.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/status.dart';
import '../../core/ui/steps.dart';
import '../../core/ui/tokens.dart';
import 'delivery_card.dart';
import 'entry_states.dart';
import 'message_card.dart';
import 'news_card.dart';
import 'refusal_card.dart';

/// Mes envois: every entry has a state, from the phone to the answer (U2).
class MinePage extends ConsumerWidget {
  const MinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final entries = ref.watch(myEntriesProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: PicTitle(pic: Pic.sent, label: words.tabMine),
        actions: [
          if (ref.watch(leftForMeProvider).isNotEmpty)
            TextButton.icon(
              onPressed: () => context.push('/left'),
              icon: const Picture(Pic.listen, size: Hy.icon, ground: Hy.ground),
              label: Text(words.leftShort),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider.notifier).now(byPerson: true),
        child: entries.isEmpty
            ? ListView(
                padding: const EdgeInsets.only(top: Hy.picture),
                children: [EmptyState(pic: Pic.sent, text: words.noEntries)],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(Hy.s4),
                itemCount: entries.length + 1,
                itemBuilder: (_, i) => i == 0
                    ? const NewsCard()
                    : Padding(
                        padding: const EdgeInsets.only(bottom: Hy.s3),
                        child: EntryCard(entry: entries[i - 1]),
                      ),
              ),
      ),
    );
  }
}

class EntryCard extends ConsumerWidget {
  const EntryCard({required this.entry, super.key});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final text = Theme.of(context).textTheme;
    final photo = entry.media
        .where((m) => m.kind == MediaKind.photo && m.path != null)
        .firstOrNull;
    final refused = entry.state == EntryState.refused;
    final action = _action(ref);
    final title = _title(ref, words);
    final detail = [
      // The amount of a request is already in its title.
      if (entry.draft.kind != EntryKind.money) entry.result,
      // A problem already has its note in its title.
      if (!title.contains(entry.draft.note ?? '')) entry.draft.note,
    ].whereType<String>().firstOrNull;
    return HyCard(
      lineColor: refused ? Hy.bad : Hy.line,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Hy.s3,
        children: [
          Row(
            spacing: Hy.s3,
            children: [
              if (photo != null) _thumb(context, words, photo),
              if (action != null)
                Picture(action.pic, size: Hy.bigIcon, color: action.tone.color),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    Text(
                      _when(words, entry.draft.capturedAt.toLocal()),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (refused || entry.state == EntryState.stopped)
            RefusalCard(entry: entry)
          else if (detail != null)
            Text(words.own(detail)),
          if (entry.draft.kind.isMessage) MessageCard(entry: entry),
          if (entry.answer.delivery case final d?) DeliveryCard(answer: d),
          // On a refused one, the reason and « Corriger » come first.
          if (photo != null && !refused && entry.state != EntryState.stopped)
            PhotoProof(
              at: entry.draft.capturedAt,
              position: entry.draft.position,
            ),
          if (_seen(words) case final seen?) Text(seen, style: text.bodySmall),
          StepsTrack(reached: _reached),
          EntryStates(entry: entry),
          EntryButtons(entry: entry, action: action),
        ],
      ),
    );
  }

  /// Sent: it is seen, never taken again.
  Widget _thumb(BuildContext context, L10n words, EntryMedia photo) =>
      PhotoThumb(
        image: photoImage(photo.path),
        label: words.photo,
        size: Hy.touch,
        openLabel: words.photoSee,
        onOpen: () => unawaited(
          seePhoto(
            context,
            photoImage(photo.path),
            proof: PhotoProof.words(
              words,
              entry.draft.capturedAt,
              entry.draft.position,
            ),
          ),
        ),
      );

  /// Somebody at the office looked at it: the person sees who (T373). A message
  /// says it in its own words.
  String? _seen(L10n words) {
    final (by, at) = (entry.decidedBy, entry.decidedAt);
    return by == null || at == null || entry.draft.kind.isMessage
        ? null
        : words.seenBy(words.own(by), _when(words, at.toLocal()));
  }

  /// The form of this kind of entry; a paper and a ticket share theirs.
  EntryAction? _action(WidgetRef ref) {
    final kind = entry.draft.kind == EntryKind.paper
        ? EntryKind.cash
        : entry.draft.kind;
    return ref.watch(actionsProvider).where((a) => a.kind == kind).firstOrNull;
  }

  Reached get _reached => switch (entry.state) {
    EntryState.saved || EntryState.stopped => Reached.phone,
    EntryState.sent => Reached.office,
    EntryState.accepted => Reached.accepted,
    EntryState.refused => Reached.refused,
  };

  /// « Pose PEHD DN110 · 48 ml », « Ticket · 85 TND », « Livraison ».
  String _title(WidgetRef ref, L10n words) {
    final d = entry.draft;
    final site = ref.watch(startProvider).value?.site(d.siteId);
    final name =
        (d.kind == EntryKind.money ? null : entry.articleLabel) ??
        site?.article(d.articleId)?.label ??
        switch (d.kind) {
          EntryKind.work => words.work,
          EntryKind.delivery => words.delivery,
          EntryKind.problem => words.problem,
          EntryKind.cash => words.ticket,
          EntryKind.paper => switch (d.paperKind) {
            'INVOICE' => words.invoice,
            'DELIVERY' => words.deliveryNote,
            _ => words.paper,
          },
          EntryKind.team => words.team,
          EntryKind.day => words.evening,
          EntryKind.proposal => words.subAnswer,
          EntryKind.money => words.askMoney,
          EntryKind.message || EntryKind.shared => words.say,
          EntryKind.reply => words.replyMine,
          EntryKind.need || EntryKind.took => switch (d.need) {
            final need? when need.words != null => need.words!,
            NeedFacts(kind: NeedKind.machine) => words.needMachine,
            NeedFacts(kind: NeedKind.people) => words.needPeople,
            _ => words.needOther,
          },
        };
    return [
      if (d.kind == EntryKind.need) words.need,
      if (d.kind == EntryKind.took) words.needTook,
      words.own(name),
      if (d.place case final place? when place.name.isNotEmpty)
        if (place.rock case final side?) ...[
          words.rock(side),
          words.own(place.name),
        ] else
          words.own([place.name, ?_placeStep(words, place)].join(', ')),
      if (d.partyName ?? d.said.speaker?.label case final party?)
        words.own(party),
      if (d.kind == EntryKind.team) ...[
        // Only machines may be said (T355).
        if ((d.quantity ?? d.team.people) > 0 || d.machines.isEmpty)
          words.people((d.quantity ?? d.team.people).round()),
        if (d.machines.isNotEmpty) words.machinesSaid(d.machines.length),
      ] else if (d.quantity != null)
        words.own('${words.number(d.quantity!)}\u00A0${d.unit ?? ''}'.trim()),
      if (d.amount != null) words.money(d.amount!),
    ].whereType<String>().join(' · ');
  }

  /// The step of a piece is a code; the one of a line, words of the company.
  static String? _placeStep(L10n words, EntryPlace place) =>
      switch (place.step) {
        'STEEL' => words.stepSteel,
        'FORM' => words.stepForm,
        'POUR' => words.stepPour,
        'DONE' => words.stepDone,
        final step => step,
      };

  String _when(L10n words, DateTime at) {
    final time = words.hour(at);
    final now = DateTime.now();
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(at.year, at.month, at.day)).inDays;
    if (days == 0) return words.todayAt(time);
    if (days == 1) return words.yesterdayAt(time);
    return words.dayAndHour(at);
  }
}
