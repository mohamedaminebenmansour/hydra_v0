import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../capture/captured.dart';
import '../l10n/app_localizations.dart';
import '../l10n/dates.dart';

/// What a photo proves (T392), in the words of the office: its hour, that the
/// app took it, where the phone was. No position, or a false one, is said and
/// never stops anything.
class PhotoProof extends StatelessWidget {
  const PhotoProof({
    required this.at,
    required this.position,
    this.searching = false,
    super.key,
  });

  final DateTime at;
  final PhonePosition? position;

  /// The phone still looks for its position.
  final bool searching;

  /// The sentence of `common/PhotoProof` of the server, without the hour when
  /// HYDRA had it: « Mes envois » says that beside.
  static String words(L10n words, DateTime at, PhonePosition? position) {
    final here = at.toLocal();
    return [
      words.proofApp(
        DateFormat('dd/MM/yyyy', 'fr').format(here),
        words.hour(here),
      ),
      switch (position) {
        null => words.proofNone,
        PhonePosition(mocked: true) => words.proofFalse,
        final p => words.proofNear(p.accuracyM.ceil().clamp(1, 1 << 30)),
      },
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Text(
      searching && position == null
          ? l10n.positionSearch
          : words(l10n, at, position),
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}
