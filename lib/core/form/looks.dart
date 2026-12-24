import '../api/models/start_answer.dart';
import '../l10n/app_localizations.dart';
import '../l10n/languages.dart';
import '../ui/pictures.dart';

/// How a trade or an article of the company is shown: the server gives the
/// picture (SV12), the phone the language.
extension CompanyLooks on L10n {
  /// The name of a trade in the language of the screen, else as it is written.
  String tradeName(StartAnswer? start, String trade) {
    final look = start?.tradeLooks[trade];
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
}

Pic tradePic(StartAnswer? start, String trade) =>
    Pic.named(start?.tradeLooks[trade]?.picture, otherwise: Pic.labour);

Pic workPic(Article article) => Pic.named(article.picture, otherwise: Pic.work);
