import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../entries/entry_draft.dart';
import '../l10n/app_localizations.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';

/// What may be written beside the note, never asked (T390).
enum Written { supplier, paperRef }

/// One button of the home page that records a fact (docs/ADD-AN-ACTION.md).
@immutable
class EntryAction {
  const EntryAction({
    required this.kind,
    required this.path,
    required this.pic,
    required this.tone,
    required this.right,
    required this.touches,
    required this.label,
    required this.fields,
    this.photoHint,
    this.nothingYet,
    this.camera = true,
    this.voice = false,
    this.squares = false,
    this.position = true,
    this.onHome = true,
    this.daily = false,
    this.main = false,
    this.bare = false,
    this.writes = const {},
    this.sendLabel,
    this.after = '/',
  });

  /// Names the form and its draft.
  final EntryKind kind;
  final String path;
  final Pic pic;
  final Tone tone;

  /// The right of HYDRA. Hiding a button protects nothing: the server refuses.
  final String right;

  /// From the home page to « Enregistré », usual case (DESIGN.md §2).
  final int touches;
  final String Function(L10n words) label;

  /// Said under the camera.
  final String Function(L10n words)? photoHint;

  /// Said above « Envoyer » while it cannot be pressed.
  final String Function(L10n words)? nothingYet;

  /// False: no photo and no voice, the form opens at once.
  final bool camera;

  /// « Dire »: the form opens at once on a large microphone; a photo stays one
  /// touch away.
  final bool voice;

  /// The form opens at once, photos and voice wait under the questions.
  final bool squares;

  /// False: where the person stands says nothing here, so it is not asked.
  final bool position;

  /// False: opened from another page. The home page holds five.
  final bool onHome;

  /// Said once a day: a line under the five big buttons, still one touch.
  final bool daily;

  /// The first and largest button of the home page: « Dire » (T197).
  final bool main;

  /// No photo, no voice, no note: the page shows, and has one button.
  final bool bare;

  /// Offered under « Écrire (facultatif) », closed.
  final Set<Written> writes;

  /// Another word than « Envoyer » on the button.
  final String Function(L10n words)? sendLabel;

  /// The page shown after « Envoyer ».
  final String after;

  /// What is asked beside photo, voice and note.
  final Widget fields;
}

/// Given by `app/actions.dart`.
final actionsProvider = Provider<List<EntryAction>>((ref) => const []);
