import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/models/places_answer.dart';
import 'package:hydra_v0/core/entries/entry_place.dart';
import 'package:hydra_v0/core/form/place_choice.dart';

void main() {
  const line = WorkLine(
    id: 'l',
    name: 'Conduite 1',
    from: 0,
    to: 125,
    points: [(label: 'P1', pk: 0), (label: 'P2', pk: 54.6)],
    steps: [],
  );
  const step = LineStep(
    label: 'Pose',
    nature: 'WORK',
    next: 40,
    holes: [(from: 10, to: 20)],
  );

  test('« jusqu\'où »: the holes, then points and marks until the end', () {
    final all = howFar(line, step, 40);
    expect((all.first.hole, all.first.from, all.first.to), (true, 10, 20));
    expect(
      [for (final h in all.skip(1)) h.to],
      [50, 54.6, 60, 70, 80, 90, 100, 110, 120, 125],
    );
    expect(all.skip(1).every((h) => h.from == 40), isTrue);
    expect(howFar(line, step, 125), hasLength(1), reason: 'the hole only');
  });

  test('a metre is said from the point before it', () {
    expect(placeOn(line, 0), 'P1');
    expect(placeOn(line, 30), 'P1 + 30 m');
    expect(placeOn(line, 54.6), 'P2');
    expect(placeOn(line, 70), 'P2 + 15 m');
    expect(marksOf(line).first, 0);
    expect(marksOf(line).last, 125);
  });

  test('without internet the next entry begins where the last one ended', () {
    EntryPlace said(String step, num to) =>
        EntryPlace(name: '', lineId: 'l', step: step).between(40, to);
    expect(nextOn(step, 'l', const []), 40);
    expect(nextOn(step, 'l', [said('Pose', 70), said('Pose', 60)]), 70);
    expect(nextOn(step, 'l', [said('Tranchée', 90)]), 40);
    expect(nextOn(step, 'other', [said('Pose', 90)]), 40);
  });

  test('a step of a piece said here is no longer proposed', () {
    const piece = Piece(id: 'p', name: '', done: {'STEEL'}, beforePour: {});
    const form = EntryPlace(name: '', pieceId: 'p', step: 'FORM');
    expect(doneOn(piece, const [form]), {'STEEL', 'FORM'});
  });

  test('what to know: 20 metres around, or the same piece', () {
    const road = KnownThing(kind: 'Route', where: '', lineId: 'l', from: 100);
    const water = KnownThing(kind: 'Eau', where: '', pieceId: 'p');
    const here = EntryPlace(name: '', lineId: 'l', fromPk: 40, toPk: 60);
    expect(knownAt(const [road, water], here), isEmpty);
    expect(knownAt(const [road, water], here.between(40, 85)), [road]);
    expect(
      knownAt(const [road, water], const EntryPlace(name: '', pieceId: 'p')),
      [water],
    );
  });
}
