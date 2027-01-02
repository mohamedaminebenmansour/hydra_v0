import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/l10n/dates.dart';
import 'package:hydra_v0/core/l10n/languages.dart';

void main() {
  final fr = lookupL10n(const Locale('fr'));
  final ar = lookupL10n(const Locale('ar'));
  final en = lookupL10n(const Locale('en'));

  test('each language of the switch has its texts, and French is first', () {
    final said = {for (final l in L10n.supportedLocales) l.languageCode};
    expect(said, languages.keys.toSet());
    // A phone in another language opens in French.
    expect(L10n.supportedLocales.first.languageCode, 'fr');
  });

  test('words of the company keep their order in the other direction', () {
    const article = '1.1 — Tuyau DN110';
    expect(fr.own(article), article);
    expect(en.own(article), article);
    expect(ar.own(article), '\u2068$article\u2069');
    expect(ar.own('حظيرة'), 'حظيرة');
    expect(fr.own('حظيرة 5'), '\u2068حظيرة 5\u2069');
  });

  test('numbers: the digits of Tunisia everywhere, the comma by language', () {
    expect((fr.number(48.5), fr.comma), ('48,5', ','));
    expect((ar.number(48.5), ar.comma), ('48,5', ','));
    expect((en.number(48.5), en.comma), ('48.5', '.'));
    expect(fr.money(300, sign: true), '+300 TND');
    expect(ar.money(-45.5), contains('\u2066-45,5\u2069'));
  });

  test(
    'a sum of his account has its three millimes, like the office paper',
    () {
      expect(fr.exactMoney(825.5), '825,500 TND');
      expect(fr.exactMoney(1250.526), '1\u202f250,526 TND');
      expect(fr.exactMoney(-57.5), '-57,500 TND');
      expect(fr.exactMoney(300), '300 TND');
      expect(en.exactMoney(825.5), '825.500 TND');
      expect(ar.exactMoney(825.5), contains('\u2066825,500\u2069'));
    },
  );
}
