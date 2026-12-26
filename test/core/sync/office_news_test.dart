import 'dart:convert';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/api/models/start_answer.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations.dart';
import 'package:hydra_v0/core/session/language.dart';
import 'package:hydra_v0/core/session/news_choice.dart';
import 'package:hydra_v0/core/session/providers.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/sync/office_news.dart';
import 'package:hydra_v0/core/sync/providers.dart';

import '../../../testing/drafts.dart';
import '../../../testing/phone.dart';

/// « Le bureau vous a répondu », said by the phone itself (T184, PT10).
void main() {
  final fr = lookupL10n(const Locale('fr'));
  late FakePhone phone;
  late String message;

  Future<void> send() => phone.container.read(syncProvider.notifier).now();

  Fetched page(Map<String, dynamic> line) => Fetched(
    jsonEncode({
      'items': [
        {
          'id': message,
          'kind': 'MESSAGE',
          'projectId': siteId,
          'state': 'PENDING',
          'capturedAt': '2026-12-24T07:00:00Z',
          'files': <String>[],
          ...line,
        },
      ],
    }),
    jsonEncode(line),
  );

  Map<String, dynamic> said(String way, String at) => {
    'message': {
      'heard': true,
      way: {'voice': null, 'words': 'Quel diamètre ?', 'at': at},
      'became': <Object>[],
    },
  };

  Future<void> office(Map<String, dynamic> line) async {
    phone.server.pages[HydraPage.mine] = page(line);
    await send();
  }

  Future<bool> choose({required bool yes}) =>
      phone.container.read(syncProvider.notifier).chooseNews(yes: yes);

  Future<void> begin({String? start}) async {
    phone = FakePhone();
    if (start != null) {
      phone.server.pages[HydraPage.start] = Fetched(start, 'v2');
    }
    phone.container
      ..listen(startProvider, (_, _) {})
      ..listen(newsChoiceProvider, (_, _) {});
    await chooseLanguage(phone.db, 'fr');
    final draft = sayDraft();
    message = draft.id;
    await phone.container.read(entryRepositoryProvider).save(draft);
    phone.clock.add(EntryRepository.undoTime);
    await send();
    await pumpEventQueue();
  }

  tearDown(() => phone.close());

  test('nothing before the yes, then each news once', () async {
    await begin();
    await office(said('asked', '2026-12-24T08:20:00Z'));
    expect(phone.reminder.said, isEmpty);
    expect(phone.job.looks, isFalse);

    expect(await choose(yes: true), isTrue);
    expect(phone.job.looks, isTrue, reason: 'an answer is awaited');
    await office(said('asked', '2026-12-24T09:20:00Z'));
    await send();
    expect(phone.reminder.said, [(null, fr.newsQuestion)]);
    await office({
      ...said('answer', '2026-12-24T09:40:00Z'),
      'state': 'ACCEPTED',
    });
    expect(phone.reminder.said.last, (null, fr.newsAnswer));
    expect(phone.reminder.said, hasLength(2));
    expect(phone.job.looks, isFalse, reason: 'nothing more is awaited');
  });

  test('a refusal is told; the words say nothing of the entry', () async {
    await begin();
    await choose(yes: true);
    await office({'state': 'REFUSED', 'reason': 'Ouvrage exemple : 12 m'});
    expect(phone.reminder.said, [(null, fr.newsRefused)]);
    for (final body in [fr.newsQuestion, fr.newsRefused, fr.newsAnswer]) {
      expect(body, isNot(matches(RegExp(r'\d'))));
    }
  });

  test('the person looks at the app: he is not told', () async {
    await begin();
    await choose(yes: true);
    phone.visible = true;
    await office(said('asked', '2026-12-24T08:20:00Z'));
    expect(phone.reminder.said, isEmpty);
  });

  test('at night it waits for the opening', () async {
    await begin();
    await choose(yes: true);
    phone.clock.time = DateTime(2026, 12, 26, 20);
    expect(phone.container.read(syncProvider.notifier).closedNow, isTrue);
    await office(said('asked', '2026-12-26T19:20:00Z'));
    // The 27th is a Sunday.
    expect(phone.reminder.said.single.$1, DateTime(2026, 12, 28, 7));
  });

  test('Android refuses: said, and nothing is promised', () async {
    await begin();
    phone.reminder.allows = false;
    expect(await choose(yes: true), isFalse);
    await office(said('asked', '2026-12-24T08:20:00Z'));
    expect(phone.reminder.said, isEmpty);
    expect(phone.job.looks, isFalse);
  });

  test('the company wants none, and the person changes his mind', () async {
    final start = jsonDecode(example('start-response')) as Map<String, dynamic>;
    await begin(start: jsonEncode({...start, 'news': null}));
    await choose(yes: true);
    await office(said('asked', '2026-12-24T08:20:00Z'));
    expect(phone.reminder.said, isEmpty);
    phone.server.pages[HydraPage.start] = Fetched(jsonEncode(start), 'v3');
    await send();
    await pumpEventQueue();
    await choose(yes: false);
    await office(said('asked', '2026-12-24T10:20:00Z'));
    expect(phone.reminder.said, isEmpty);
  });

  test('a phone just signed in is told nothing of the past', () async {
    phone = FakePhone();
    phone.container.listen(startProvider, (_, _) {});
    message = EntryRepository.newId();
    await keepNewsChoice(phone.db, 'person', yes: true);
    await office(said('answer', '2026-12-24T08:20:00Z'));
    expect(phone.reminder.said, isEmpty);
  });

  test('cut in the middle: told at the next synchronisation', () async {
    await begin();
    await choose(yes: true);
    phone.network.link = Network.none;
    await office(said('asked', '2026-12-24T08:20:00Z'));
    expect(phone.reminder.said, isEmpty);
    phone.network.link = Network.mobile;
    await send();
    expect(phone.reminder.said, hasLength(1));
  });

  test('the yes belongs to one person of the phone', () async {
    await begin();
    await choose(yes: true);
    expect(await wantsNews(phone.db, 'person'), isTrue);
    expect(await wantsNews(phone.db, 'voisin'), isFalse);
  });

  test('the hours: a server of before, and wrong words', () {
    expect(NewsHours.of(null), isNull);
    final odd = NewsHours.of({'from': 'x', 'to': '18:30'})!;
    expect((odd.from, odd.to, odd.sunday), (420, 1110, false));
    final monday = DateTime(2026, 12, 28);
    expect(
      openingAfter(monday.add(const Duration(hours: 5)), odd),
      DateTime(2026, 12, 28, 7),
    );
    final noon = monday.add(const Duration(hours: 12));
    expect(openingAfter(noon, odd), noon);
  });
}
