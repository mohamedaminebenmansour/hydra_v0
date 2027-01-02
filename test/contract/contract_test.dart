import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/api/http_hydra_api.dart';
import 'package:hydra_v0/core/api/models/evening_answer.dart';
import 'package:hydra_v0/core/api/models/entry_answers.dart';
import 'package:hydra_v0/core/api/models/his_answer.dart';
import 'package:hydra_v0/core/api/models/his_work.dart';
import 'package:hydra_v0/core/api/models/manage_answer.dart';
import 'package:hydra_v0/core/api/models/money_answer.dart';
import 'package:hydra_v0/core/api/models/places_answer.dart';
import 'package:hydra_v0/core/api/models/start_answer.dart';
import 'package:hydra_v0/core/capture/ports.dart';
import 'package:hydra_v0/core/entries/office_answer.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/office_message.dart';
import 'package:hydra_v0/core/form/looks.dart';
import 'package:hydra_v0/core/ui/pictures.dart';

import '../../testing/phone.dart';

/// The files of `contract/examples/` are the same as in hydraManagmnet, where
/// a server test reads and writes them too.
void main() {
  Map<String, dynamic> json(String name) =>
      jsonDecode(example(name)) as Map<String, dynamic>;

  HttpHydraApi api(
    Future<http.Response> Function(http.Request request) answer,
  ) => HttpHydraApi(Uri.parse('https://hydra.example'), MockClient(answer));

  http.Response ok(String name) => http.Response.bytes(
    utf8.encode(example(name)),
    200,
    headers: {'etag': 'W/"1"'},
  );

  test('sign-in', () async {
    late http.Request sent;
    final expected = json('sign-in-request');
    final answer =
        await api((r) async {
          sent = r;
          return ok('sign-in-response');
        }).signIn(
          email: expected['email'] as String,
          password: expected['password'] as String,
          code: expected['code'] as String?,
          phoneName: expected['phoneName'] as String,
        );
    expect(jsonDecode(sent.body), expected);
    expect(sent.url.path, '/api/mobile/sign-in');
    expect(answer.token, json('sign-in-response')['token']);
  });

  test('sign-in with the code of the office', () async {
    late http.Request sent;
    final expected = json('sign-in-code-request');
    await api((r) async {
      sent = r;
      return ok('sign-in-response');
    }).signInWithCode(
      officeCode: expected['phoneCode'] as String,
      code: expected['code'] as String?,
      phoneName: expected['phoneName'] as String,
    );
    expect(jsonDecode(sent.body), expected);
    expect(sent.url.path, '/api/mobile/sign-in');
  });

  test(
    'a subcontractor signs in at his own door, and reads his page',
    () async {
      late http.Request sent;
      final expected = json('sub-sign-in-request');
      final answer =
          await api((r) async {
            sent = r;
            return ok('sub-sign-in-response');
          }).signInHis(
            officeCode: expected['code'] as String,
            phoneName: expected['phoneName'] as String,
          );
      expect(jsonDecode(sent.body), expected);
      expect(sent.url.path, '/api/sub/sign-in');
      expect(answer.personName, json('sub-sign-in-response')['personName']);

      final his = HisAnswer.fromJson(json('sub-start-response'));
      expect(his.contracts.single.site, 'Chantier A');
      expect((his.firm, his.company), ('Pose Exemple', 'Société Exemple'));
      final work = HisWork.all(json('sub-work-response')).single;
      expect(work.id, his.contracts.single.id);
      expect((work.left, work.rows.last.amount), (942.868, 942.868));
      expect((work.nextCode, work.nextHolder), ('CHECK_PAPER', 'OFFICE'));
      expect(work.papers.last.amount, isNull);
      expect(his.words!.trades.keys.first, 'Maçon');
      expect(his.contracts.single.siteId, isNotNull);
    },
  );

  test('the state of the phone', () async {
    late http.Request sent;
    final expected = json('phone-state-request');
    await api((r) async {
      sent = r;
      return http.Response('', 204);
    }).tellState('t', expected);
    expect(sent.method, 'PUT');
    expect(sent.url.path, '/api/mobile/state');
    expect(jsonDecode(sent.body), expected);
    final facts = PhoneFacts.fromJson(expected);
    expect(facts.place, false);
    expect(facts.microphone, isNull, reason: 'not known is not a no');
    expect(expected, containsPair('model', facts.toJson()['model']));
  });

  test('sign-in in two steps', () {
    expect(
      api(
        (_) async => http.Response('{"secondStep":true}', 202),
      ).signIn(email: 'a', password: 'b', phoneName: 'c'),
      throwsA(isA<CodeNeeded>()),
    );
  });

  test('start', () async {
    final page = await api(
      (_) async => ok('start-response'),
    ).fetch('t', HydraPage.start);
    final start = StartAnswer.fromJson(
      jsonDecode(page!.body) as Map<String, dynamic>,
    );
    expect(page.etag, 'W/"1"');
    expect(start.rights, {'FIELD_CREATE', 'TICKET_WRITE'});
    expect(start.sites.single.articles.single.unit, 'ML');
    expect(start.problems.single.label, "Panne d'engin");
    expect(start.setting.reminderHour, 18);
    expect((start.news!.from, start.news!.to), (7 * 60, 19 * 60));
    expect(start.trades, ['Maçon', 'Manœuvre']);
    expect(start.tradeLooks['Maçon']!.english, 'Mason');
    expect(tradePic(start, 'Maçon'), Pic.mason);
    expect(workPic(start.sites.single.articles.single), Pic.layPipe);
    expect(start.sites.single.team.single.count, 4);
  });

  test('a server from before « Équipe » is still read', () {
    final old = json('start-response')
      ..remove('trades')
      ..remove('tradeLooks');
    for (final site in old['sites'] as List) {
      (site as Map<String, dynamic>).remove('team');
    }
    final start = StartAnswer.fromJson(old);
    expect(start.trades, isEmpty);
    expect(tradePic(start, 'Maçon'), Pic.labour);
    expect(start.sites.single.team, isEmpty);
  });

  test('his people and the machines (T354, T355)', () {
    final start = StartAnswer.fromJson(json('team-start-response'));
    final site = start.sites.single;
    expect(start.machines, ['Compacteur', 'Grue']);
    expect(site.companies.single.trades, ['Coffreur']);
    expect(
      site.companyName(site.companies.single.contractId),
      'Sous-traitant Exemple',
    );
    expect(site.machines.single.name, 'Compacteur');
    for (final e in json('team-entries-request')['entries'] as List) {
      final read = e as Map<String, dynamic>;
      final draft = EntryDraft.fromJson(read);
      expect(draft.toServer()['team'], read['team']);
      expect(draft.toServer()['machines'], read['machines']);
      // Kept on the phone and read again: nothing changes.
      expect(EntryDraft.fromJson(draft.toJson()).toServer(), draft.toServer());
    }
  });

  test('a server from before the machines says so', () {
    final old = json('start-response')..remove('machines');
    expect(StartAnswer.fromJson(old).machines, isNull);
    expect(StartAnswer.fromJson(old).sites.single.companies, isEmpty);
  });

  test('money', () {
    final box = MoneyAnswer.fromJson(json('money-response')).boxes.single;
    expect((box.id, box.left, box.toReceive), (boxId, 420.5, 300));
    expect((box.inDrawer, box.ownMoney), (375, 0));
    expect(box.lines.single.amount, -45.5);
    expect(HydraPage.money.path, '/api/mobile/money');
  });

  test('« Gestion »: what is read, and a decision (T382)', () async {
    final page = ManageAnswer.fromJson(json('manage-response'));
    expect(page.warnings, hasLength(3));
    expect(
      page.warnings.first.word(back: false),
      json('manage-warning-request'),
    );
    final pay = page.steps.first;
    expect((pay.type, pay.amount, pay.photo), (StepType.payment, 1250.5, true));
    expect(page.steps.last.lines.single.price, 15);
    expect(page.works.first.articles.single.quantity, 34.8);
    expect((page.works.first.why, page.works.last.why), (null, 'TEAM'));
    expect((page.office, page.figures.length, page.photos.length), (2, 4, 1));
    expect(StartAnswer.fromJson(json('start-response')).manages, isFalse);
    late http.Request sent;
    await api((r) async {
      sent = r;
      return http.Response('{}', 200);
    }).decide(
      't',
      ManageDecision.step(pay.id, pay.seal, yes: false, code: 'AMOUNT'),
    );
    expect(sent.url.path, '/api/mobile/manage/decide');
    expect(
      jsonDecode(sent.body),
      json('manage-decide-request')..remove('reason'),
    );
  });

  test('a picture that this version does not know is the general one', () {
    expect(Pic.named('unicorn', otherwise: Pic.work), Pic.work);
  });

  test('the voice of the office', () async {
    late http.Request sent;
    final sound = await api((r) async {
      sent = r;
      return http.Response.bytes([1, 2, 3], 200);
    }).officeVoice('t', 'e1');
    expect(sent.url.path, '/api/mobile/answers/e1/voice');
    expect(sound, [1, 2, 3]);
  });

  test('nothing changed since the last time', () async {
    late http.Request sent;
    final page = await api((r) async {
      sent = r;
      return http.Response('', 304);
    }).fetch('t', HydraPage.mine, etag: 'W/"1"');
    expect(page, isNull);
    expect(sent.headers['if-none-match'], 'W/"1"');
    expect(sent.headers['authorization'], 'Bearer t');
  });

  test('entries: what the phone writes is what the server reads', () async {
    final expected = json('entries-request');
    final entries = [
      for (final e in expected['entries'] as List)
        EntryDraft.fromJson(_onPhone(e as Map<String, dynamic>)),
    ];
    late Map<String, dynamic> sent;
    final results =
        await api((r) async {
          sent = jsonDecode(r.body) as Map<String, dynamic>;
          return ok('entries-response');
        }).sendEntries('t', [
          for (final e in entries) e.toServer(),
        ], sentAt: DateTime.parse(expected['sentAt'] as String));

    for (final (i, e) in (expected['entries'] as List).indexed) {
      final read = e as Map<String, dynamic>;
      final written = (sent['entries'] as List)[i] as Map<String, dynamic>;
      for (final key in read.keys) {
        // The count of files comes from the files, which the example has not.
        if (key == 'files' || read[key] == null) continue;
        final same = key == 'capturedAt' || key == 'position'
            ? _moments(written[key])
            : written[key];
        expect(
          same,
          key == 'capturedAt' || key == 'position'
              ? _moments(read[key])
              : read[key],
          reason: '$key of entry $i',
        );
      }
      expect(written.keys.toSet().difference(_known), isEmpty);
    }
    expect(
      results.where((r) => r.received),
      hasLength((expected['entries'] as List).length - 1),
    );
    final refused = results.singleWhere((r) => r.rejected);
    expect(refused.message, startsWith('Ajoutez une photo'));
  });

  test('work and problems with their place, and work without a plan', () {
    for (final e in [
      ...json('places-entries-request')['entries'] as List,
      ...json('work-without-plan-request')['entries'] as List,
      ...json('rock-entries-request')['entries'] as List,
    ]) {
      final read = e as Map<String, dynamic>;
      final place = read['place'] as Map<String, dynamic>;
      final draft = EntryDraft.fromJson({
        ...read,
        if (place['pictured'] == true)
          'media': [
            {'id': 'f', 'kind': 'photo', 'path': 'f', 'sha256': 'f'},
          ],
      });
      expect(draft.toServer()['place'], place);
      expect(draft.canSend, isTrue);
      // Kept on the phone and read again: nothing changes.
      expect(EntryDraft.fromJson(draft.toJson()).toServer(), draft.toServer());
    }
  });

  test('a subcontractor proposes, our foreman answers (T384)', () {
    for (final name in ['sub-entries-request', 'proposal-entries-request']) {
      for (final e in json(name)['entries'] as List) {
        final read = e as Map<String, dynamic>;
        final sent = EntryDraft.fromJson(_onPhone(read)).toServer();
        for (final key in read.keys) {
          if (read[key] == null || key == 'capturedAt' || key == 'files') {
            continue;
          }
          expect(sent[key], read[key], reason: '$key of $name');
        }
      }
    }
    final site = StartAnswer.fromJson(
      json('proposal-start-response'),
    ).sites.single;
    expect(site.proposals, hasLength(2));
    expect(site.proposals.first.team.single.count, 3);
    expect(site.proposals.last.problem, isNotNull);
    // A server of before says nothing of it.
    expect(
      StartAnswer.fromJson(json('start-response')).sites.first.proposals,
      isEmpty,
    );
  });

  test('« Il me faut » and « J\'ai pris » (T371)', () {
    final start = StartAnswer.fromJson({
      ...json('start-response'),
      ...json('need-start-response'),
      'sites': [
        <String, dynamic>{
          ...json('start-response')['sites'][0] as Map<String, dynamic>,
          ...json('need-start-response')['sites'][0] as Map<String, dynamic>,
        },
      ],
    });
    expect(start.things!.single.name, "Tuyau d'essai");
    expect(start.sites.single.usual, [start.things!.single.id]);
    // The server of before does not say it: it would lose the request.
    expect(StartAnswer.fromJson(json('start-response')).things, isEmpty);
    expect(
      StartAnswer.fromJson(json('start-response')..remove('things')).things,
      isNull,
    );
    final kinds = [
      for (final e in json('need-entries-request')['entries'] as List)
        () {
          final read = e as Map<String, dynamic>;
          final draft = EntryDraft.fromJson(read);
          final written = draft.toServer();
          for (final key in ['kind', 'need', 'quantity', 'uom', 'note']) {
            expect(written[key], read[key], reason: key);
          }
          expect(EntryDraft.fromJson(draft.toJson()).kind, draft.kind);
          expect(EntryDraft.fromJson(draft.toJson()).toServer(), written);
          return draft.kind;
        }(),
    ];
    expect(kinds, [EntryKind.need, EntryKind.took, EntryKind.need]);
  });

  test('« C\'est arrivé » (T372)', () {
    final awaited = StartAnswer.fromJson({
      ...json('start-response'),
      'sites': [
        <String, dynamic>{
          ...json('start-response')['sites'][0] as Map<String, dynamic>,
          ...json('arrival-start-response')['sites'][0] as Map<String, dynamic>,
        },
      ],
    }).sites.single.awaited.single;
    expect(awaited.name, 'Fournisseur Exemple · BC-1');
    expect((awaited.lines.single.left, awaited.lines.single.unit), (60, 'ML'));
    for (final e in json('arrival-entries-request')['entries'] as List) {
      final read = e as Map<String, dynamic>;
      final draft = EntryDraft.fromJson(read);
      for (final key in ['kind', 'orderId', 'arrived', 'note']) {
        expect(draft.toServer()[key], read[key], reason: key);
      }
      // « Tout est là » alone is enough: the truck does not wait for a photo.
      expect(draft.canSend, isTrue);
      expect(EntryDraft.fromJson(draft.toJson()).toServer(), draft.toServer());
    }
  });

  test('« Il manque », « Abîmé »: who has it, what was answered (T391)', () {
    final [open, solved] = [
      for (final i in json('arrival-mine-response')['items'] as List)
        OfficeAnswer.fromJson(i as Map<String, dynamic>).delivery!,
    ];
    expect(
      (open.solved, open.who, open.said),
      (false, 'Acheteur Exemple', null),
    );
    expect(
      (solved.solved, solved.said),
      (true, "Deux tuyaux d'essai arrivent demain"),
    );
  });

  test('« Fin de journée » (T374)', () {
    final e =
        (json('day-entries-request')['entries'] as List).single
            as Map<String, dynamic>;
    final draft = EntryDraft.fromJson(e);
    expect(draft.kind, EntryKind.day);
    expect(draft.canSend, isTrue);
    expect(
      (draft.toServer()['kind'], draft.toServer()['day']),
      (e['kind'], e['day']),
    );
    final evening = Evening.fromJson(json('evening-response'));
    expect((evening.people, evening.machines), (12, null));
    expect(evening.works.single.exact, isFalse);
    expect(evening.missing, [EveningGap.machines, EveningGap.files]);
    expect(evening.closed?.by, 'Chef Exemple');
  });

  test('earth, rock and sand of a stretch (T369)', () {
    final e =
        (json('ground-entries-request')['entries'] as List).single
            as Map<String, dynamic>;
    final draft = EntryDraft.fromJson(e);
    expect(draft.toServer()['place'], e['place']);
    expect(EntryDraft.fromJson(draft.toJson()).toServer(), draft.toServer());
    final line = PlacesAnswer.fromJson(
      json('places-response'),
    ).site(siteId)!.lines.single;
    expect(line.step('Tranchée')!.asksGround, isTrue);
    expect(line.step('Pose')!.asksGround, isFalse);
  });

  test('places', () {
    final places = PlacesAnswer.fromJson(json('places-response'));
    final site = places.site(siteId)!;
    expect(HydraPage.places.path, '/api/mobile/places');
    expect(site.says, isTrue);
    expect(site.lines.single.points.last, (label: 'P3', pk: 200));
    expect(site.lines.single.step('Pose')!.next, 60);
    expect(site.lines.single.step('Pose')!.holes, [(from: 20, to: 40)]);
    expect(site.lines.single.step('Remblai')!.nature, 'COVER');
    expect([for (final p in site.pieces) p.name].last, endsWith('— Voile 1'));
    expect(site.pieces.first.done, {'STEEL'});
    expect(site.pieces.last.beforePour, {'STEEL_PHOTO', 'BELOW'});
    expect(site.difficult.first.missing, ['Autorisation']);
    expect(site.problems.first.note, 'Eau au fond');
    expect(site.solved.single.solution, 'Brise-roche le matin');
    final left = places.messages.single;
    expect((left.voice, left.forMe, left.heard), (true, true, false));
  });

  test('a voice of the map was played', () async {
    late http.Request sent;
    await api((r) async {
      sent = r;
      return http.Response('', 204);
    }).sayHeard('t', messageId);
    expect(sent.url.path, '/api/mobile/places/heard');
    expect(jsonDecode(sent.body), {
      'ids': [messageId],
    });
  });

  test('mine', () {
    final items = [
      for (final i in json('mine-response')['items'] as List)
        MineItem.fromJson(i as Map<String, dynamic>),
    ];
    expect(items.first.state, 'ACCEPTED');
    expect(items.first.decidedBy, 'Conducteur Exemple');
    expect(items.first.files, hasLength(1));
    expect(
      [for (final i in items) i.stateLabel],
      [null, 'Ouvert', 'Reçu', 'Argent en route', null, null],
    );
    final [asked, answered] = [
      for (final i in items) ?OfficeMessage.of(i.json['message']),
    ];
    expect(asked.heard, isTrue);
    expect(asked.asked!.words, 'Quel diamètre ?');
    expect(asked.voices, ['00000000-0000-4000-8000-000000000039']);
    expect(answered.answer!.words, 'Livré demain à 8 h');
    expect(answered.became.single.title, '6 u Coude');
    expect(answered.became.single.isProblem, isFalse);
  });

  test('who may have spoken on a chantier', () {
    final site = StartAnswer.fromJson(json('start-response')).sites.single;
    expect(
      [for (final s in site.speakers) s.label],
      [
        'Conducteur Exemple',
        'Sous-traitant Exemple',
        'Le chef (Sous-traitant Exemple)',
      ],
    );
    final [account, company, person] = site.speakers;
    expect(account.toServer(), {'userId': account.userId});
    expect(company.toServer(), {'partyId': company.partyId});
    expect(person.toServer(), {'partyId': company.partyId, 'name': 'Le chef'});
  });

  test('a refusal carries the words of the server', () async {
    final call = api(
      (_) async => http.Response.bytes(
        utf8.encode('{"code":"WRONG_CODE","message":"Code incorrect é"}'),
        401,
      ),
    ).signIn(email: 'a', password: 'b', phoneName: 'c');
    await expectLater(
      call,
      throwsA(
        isA<HydraRefusal>()
            .having((e) => e.message, 'message', 'Code incorrect é')
            .having((e) => e.mustSignIn, 'mustSignIn', isTrue),
      ),
    );
  });

  test('a server that falls is « no answer », never a refusal', () {
    expect(
      api((_) async => http.Response('<html>', 502)).signOut('t'),
      throwsA(isA<HydraFailed>()),
    );
  });
}

const _known = {
  'id', 'projectId', 'kind', 'capturedAt', 'note', 'partyName', 'paperRef', //
  'quantity', 'uom', 'amount', 'articleId', 'correctsId', 'paperKind',
  'category', 'blocking', 'files', 'position', 'team', 'boxId', 'source',
  'speaker', 'saidFrom', 'repliesTo', 'prints', 'place', 'machines',
};

/// The example as this phone keeps it: a message has its sounds, and says if
/// it was spoken here or shared.
Map<String, dynamic> _onPhone(Map<String, dynamic> e) => {
  ...e,
  if (e['kind'] == 'MESSAGE') ...{
    'media': [
      for (final (i, print) in (e['prints'] as List).indexed)
        {'id': 'f$i', 'kind': 'voice', 'path': 'f$i', 'sha256': print},
    ],
    'own': {
      'note': e['note'],
      'kind': e['source'] == 'WHATSAPP' ? 'SHARED' : 'MESSAGE',
      'said': {
        'speaker': e['speaker'],
        'dayFromFile': e['saidFrom'] == 'FILE',
        'repliesTo': e['repliesTo'],
      },
    },
  },
};

/// `07:42:00Z` and `07:42:00.000Z` are the same moment.
Object? _moments(Object? value) => switch (value) {
  final String s => DateTime.parse(s),
  final Map<String, dynamic> m => {
    for (final e in m.entries)
      e.key: e.key == 'at' ? _moments(e.value) : e.value,
  },
  _ => value,
};
