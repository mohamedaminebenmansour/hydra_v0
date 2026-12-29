import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../capture/photo_image.dart';
import '../capture/providers.dart';
import '../entries/entry_draft.dart';
import '../entries/providers.dart';
import '../l10n/app_localizations.dart';
import '../l10n/dates.dart';
import '../ui/buttons.dart';
import '../ui/cards.dart';
import '../ui/photos.dart';
import '../ui/pictures.dart';
import '../ui/status.dart';
import '../ui/tokens.dart';
import 'capture_page.dart';
import 'entry_action.dart';
import 'entry_form.dart';
import 'photo_before.dart';
import 'voice_tile.dart';

/// Camera, then one page with what the action asks and « Envoyer ».
class FormPage extends ConsumerStatefulWidget {
  const FormPage({required this.action, super.key});

  final EntryAction action;

  @override
  ConsumerState<FormPage> createState() => _FormPageState();
}

class _FormPageState extends ConsumerState<FormPage> {
  final _voice = GlobalKey<VoiceTileState>();

  /// Null until the draft is read: a draft with a photo opens on its page.
  bool? _camera;
  bool _sending = false;

  /// The person speaks: « Envoyer » stops the microphone, then sends.
  bool _speaking = false;

  EntryAction get action => widget.action;
  EntryFormNotifier get _form =>
      ref.read(entryFormProvider(action.kind).notifier);

  bool get _sendable =>
      ref.read(entryFormProvider(action.kind)).value?.canSend ?? false;

  void _openCamera() {
    setState(() => _camera = true);
    unawaited(_form.findPosition());
  }

  Future<void> _taken(String path, {required bool more}) async {
    await _form.addPhoto(path);
    if (mounted && !more) setState(() => _camera = false);
  }

  Future<void> _send() async {
    final words = L10n.of(context);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final entries = ref.read(entryRepositoryProvider);
    setState(() => _sending = true);
    final String id;
    try {
      await _voice.currentState?.stop();
      // The microphone gave nothing: there is nothing to send.
      if (!mounted || !_sendable) {
        if (mounted) setState(() => _sending = false);
        return;
      }
      id = await _form.send();
    } on Exception catch (e, stack) {
      final full = await ref.read(fileStoreProvider).isFull();
      if (!full) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: e, stack: stack, library: 'form'),
        );
      }
      messenger.showSnackBar(
        SnackBar(content: Text(full ? words.phoneFull : words.notSaved)),
      );
      if (mounted) setState(() => _sending = false);
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    router.go(action.after);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(words.saved),
          duration: const Duration(seconds: 5),
          persist: false,
          action: SnackBarAction(
            label: words.undo,
            onPressed: () async {
              if (await entries.undo(id)) {
                router.go(action.path);
              } else {
                messenger.showSnackBar(
                  SnackBar(content: Text(words.alreadyGone)),
                );
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(entryFormProvider(action.kind)).value;
    if (form == null) return const Scaffold();
    if (_camera == null) {
      _camera = action.camera && form.draft.isEmpty;
      if (action.position && form.draft.isEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_form.findPosition());
        });
      }
    }
    if (_camera!) {
      return CapturePage(
        hint: action.photoHint?.call(L10n.of(context)) ?? '',
        form: form,
        onTaken: _taken,
        onLeave: () => setState(() => _camera = false),
        before: action.kind == EntryKind.work ? PhotoBefore(form: form) : null,
      );
    }
    return _page(form);
  }

  Widget _page(EntryForm form) {
    final words = L10n.of(context);
    return Scaffold(
      appBar: AppBar(
        title: PicTitle(
          pic: action.pic,
          label: action.label(words),
          tone: action.tone,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Hy.s4),
        children: [
          for (final part in [
            // A shared voice always begins as a draft: nothing was left behind.
            if (form.restored && action.kind != EntryKind.shared)
              _RestoredBar(form: form, onAgain: _startAgain),
            if (action.voice) _voiceTile(form),
            if (action.camera) _photos(form, words),
            action.fields,
            if (action.voice || action.squares) _photos(form, words),
            if (!action.bare)
              WordsCard(
                key: ValueKey('note-${form.draft.id}'),
                label: words.note,
                value: form.draft.note,
                lines: 4,
                onChanged: (v) =>
                    _form.change((d) => d.copyWith(note: () => v)),
              ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: Hy.s3),
              child: part,
            ),
        ],
      ),
      bottomNavigationBar: _SendBar(
        help: form.canSend || _speaking
            ? null
            : form.draft.needsPlace
            ? words.placeNeeds
            : action.nothingYet?.call(words) ?? words.nothingYet,
        busy: _sending,
        label: _sendLabel(words, form),
        onSend: _send,
      ),
    );
  }

  /// « Jusqu'ici : 40 m, envoyer »: what was proposed is said by the button that
  /// sends it (T370).
  String _sendLabel(L10n words, EntryForm form) {
    final place = form.draft.place;
    return form.here && form.canSend && place?.toPk != null
        ? words.hereSend(
            words.placeMetres((place!.toPk! - place.fromPk!).round()),
          )
        : action.sendLabel?.call(words) ?? words.send;
  }

  Widget _photos(EntryForm form, L10n words) {
    final photos = form.draft.photos.toList();
    return PhotoSquares(
      images: [for (final p in photos) photoImage(p.path)],
      photoLabel: words.photo,
      addLabel: words.addPhoto,
      removeLabel: words.removePhoto,
      onAdd: form.canAddPhoto ? _openCamera : null,
      onRemove: (i) => _form.removeFile(photos[i].id),
      last: action.voice ? null : _voiceTile(form),
    );
  }

  Widget _voiceTile(EntryForm form) => VoiceTile(
    key: _voice,
    big: action.voice,
    recorded: form.draft.voice != null,
    onStart: _form.startVoice,
    onStop: _form.stopVoice,
    onRemove: () => _form.removeFile(form.draft.voice!.id),
    onSpeaking: (speaks) => setState(() => _speaking = speaks),
  );

  Future<void> _startAgain() async {
    await _form.startAgain();
    if (mounted && action.camera) _openCamera();
  }
}

class _RestoredBar extends StatelessWidget {
  const _RestoredBar({required this.form, required this.onAgain});

  final EntryForm form;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final time = words.hour(form.draft.capturedAt.toLocal());
    return NoticeBar(
      tone: StatusTone.wait,
      text: form.draft.correctsId == null
          ? words.draftOf(time)
          : words.correcting,
      action: form.draft.correctsId == null ? words.startAgain : null,
      onAction: form.draft.correctsId == null ? onAgain : null,
    );
  }
}

class _SendBar extends StatelessWidget {
  const _SendBar({
    required this.help,
    required this.busy,
    required this.label,
    required this.onSend,
  });

  /// What is missing; null when it can leave.
  final String? help;
  final bool busy;
  final String label;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.all(Hy.s4),
      child: Padding(
        // Above the keyboard: the button stays under the thumb.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Hy.s2,
          children: [
            if (help case final help?)
              Text(
                help,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            MainButton(
              label: label,
              pic: Pic.sent,
              sends: true,
              busy: busy,
              onPressed: help == null ? onSend : null,
            ),
          ],
        ),
      ),
    );
  }
}
