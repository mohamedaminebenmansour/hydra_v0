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

  /// « 825,500 TND », as on the paper of the office: a sum that is not whole
  /// has its three millimes. A whole one stays short: « 300,000 » would be read
  /// as three hundred thousand.
  String exactMoney(num amount) {
    if (amount == amount.roundToDouble()) return money(amount);
    final digits = NumberFormat.decimalPatternDigits(
      locale: localeName == 'ar' ? 'fr' : localeName,
      decimalDigits: 3,
    ).format(amount);
    final said = localeName == 'ar' ? '\u2066$digits\u2069' : digits;
    return '$said $currency';
  }

  static DateFormat _western(DateFormat format) =>
      format..useNativeDigits = false;
}
