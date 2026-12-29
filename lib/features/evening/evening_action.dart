import '../../core/entries/entry_draft.dart';
import '../../core/form/entry_action.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/pictures.dart';
import '../../core/ui/tokens.dart';
import 'evening_fields.dart';

/// Fin de journée: the person looks at what HYDRA received, then says « C'est
/// ça » (T374). It never waits: what is missing is said, and the day may be
/// closed all the same.
final eveningAction = EntryAction(
  kind: EntryKind.day,
  path: '/evening',
  pic: Pic.evening,
  tone: Tone.team,
  right: 'FIELD_CREATE',
  touches: 2,
  camera: false,
  position: false,
  // Beside « Équipe », for a server that knows it.
  onHome: false,
  daily: true,
  bare: true,
  label: (L10n words) => words.evening,
  sendLabel: (words) => words.eveningYes,
  fields: const EveningFields(),
);
