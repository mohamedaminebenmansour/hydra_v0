import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/hydra_api.dart';
import '../api/models/money_answer.dart';
import '../api/models/places_answer.dart';
import '../api/models/sign_in_answer.dart';
import '../api/models/start_answer.dart';
import '../api/providers.dart';
import '../db/app_database.dart';
import '../db/providers.dart';
import 'kept_answers.dart';
import 'token_store.dart';

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());
final phoneNameProvider = Provider<Future<String> Function()>(
  (ref) => readPhoneName,
);

/// Read from the safe before the first screen, by `app/start.dart`.
final firstPersonProvider = Provider<SignedIn?>((ref) => null);

final sessionProvider = NotifierProvider<Session, SignedIn?>(Session.new);

class Session extends Notifier<SignedIn?> {
  @override
  SignedIn? build() => ref.watch(firstPersonProvider);

  /// Throws what [HydraApi.signIn] throws: the screen says it in words.
  Future<void> signIn(String email, String password, String? code) async =>
      _enter(
        await ref
            .read(hydraApiProvider)
            .signIn(
              email: email.trim(),
              password: password,
              code: code,
              phoneName: await ref.read(phoneNameProvider)(),
            ),
      );

  /// The same, with the code shown by the office. Its image says by itself
  /// that it is the one of a subcontractor; typed, it has two more digits.
  Future<void> signInWithCode(String officeCode, String? code) async {
    final api = ref.read(hydraApiProvider);
    final phone = await ref.read(phoneNameProvider)();
    final his =
        officeCode.startsWith(_hisImage) || officeCode.length == hisDigits;
    return _enter(
      his
          ? await api.signInHis(officeCode: officeCode, phoneName: phone)
          : await api.signInWithCode(
              officeCode: officeCode,
              code: code,
              phoneName: phone,
            ),
      his: his,
    );
  }

  static const _hisImage = 'HYDRA-ST-';
  static const hisDigits = 10;

  Future<void> _enter(SignInAnswer answer, {bool his = false}) => _set(
    SignedIn(
      personId: answer.personId,
      personName: answer.personName,
      token: answer.token,
      his: his,
    ),
  );

  /// The server refused the token: nothing on the phone is lost.
  Future<void> end() async {
    final person = state;
    if (person != null && !person.ended) await _set(person.end());
  }

  /// The entries stay on the phone and wait for the same person.
  Future<void> signOut() async {
    final person = state;
    await _set(null);
    if (person == null) return;
    try {
      await ref.read(hydraApiProvider).signOut(person.token, his: person.his);
    } on HydraUnreachable {
      // Without internet the phone forgets its token; the server ends it alone.
    } on HydraRefusal {
      // Already ended.
    }
  }

  Future<void> _set(SignedIn? person) async {
    await ref.read(tokenStoreProvider).write(person);
    state = person;
  }
}

/// True for a person of a subcontractor.
final hisProvider = Provider<bool>(
  (ref) => ref.watch(sessionProvider.select((s) => s?.his ?? false)),
);

final personIdProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((s) => s?.personId)),
);

/// The answers kept for the person signed in; none when nobody is.
final keptAnswersProvider = Provider<KeptAnswers?>((ref) {
  final person = ref.watch(personIdProvider);
  return person == null
      ? null
      : KeptAnswers(ref.watch(databaseProvider), DateTime.now, person);
});

/// Sites, articles, rights and settings, as last given by the server.
final startProvider = StreamProvider<StartAnswer?>(
  (ref) => ref.watch(keptAnswersProvider)?.watchStart() ?? Stream.value(null),
);

/// The boxes of this person, as last given by the server.
final moneyProvider = StreamProvider<MoneyAnswer?>(
  (ref) => ref.watch(keptAnswersProvider)?.watchMoney() ?? Stream.value(null),
);

/// When the server last gave these figures, or said that they did not change.
final moneySeenProvider = StreamProvider<DateTime?>(
  (ref) =>
      ref
          .watch(keptAnswersProvider)
          ?.watch(HydraPage.money)
          .map((kept) => kept?.at) ??
      Stream.value(null),
);

/// Lines, structures, problems and what was left on the map (T259).
final placesProvider = StreamProvider<PlacesAnswer?>(
  (ref) => ref.watch(keptAnswersProvider)?.watchPlaces() ?? Stream.value(null),
);

final placesSeenProvider = StreamProvider<DateTime?>(
  (ref) =>
      ref
          .watch(keptAnswersProvider)
          ?.watch(HydraPage.places)
          .map((kept) => kept?.at) ??
      Stream.value(null),
);

final settingProvider = Provider<CompanySetting>(
  (ref) => ref.watch(startProvider).value?.setting ?? const CompanySetting(),
);

/// The site chosen on this phone, else the first one.
final siteProvider = NotifierProvider<ChosenSite, Site?>(ChosenSite.new);

class ChosenSite extends Notifier<Site?> {
  static const _key = 'site';

  @override
  Site? build() {
    final start = ref.watch(startProvider).value;
    final chosen = ref.watch(_chosenSiteId).value;
    return start?.site(chosen) ?? start?.sites.firstOrNull;
  }

  Future<void> choose(Site site) => ref
      .read(databaseProvider)
      .into(ref.read(databaseProvider).keptRows)
      .insertOnConflictUpdate(
        KeptRowsCompanion.insert(
          key: '${ref.read(personIdProvider)}/$_key',
          body: site.id,
          at: DateTime.now(),
        ),
      );
}

final _chosenSiteId = StreamProvider<String?>((ref) {
  final db = ref.watch(databaseProvider);
  final person = ref.watch(personIdProvider);
  return (db.select(db.keptRows)
        ..where((k) => k.key.equals('$person/${ChosenSite._key}')))
      .watchSingleOrNull()
      .map((row) => row?.body);
});
