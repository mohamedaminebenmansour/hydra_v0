import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/entries/entry_draft.dart';
import 'package:hydra_v0/core/entries/entry_repository.dart';
import 'package:hydra_v0/core/entries/entry_state.dart';
import 'package:hydra_v0/core/entries/providers.dart';

import '../../../testing/drafts.dart';
import '../../../testing/fakes.dart';
import '../../../testing/phone.dart';

void main() {
  late FakePhone phone;
  late EntryRepository entries;

  setUp(() {
    phone = FakePhone();
    entries = phone.container.read(entryRepositoryProvider);
  });
  tearDown(() => phone.close());

  test(
    'A4: the entry and its files are saved together, or not at all',
    () async {
      final good = workDraft(photos: 2);
      await entries.save(good);
      // The second file has the id of a file already there: all is refused.
      final bad = workDraft(
        photos: 1,
      ).copyWith(files: [photo(), good.files.first]);
      await expectLater(entries.save(bad), throwsA(anything));

      final mine = await entries.watchMine().first;
      expect(mine.map((e) => e.draft.id), [good.id]);
      expect(mine.single.filesWaiting, 2);
    },
  );

  test(
    '« Annuler » gives the draft back for five seconds, not after',
    () async {
      final draft = workDraft(quantity: 48.5);
      await entries.save(draft);
      expect(await entries.undo(draft.id), isTrue);
      expect(await entries.watchMine().first, isEmpty);
      expect(
        (await entries.readDraft(EntryKind.work))!.toJson(),
        draft.toJson(),
      );

      await entries.save(draft);
      phone.clock.add(EntryRepository.undoTime);
      expect(await entries.undo(draft.id), isFalse);
    },
  );

  test('saving empties the draft of its kind only', () async {
    final delivery = workDraft().copyWith(kind: EntryKind.delivery);
    await entries.saveDraft(delivery);
    final work = workDraft();
    await entries.saveDraft(work);
    await entries.save(work);
    expect(await entries.readDraft(EntryKind.work), isNull);
    expect(await entries.readDraft(EntryKind.delivery), isNotNull);
  });

  test('a ticket and an invoice share one draft: one button', () async {
    final invoice = workDraft().copyWith(kind: EntryKind.paper);
    await entries.saveDraft(invoice);
    expect((await entries.readDraft(EntryKind.cash))!.id, invoice.id);
  });

  test('A2: a correction is a new entry with new files', () async {
    final draft = workDraft(photos: 2, quantity: 90);
    phone.files.kept.addAll(draft.files.map((f) => f.path));
    await entries.save(draft);
    await entries.beginCorrection((await entries.watchMine().first).single);

    final again = (await entries.readDraft(EntryKind.work))!;
    expect(again.correctsId, draft.id);
    expect(again.id, isNot(draft.id));
    expect(again.quantity, 90);
    expect(again.articleId, draft.articleId);
    expect(again.files, hasLength(2));
    final before = {...draft.files.map((f) => f.id)};
    expect(again.files.where((f) => before.contains(f.id)), isEmpty);
    // The first entry has not moved.
    expect((await entries.watchMine().first).single.state, EntryState.saved);
  });

  test('T420: a corrected place does not repeat the wrong one', () async {
    Future<String?> noteOf(String note, {bool corrects = true}) async {
      final draft = placedDraft().copyWith(
        note: () => note,
        correctsId: () => corrects ? EntryRepository.newId() : null,
      );
      await entries.save(draft);
      final mine = await entries.watchMine().first;
      return mine.firstWhere((e) => e.draft.id == draft.id).draft.note;
    }

    const wrong = 'Conduite 1 — Pose de P2 à P3';
    expect(await noteOf(wrong), isNull);
    expect(await noteOf('$wrong\nAvec la pelle'), 'Avec la pelle');
    expect(await noteOf('Avec la pelle'), 'Avec la pelle');
    expect(await noteOf(wrong, corrects: false), wrong);
  });

  test(
    'a late position joins the entry before it leaves, never after',
    () async {
      final draft = workDraft();
      await entries.save(draft);
      await entries.addPosition(draft.id, FakeLocation.here);
      expect(
        (await entries.watchMine().first).single.draft.position!.accuracyM,
        8.5,
      );

      final gone = workDraft();
      await entries.save(gone);
      phone.clock.add(EntryRepository.undoTime);
      await entries.addPosition(gone.id, FakeLocation.here);
      final row = (await entries.watchMine().first).firstWhere(
        (e) => e.draft.id == gone.id,
      );
      expect(row.draft.position, isNull);
    },
  );

  test(
    '« Il manque » reaches the office in French, and comes back as typed',
    () {
      final draft = workDraft().copyWith(
        missing: () => '3 tubes',
        note: () => 'Voir le chauffeur',
      );
      expect(
        draft.toServer()['note'],
        'Il manque : 3 tubes\nVoir le chauffeur',
      );
      final back = EntryDraft.fromJson(draft.toJson());
      expect((back.missing, back.note), ('3 tubes', 'Voir le chauffeur'));
    },
  );
}
