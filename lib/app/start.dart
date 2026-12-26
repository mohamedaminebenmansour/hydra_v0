import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/db/providers.dart';
import '../core/form/entry_action.dart';
import '../core/l10n/app_localizations.dart';
import '../core/l10n/languages.dart';
import '../core/session/language.dart';
import '../core/session/providers.dart';
import '../core/session/token_store.dart';
import '../core/sync/background_job.dart';
import '../core/sync/providers.dart';
import '../core/sync/office_news.dart';
import '../core/sync/reminder.dart';
import '../core/sync/sync_engine.dart';
import 'actions.dart';
import 'app.dart';

/// What `app/` gives to `core/`, in the app and in the background.
List<Override> appOverrides(SignedIn? person) => [
  firstPersonProvider.overrideWithValue(person),
  actionsProvider.overrideWithValue(entryActions),
  reminderWordsProvider.overrideWith(
    (ref) => (waiting) async {
      final words = _words(await chosenLanguage(ref.read(databaseProvider)));
      return ReminderWords(
        title: words.appName,
        body: words.reminderBody(waiting),
        channel: words.reminderChannel,
      );
    },
  ),
  newsWordsProvider.overrideWith(
    (ref) => (news) async {
      final words = _words(await chosenLanguage(ref.read(databaseProvider)));
      return ReminderWords(
        title: words.appName,
        body: switch (news) {
          OfficeNews.question => words.newsQuestion,
          OfficeNews.refused => words.newsRefused,
          OfficeNews.answer => words.newsAnswer,
        },
        channel: words.newsChannel,
      );
    },
  ),
];

/// Outside a screen there is no context to read the language from.
L10n _words(String? chosen) {
  final code = chosen ?? PlatformDispatcher.instance.locale.languageCode;
  return lookupL10n(Locale(languages.containsKey(code) ? code : 'fr'));
}

Future<void> start() async {
  WidgetsFlutterBinding.ensureInitialized();
  final person = await SecureTokenStore().read();
  runApp(
    ProviderScope(overrides: appOverrides(person), child: const HydraApp()),
  );
  // After the first screen: the opening does not wait for it.
  unawaited(PhoneBackgroundJob.prepare(sendInBackground));
}

/// Called by Android without the app, when there is network.
@pragma('vm:entry-point')
void sendInBackground() =>
    PhoneBackgroundJob.answer(({required looking}) async {
      WidgetsFlutterBinding.ensureInitialized();
      final person = await SecureTokenStore().read();
      if (person == null || person.ended) return true;
      final container = ProviderContainer(overrides: appOverrides(person));
      try {
        // The setting « photos on Wi-Fi » must be known before sending.
        container.listen(startProvider, (_, _) {});
        await container.read(startProvider.future);
        final sync = container.read(syncProvider.notifier);
        if (looking && sync.closedNow) return true;
        final result = await sync.now();
        return result != SyncResult.offline;
      } finally {
        container.dispose();
      }
    });
