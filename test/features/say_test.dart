import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/capture/shared_sound.dart';
import 'package:hydra_v0/core/entries/entry.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/providers.dart';
import 'package:hydra_v0/core/l10n/app_localizations_fr.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/ui/buttons.dart';
import 'package:hydra_v0/core/ui/pictures.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/phone.dart';

final words = L10nFr();

/// « Dire », the voice of WhatsApp shared into the app, and the question of
/// the office answered by voice (hydraManagmnet, dire-telephone.md).
void main() {
  var touches = 0;
  setUp(() => touches = 0);

  Future<void> touch(WidgetTester tester, Finder finder) async {
    touches++;
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder send() => find.widgetWithText(FilledButton, words.send);

  Future<List<Entry>> mine(WidgetTester tester, FakePhone phone) async =>
      (await tester.runAsync(
        () => phone.container.read(entryRepositoryProvider).watchMine().first,
      ))!;

  Future<EntryDraft> last(WidgetTester tester, FakePhone phone) async =>
      (await mine(tester, phone)).first.draft;

  testWidgets('Dire: 3 touches, without network and without position', (
    tester,
  ) async {
    final phone = await openApp(tester);
    phone.network.link = Network.none;
    await touch(tester, find.text(words.say));
    expect(find.text(words.sayNothing), findsOneWidget);
    await touch(tester, find.text(words.sayPress));
    // « Envoyer » also stops the microphone.
    await touch(tester, send());
    expect(touches, 3);
    expect(find.text(words.saved), findsOneWidget);
    // « Mes envois » opens: where it is, without one more touch.
    expect(find.text(words.stateSaved), findsOneWidget);
    final draft = await last(tester, phone);
    expect(draft.kind, EntryKind.message);
    expect(draft.toServer(), containsPair('kind', 'MESSAGE'));
    expect(draft.toServer(), containsPair('source', 'SAID'));
    expect(draft.toServer()['prints'], ['sha-${draft.voice!.id}']);
    await closeApp(tester, phone);
  });

  testWidgets('Dire « Danger »: one more touch, and it can be taken back', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.say));
    await touch(tester, find.text(words.sayPress));
    await touch(tester, find.text(words.sayMachine));
    await touch(tester, find.text(words.sayMachine));
    await touch(tester, find.text(words.sayDanger));
    await touch(tester, send());
    expect((await last(tester, phone)).category, 'DANGER');
    await closeApp(tester, phone);
  });

  testWidgets('microphone refused: it can still be written', (tester) async {
    final phone = await openApp(tester);
    phone.voice.allowed = false;
    await touch(tester, find.text(words.say));
    await touch(tester, find.text(words.sayPress));
    expect(find.text(words.voiceRefused), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    // Nothing said: « Envoyer » does nothing.
    await tester.tap(send());
    await settle(tester);
    expect(find.text(words.saved), findsNothing);
    final note = find.widgetWithText(TextField, words.note);
    await tester.scrollUntilVisible(note, 80);
    await tester.enterText(note, 'Il faut du sable');
    await settle(tester);
    await tester.tap(send());
    await settle(tester);
    expect((await last(tester, phone)).note, 'Il faut du sable');
    await closeApp(tester, phone);
  });

  testWidgets('leaving in the middle keeps what was said', (tester) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.say));
    await touch(tester, find.text(words.sayPress));
    await goBack(tester);
    await touch(tester, find.text(words.say));
    expect(find.text(words.draftOf('08:00')), findsOneWidget);
    expect(find.text(words.voiceAdded), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('a voice of WhatsApp: who spoke is asked, and nothing else', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(shareIn: true));
    phone.share.give('PTT-20260120-WA0003.opus');
    await settle(tester);
    expect(find.text(words.sharedTitle), findsOneWidget);
    expect(find.text(words.startAgain), findsNothing);
    await tester.tap(send());
    await settle(tester);
    expect(find.text(words.saved), findsNothing, reason: 'who spoke?');
    await touch(tester, find.text(words.sharedWho).first);
    await touch(tester, find.text('Le chef').last);
    await touch(tester, send());
    expect(touches, 3);
    final sent = (await last(tester, phone)).toServer();
    expect(sent['source'], 'WHATSAPP');
    expect(sent['saidFrom'], 'FILE');
    expect((sent['speaker'] as Map)['name'], 'Le chef');
    expect(
      DateTime.parse(sent['capturedAt'] as String).toLocal(),
      DateTime(2026, 1, 20, 12),
    );
    expect(phone.location.readings, 0, reason: 'it was not said here');
    await closeApp(tester, phone);
  });

  testWidgets('a shared voice left without an answer is not forgotten', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(shareIn: true));
    phone.share.give('un.opus');
    await settle(tester);
    await touch(tester, find.text(words.sharedWho).first);
    await touch(tester, find.text('Le chef').last);
    // Another one before it is sent: it may be from somebody else.
    phone.share.give('deux.opus');
    await settle(tester);
    expect(find.text(words.sharedListen), findsNWidgets(2));
    expect(find.text('Le chef (Sous-traitant Exemple)'), findsNothing);
    await goBack(tester);
    expect(find.text(words.sharedWaits), findsOneWidget);
    await tester.tap(find.text(words.see));
    await settle(tester);
    expect(find.text(words.sharedListen), findsNWidgets(2));
    await closeApp(tester, phone);
  });

  testWidgets('too long, not a sound, or more than six: it is said', (
    tester,
  ) async {
    final phone = await openApp(tester, phone: FakePhone(shareIn: true));
    phone.share.give('long.opus', size: SharedSound.mostBytes + 1);
    await settle(tester);
    expect(find.text(words.sharedTooLong), findsOneWidget);
    expect(find.text(words.say), findsOneWidget, reason: 'still at home');
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    phone.share.give('facture.pdf');
    await settle(tester);
    expect(find.text(words.sharedNotASound), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    for (var i = 0; i < 7; i++) {
      phone.share.waiting.add(
        SharedSound(path: 'cache/$i.opus', name: '$i.opus', size: 10),
      );
    }
    phone.share.give('8.opus');
    await settle(tester);
    expect(find.text(words.sharedTooMany), findsOneWidget);
    expect(phone.files.kept.where((f) => f.endsWith('.audio')), hasLength(6));
    await closeApp(tester, phone);
  });

  testWidgets('shared before the sign-in: it waits', (tester) async {
    final phone = FakePhone(person: null, shareIn: true);
    await openApp(tester, phone: phone);
    phone.share.give('un.opus');
    await settle(tester);
    expect(phone.share.waiting, hasLength(1), reason: 'Android keeps it');
    await tester.tap(find.text(words.withPassword));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('email')), 'chef@exemple.tn');
    await tester.enterText(find.byKey(const Key('password')), 'secret');
    await tester.tap(find.widgetWithText(FilledButton, words.signIn));
    await settle(tester);
    await settle(tester);
    expect(find.text(words.sharedTitle), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('a question of the office: heard, then answered by voice', (
    tester,
  ) async {
    final phone = FakePhone();
    phone.clock.time = DateTime.utc(2026, 12, 24, 12);
    phone.server.pages[HydraPage.mine] = Fetched(
      example('mine-response'),
      'm1',
    );
    phone.server.voices['00000000-0000-4000-8000-000000000039'] = [1, 2];
    await openApp(tester, phone: phone);
    phone.network.link = Network.none;
    await touch(tester, find.text(words.tabMine));
    await tester.scrollUntilVisible(find.text(words.reply), 120);
    expect(find.text('Quel diamètre ?'), findsOneWidget);
    await touch(tester, find.text(words.messageQuestion));
    expect(phone.speaker.played, hasLength(1), reason: 'without internet');

    touches = 0;
    await touch(tester, find.text(words.reply));
    await touch(tester, find.text(words.sayPress));
    await touch(tester, send());
    expect(touches, 3);
    final entry = (await mine(
      tester,
      phone,
    )).firstWhere((e) => e.draft.kind == EntryKind.reply);
    final sent = entry.draft.toServer();
    expect(sent['kind'], 'MESSAGE');
    expect(sent['repliesTo'], '00000000-0000-4000-8000-000000000019');
    await tester.scrollUntilVisible(find.text(words.replySaved), 120);
    expect(find.text(words.reply), findsNothing, reason: 'answered once');
    await closeApp(tester, phone);
  });

  testWidgets('what a message became is a picture and a word', (tester) async {
    final phone = FakePhone();
    phone.clock.time = DateTime.utc(2026, 12, 24, 12);
    final page = jsonDecode(example('mine-response')) as Map<String, dynamic>;
    page['items'] = [(page['items'] as List).last];
    phone.server.pages[HydraPage.mine] = Fetched(jsonEncode(page), 'm1');
    await openApp(tester, phone: phone);
    await tester.tap(find.text(words.tabMine));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Livré demain à 8 h'), 120);
    expect(find.text('6 u Coude'), findsOneWidget);
    expect(find.text(words.becameWaiting), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is Picture && w.pic == Pic.delivery),
      findsWidgets,
    );
    await closeApp(tester, phone);
  });

  // ── T197: « Dire » is the main door ──

  for (final size in const [Size(360, 640), Size(412, 915)]) {
    testWidgets('« Dire » is the first and the largest button, $size', (
      tester,
    ) async {
      final phone = await openApp(tester, size: size);
      final tiles = find.byType(BigTile);
      Rect box(int i) => tester.getRect(tiles.at(i));
      expect(tester.widget<BigTile>(tiles.first).label, words.say);
      expect(tiles, findsNWidgets(5));
      for (var i = 1; i < 5; i++) {
        expect(box(0).bottom, lessThanOrEqualTo(box(i).top));
        expect(box(0).height, greaterThan(box(i).height));
        expect(box(0).width, greaterThan(box(i).width));
      }
      await closeApp(tester, phone);
    });
  }

  testWidgets('« Envoyé », « Écouté par… », then what it became', (
    tester,
  ) async {
    final phone = FakePhone();
    phone.clock.time = DateTime.utc(2026, 12, 24, 12);
    final page = jsonDecode(example('mine-response')) as Map<String, dynamic>;
    final items = page['items'] as List;
    final became = items.last as Map<String, dynamic>;
    Map<String, dynamic> open(String end, Object? message) => {
      ...became,
      'id': '00000000-0000-4000-8000-0000000000$end',
      'state': 'PENDING',
      'decidedAt': null,
      'message': message,
    };
    final silent = {
      'heard': false,
      'asked': null,
      'answer': null,
      'became': <Object>[],
      'closed': null,
    };
    page['items'] = [
      open('71', silent),
      open('72', {...silent, 'heard': true, 'heardBy': 'Bureau Exemple'}),
      // A server of before T197 does not say who.
      open('73', {...silent, 'heard': true}),
      became,
    ];
    phone.server.pages[HydraPage.mine] = Fetched(jsonEncode(page), 'm1');
    await openApp(tester, phone: phone, size: const Size(412, 2400));
    await tester.tap(find.text(words.tabMine));
    await settle(tester);
    expect(find.text(words.messageSent), findsOneWidget);
    expect(find.text(words.messageHeardBy('Bureau Exemple')), findsOneWidget);
    expect(find.text(words.messageHeard), findsOneWidget);
    expect(
      find.text(words.messageHeardBy('Conducteur Exemple')),
      findsOneWidget,
    );
    expect(find.text('6 u Coude'), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('a sound of the office that was deleted: said, no button', (
    tester,
  ) async {
    final phone = FakePhone();
    phone.clock.time = DateTime.utc(2026, 12, 24, 12);
    final page = jsonDecode(example('mine-response')) as Map<String, dynamic>;
    final became = (page['items'] as List).last as Map<String, dynamic>;
    ((became['message'] as Map)['answer'] as Map)
      ..['words'] = null
      ..['erased'] = true;
    page['items'] = [became];
    phone.server.pages[HydraPage.mine] = Fetched(jsonEncode(page), 'm1');
    await openApp(tester, phone: phone);
    await tester.tap(find.text(words.tabMine));
    await settle(tester);
    await tester.scrollUntilVisible(find.text(words.soundErased), 120);
    expect(find.text(words.officeVoice), findsNothing);
    await closeApp(tester, phone);
  });

  testWidgets('the app is closed while somebody speaks: it is kept', (
    tester,
  ) async {
    final phone = await openApp(tester);
    await touch(tester, find.text(words.say));
    await touch(tester, find.text(words.sayPress));
    for (final s in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(tester);
    // Android closes it: nothing more is said to the page.
    final draft = await tester.runAsync(
      () => phone.container
          .read(entryRepositoryProvider)
          .readDraft(EntryKind.message),
    );
    expect(draft!.voice, isNotNull);
    for (final s in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(tester);
    expect(find.text(words.voiceAdded), findsOneWidget);
    await closeApp(tester, phone);
  });

  testWidgets('« Partager » off: nothing opens, and nothing is taken', (
    tester,
  ) async {
    final phone = await openApp(tester);
    phone.share.give('un.opus');
    await settle(tester);
    expect(find.text(words.sharedTitle), findsNothing);
    expect(find.text(words.sharedWaits), findsNothing);
    expect(phone.share.waiting, hasLength(1));
    await closeApp(tester, phone);
  });

  testWidgets('« Partager » off: a voice that already waited is still sent', (
    tester,
  ) async {
    final before = FakePhone(shareIn: true);
    await openApp(tester, phone: before);
    before.share.give('un.opus');
    await settle(tester);
    await goBack(tester);
    expect(find.text(words.sharedWaits), findsOneWidget);
    // The app of after: the same database, the switch off.
    await tester.pumpWidget(const SizedBox());
    before.container.dispose();
    await settle(tester);
    final after = FakePhone(database: before.db);
    await openApp(tester, phone: after);
    expect(find.text(words.sharedWaits), findsOneWidget);
    await tester.tap(find.text(words.see));
    await settle(tester);
    await touch(tester, find.text(words.sharedWho).first);
    await touch(tester, find.text('Le chef').last);
    await touch(tester, send());
    expect((await last(tester, after)).toServer()['source'], 'WHATSAPP');
    await closeApp(tester, after);
  });
}
