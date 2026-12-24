import 'package:intl/intl.dart';

import 'app_localizations.dart';

/// Hours and days with the digits of Tunisia (0 to 9), in Arabic too.
extension Dates on L10n {
  String hour(DateTime at) => _western(DateFormat.Hm(localeName)).format(at);

  String dayAndHour(DateTime at) =>
      _western(DateFormat.MMMEd(localeName).add_Hm()).format(at);

  static DateFormat _western(DateFormat format) =>
      format..useNativeDigits = false;
}
