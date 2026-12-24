import 'package:intl/intl.dart' show Bidi;

import 'app_localizations.dart';

/// The languages of the app, each by its own name: a person who reads only
/// one of them must find it.
const languages = {'ar': 'العربية', 'fr': 'Français', 'en': 'English'};

/// Words that the company wrote (site, article, supplier) are not in the
/// language of the screen. Alone in a line of the other direction,
/// « 1.1 — Tuyau » becomes « Tuyau — 1.1 »: the two marks around keep its order.
extension CompanyWords on L10n {
  static const _open = '\u2068';
  static const _close = '\u2069';

  String own(String text) {
    final rightToLeft = localeName == 'ar';
    final mixed = rightToLeft ? Bidi.hasAnyLtr(text) : Bidi.hasAnyRtl(text);
    return mixed ? '$_open$text$_close' : text;
  }
}
