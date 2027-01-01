import '../api/models/start_answer.dart';
import '../l10n/app_localizations.dart';
import '../l10n/languages.dart';
import '../ui/pic_choice.dart';
import '../ui/pictures.dart';

/// How a trade or an article of the company is shown: the server gives the
/// picture (SV12), the phone the language.
extension CompanyLooks on L10n {
  /// The name of a trade in the language of the screen, else as it is written.
  String tradeName(StartAnswer? start, String trade) =>
      tradeSaid(start?.tradeLooks[trade], trade);

  String tradeSaid(TradeLook? look, String trade) {
    final said = switch (localeName) {
      'ar' => look?.arabic,
      'en' => look?.english,
      _ => null,
    };
    return own(said ?? trade);
  }

  /// The kind of work of an article, for a person who does not read French.
  /// Null in French: its name already says it.
  String? workName(Article article) => localeName == 'fr'
      ? null
      : switch (workPic(article)) {
          Pic.layPipe => workLayPipe,
          Pic.dig => workDig,
          Pic.backfill => workBackfill,
          Pic.concrete => workConcrete,
          Pic.manhole => workManhole,
          Pic.valve => workValve,
          Pic.pump => workPump,
          Pic.test => workTest,
          _ => null,
        };

  /// The kinds of HYDRA in the language of the phone. A kind that this version
  /// does not know keeps the words of the office.
  PicWord problemWord(ProblemKind kind) => switch (kind.code) {
    'MATERIEL_MANQUANT' => PicWord(Pic.missing, problemMaterial),
    'PANNE_ENGIN' => PicWord(Pic.broken, problemMachine),
    'EQUIPE_ABSENTE' => PicWord(Pic.absent, problemTeam),
    'METEO' => PicWord(Pic.rain, problemWeather),
    'ACCES_TERRAIN' => PicWord(Pic.access, problemAccess),
    'ERREUR_PLAN' => PicWord(Pic.plan, problemPlan),
    'AUTRE' => PicWord(Pic.other, problemOther),
    _ => PicWord(Pic.other, own(kind.label)),
  };
}

Pic tradePic(StartAnswer? start, String trade) =>
    tradeLookPic(start?.tradeLooks[trade]);

Pic tradeLookPic(TradeLook? look) =>
    Pic.named(look?.picture, otherwise: Pic.labour);

Pic workPic(Article article) => Pic.named(article.picture, otherwise: Pic.work);
