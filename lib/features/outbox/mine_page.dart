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
              if (photo != null)
                PhotoThumb(
                  image: photoImage(photo.path),
                  label: words.photo,
                  size: Hy.touch,
                  openLabel: words.photoSee,
                  // Sent: it is seen, never taken again.
                  onOpen: photo.path == null
                      ? null
                      : () => unawaited(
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
                ),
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
          _States(entry: entry),
          _EntryButtons(entry: entry, action: action),
        ],
      ),
    );
  }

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

class _States extends StatelessWidget {
  const _States({required this.entry});

  final Entry entry;

  /// Where the money that was asked is.
  String? _step(L10n words) => switch (entry.answer.step) {
    'DRAFT' => words.moneyGranted,
    'IN_TRANSIT' => words.moneyComing,
    'POSTED' => words.moneyGot,
    'VOID' => words.moneyCancelled,
    // A request: in French the office also says who has it.
    'DECIDE' => _office(words) ?? words.needDecide,
    'SERVE' => _office(words) ?? words.needServe,
    'ORDER_VISA' => _office(words) ?? words.needVisa,
    'ORDERED' => _office(words) ?? words.needOrdered,
    'DONE' => _office(words) ?? words.needDone,
    _ => null,
  };

  /// The words of the office are French; its codes are said in any language.
  String? _office(L10n words) =>
      words.localeName == 'fr' ? entry.stateLabel : null;

  /// A message is not accepted or refused: it is heard, then something is made
  /// of it.
  String? _message(L10n words) {
    if (entry.draft.kind == EntryKind.day) {
      return entry.state == EntryState.accepted ? words.dayClosed : null;
    }
    if (entry.draft.kind == EntryKind.reply) {
      return entry.state == EntryState.accepted ? words.replyGone : null;
    }
    final message = entry.answer.message;
    if (message == null ||
        (entry.state == EntryState.sent &&
            !message.heard &&
            message.asked == null)) {
      return entry.state == EntryState.sent && entry.draft.kind.isMessage
          ? words.messageSent
          : null;
    }
    return switch (entry.state) {
      EntryState.accepted => words.messageDone,
      EntryState.refused => words.messageClosed,
      EntryState.sent when message.asked != null => words.messageAsked,
      EntryState.sent => switch (message.heardBy) {
        final name? => words.messageHeardBy(words.own(name)),
        null => words.messageHeard,
      },
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final fromOffice = _message(words) ?? _step(words) ?? _office(words);
    final (label, tone, icon) = switch (entry.state) {
      EntryState.saved => (
        words.stateSaved,
        StatusTone.wait,
        Icons.phone_android,
      ),
      EntryState.sent => (fromOffice ?? words.stateSent, StatusTone.wait, null),
      EntryState.accepted => (
        fromOffice ?? words.stateAccepted,
        StatusTone.ok,
        null,
      ),
      EntryState.refused => (
        _message(words) ?? words.stateRefused,
        StatusTone.bad,
        null,
      ),
      EntryState.stopped => (
        words.stateStopped,
        StatusTone.bad,
        Icons.error_outline,
      ),
    };
    final waiting = entry.state == EntryState.saved ? 0 : entry.filesWaiting;
    return Wrap(
      spacing: Hy.s2,
      runSpacing: Hy.s1,
      children: [
        StatusChip(label: label, tone: tone, icon: icon),
        if (waiting > 0)
          StatusChip(
            label: words.filesWaiting(waiting),
            tone: StatusTone.wait,
            icon: Icons.photo_outlined,
          ),
        if (entry.hasStuckFile)
          StatusChip(label: words.filesStuck, tone: StatusTone.bad),
      ],
    );
  }
}

class _EntryButtons extends ConsumerWidget {
  const _EntryButtons({required this.entry, required this.action});

  final Entry entry;
  final EntryAction? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = L10n.of(context);
    final action = this.action;
    // A message closed by the office is said again, not corrected.
    final canCorrect =
        (entry.state == EntryState.refused && !entry.draft.kind.isMessage) ||
        entry.state == EntryState.stopped;
    if (canCorrect && action != null) {
      return _button(words.correct, Icons.edit, () async {
        final router = GoRouter.of(context);
        await ref.read(entryRepositoryProvider).beginCorrection(entry);
        await router.push(action.path);
      });
    }
    if (entry.hasStuckFile) {
      return _button(words.retry, Icons.refresh, () async {
        await ref.read(outboxProvider).retryFiles(entry.draft.id);
        await ref.read(syncProvider.notifier).now(byPerson: true);
      });
    }
    return const SizedBox.shrink();
  }

  Widget _button(String label, IconData icon, VoidCallback onPressed) =>
      FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(Hy.touch, Hy.touch),
          textStyle: const TextStyle(
            fontFamily: Hy.font,
            fontSize: Hy.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: Icon(icon),
        label: Text(label),
      );
}
