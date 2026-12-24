import 'package:intl/intl.dart';

import 'app_localizations.dart';

/// Hours and days with the digits of Tunisia (0 to 9), in Arabic too.
extension Dates on L10n {
  String hour(DateTime at) => _western(DateFormat.Hm(localeName)).format(at);

  String dayAndHour(DateTime at) =>
      _western(DateFormat.MMMEd(localeName).add_Hm()).format(at);

  String dayOnly(DateTime at) =>
      _western(DateFormat.MMMEd(localeName)).format(at);

  /// « 1 250,5 TND »; with [sign], « +300 TND » for money that comes in.
  String money(num amount, {bool sign = false}) {
    final digits = NumberFormat.decimalPattern(
      localeName == 'ar' ? 'fr' : localeName,
    ).format(amount);
    return '${sign && amount > 0 ? '+' : ''}$digits $currency';
  }

  static DateFormat _western(DateFormat format) =>
      format..useNativeDigits = false;
}
