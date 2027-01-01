import '../../core/api/models/manage_answer.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/languages.dart';
import '../../core/ui/pick_sheet.dart';
import '../../core/ui/pictures.dart';
import 'manage_controller.dart';

/// The codes of the server, in the language of the person. A code that this
/// version does not know gets a general sentence: nothing is hidden.
extension ManageWords on L10n {
  String look(String code) => switch (code) {
    'PROOF' => lookProof,
    'SOURCE' => lookSource,
    'INVOICE_GAP' => lookGap,
    'TWICE' => lookTwice,
    'RIB' => lookRib,
    'DELIVERY' => lookDelivery,
    'ADVANCE' => lookAdvance,
    'BOX' => lookBox,
    'OWN' => lookOwn,
    'VISAS' => lookVisas,
    'LIMIT' => lookLimit,
    _ => lookOther,
  };

  String needs(String why) => switch (why) {
    'TEAM' => manageNeedsTeam,
    'PHOTO' => manageNeedsPhoto,
    'REASON' => manageNeedsReason,
    _ => manageNeedsQuantity,
  };

  /// Null: a figure of a newer server, which this version cannot name.
  String? figure(String code) => switch (code) {
    'SILENT' => manageSilent,
    'WORKS' => manageWorksFigure,
    'LATE' => manageLate,
    'BANKS' => manageBanks,
    _ => null,
  };

  String stepType(StepType type) => switch (type) {
    StepType.payment => managePayment,
    StepType.order => manageOrder,
    StepType.request => manageRequest,
  };

  /// « Ciment · 20 sac × 15 TND »: the price is that of one unit.
  String line(OrderedLine line) {
    final count = '${number(line.quantity)} ${own(line.unit)}'.trim();
    final price = line.price;
    return '${own(line.label)} · '
        '${price == null ? count : '$count × ${money(price)}'}';
  }

  String result(DecisionResult result) => switch (result.what) {
    Decided.done => manageAccepted,
    Decided.changed => manageChanged,
    Decided.gone => manageGone,
    Decided.office => manageNeedsReason,
    Decided.offline => manageNotDecided,
    Decided.before || Decided.refused => own(result.said ?? manageGone),
  };

  /// The reasons of « Messages »: the person on site reads the same words.
  List<Choice<String>> reasons({required bool work}) => [
    if (work) Choice('PHOTO_UNCLEAR', refusePhoto, null, Pic.cam),
    Choice('QUANTITY', refuseQuantity, null, Pic.count),
    if (work) Choice('ARTICLE', refuseArticle, null, Pic.work),
    if (!work) Choice('AMOUNT', refuseAmount, null, Pic.money),
    Choice('PAPER_MISSING', refusePaper, null, Pic.paper),
    Choice('WRONG_SITE', refuseSite, null, Pic.site),
    Choice('ALREADY_SENT', refuseAlready, null, Pic.sent),
    Choice('CALL', refuseCall, null, Pic.phone),
  ];
}
