import '../../core/api/models/his_work.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';

/// The words of « Mon travail, mon argent » (T383).
extension HisWorkWords on L10n {
  String hisNextSaid(String code) => switch (code) {
    'PAYMENT' => hisNextPayment,
    'CHECK_PAPER' => hisNextCheckPaper,
    'PAY' => hisNextPay,
    'MAKE_PAPER' => hisNextMakePaper,
    'ROCK' => hisNextRock,
    _ => hisNextWork,
  };

  String hisHolder(String holder) => switch (holder) {
    'CLIENT' => hisHolderClient,
    'HIM' => hisHolderHim,
    _ => hisHolderOffice,
  };

  String hisRow(String code, {required bool pricesHt}) => switch (code) {
    'WORKS' => pricesHt ? hisRowWorksHt : hisRowWorks,
    'VAT' => hisRowVat,
    'WORKS_TTC' => hisRowWorksTtc,
    'RETENTION' => hisRowRetention,
    'SUPPLIED' => hisRowSupplied,
    'PAID_FOR_HIM' => hisRowPaidFor,
    'LATE' => hisRowLate,
    'DUE' => hisRowDue,
    'PAID' => hisRowPaid,
    'IN_PROGRESS' => hisRowProgress,
    'ADVANCE_OPEN' => hisRowAdvance,
    'LEFT' => hisRowLeft,
    _ => code,
  };

  String hisTakenSaid(HisTaken taken) => switch (taken.kind) {
    'PAYMENT' => hisTakenPayment,
    'LATE' => hisTakenLate,
    'BEFORE' => hisTakenBefore,
    _ => taken.what == null ? hisTakenThing : own(taken.what!),
  };

  /// Null for an ordinary payment: nothing more to say.
  String? hisPaidSaid(String state) => switch (state) {
    'IN_PROGRESS' => hisPaidProgress,
    'OPENING' => hisPaidBefore,
    'GIVEN_BACK' => hisPaidBack,
    _ => null,
  };

  String measured(num amount, String? unit) =>
      unit == null ? number(amount) : own('${number(amount)} $unit');
}
