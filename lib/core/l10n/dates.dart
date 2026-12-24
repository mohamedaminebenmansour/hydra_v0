import 'package:intl/intl.dart';

import 'app_localizations.dart';

/// Hours and days with the digits of Tunisia (0 to 9), in Arabic too.
extension Dates on L10n {
  String hour(DateTime at) => _western(DateFormat.Hm(localeName)).format(at);

  String dayAndHour(DateTime at) =>
      _western(DateFormat.MMMEd(localeName).add_Hm()).format(at);

  String dayOnly(DateTime at) =>
      _western(DateFormat.MMMEd(localeName)).format(at);

  /// The digits and the comma of Tunisia, in Arabic too.
  String number(num value) => NumberFormat.decimalPattern(
    localeName == 'ar' ? 'fr' : localeName,
  ).format(value);

  /// Between the units and the decimals, on the number keys.
  String get comma => localeName == 'en' ? '.' : ',';

  /// « 1 250,5 TND »; with [sign], « +300 TND » for money that comes in. In
  /// Arabic the marks keep the sign before its number.
  String money(num amount, {bool sign = false}) {
    final digits = '${sign && amount > 0 ? '+' : ''}${number(amount)}';
    final said = localeName == 'ar' ? '\u2066$digits\u2069' : digits;
    return '$said $currency';
  }

  static DateFormat _western(DateFormat format) =>
      format..useNativeDigits = false;
}
