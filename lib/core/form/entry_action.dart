import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../entries/entry_draft.dart';
import '../l10n/app_localizations.dart';
import '../ui/tokens.dart';

/// One button of the home page that records a fact (docs/ADD-AN-ACTION.md).
@immutable
class EntryAction {
  const EntryAction({
    required this.kind,
    required this.path,
    required this.icon,
    required this.tone,
    required this.right,
    required this.touches,
    required this.label,
    required this.photoHint,
    required this.fields,
  });

  /// Names the form and its draft.
  final EntryKind kind;
  final String path;
  final IconData icon;
  final Tone tone;

  /// The right of HYDRA. Hiding a button protects nothing: the server refuses.
  final String right;

  /// From the home page to « Enregistré », usual case (DESIGN.md §2).
  final int touches;
  final String Function(L10n words) label;
  final String Function(L10n words) photoHint;

  /// What is asked beside photo, voice and note.
  final Widget fields;
}

/// Given by `app/actions.dart`.
final actionsProvider = Provider<List<EntryAction>>((ref) => const []);
