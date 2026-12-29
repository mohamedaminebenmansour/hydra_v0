import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/api/models/places_answer.dart';
import 'package:hydra_v0/core/entries/entry_place.dart';
import 'package:hydra_v0/core/form/place_here.dart';

import '../../../testing/fakes.dart';
import '../../../testing/phone.dart';

/// T370: where the person stands, on a line drawn by the office.
void main() {
  final line = PlacesAnswer.fromJson(
    jsonDecode(example('places-response')) as Map<String, dynamic>,
  ).site(siteId)!.lines.single;

  /// The same line, some metres to the east.
  WorkLine beside(double degrees) => WorkLine(
    id: 'beside',
    name: 'Conduite 2',
    from: line.from,
    to: line.to,
    points: line.points,
    steps: line.steps,
    drawn: [
      for (final p in line.drawn) (pk: p.pk, lat: p.lat, lng: p.lng + degrees),
    ],
  );

  test('the nearest mark of the line, within the reach of the position', () {
    final near = linesNear([line], FakeLocation.at(36.80073, 10.18005));
    expect(near.single.mark, 80);
    expect(near.single.away, closeTo(4.5, 1));
    // Past the end: the end.
    expect(linesNear([line], FakeLocation.at(36.8019, 10.18)).single.mark, 200);
    expect(linesNear([line], FakeLocation.at(36.80073, 10.181)), isEmpty);
    expect(
      linesNear([line], FakeLocation.at(36.80073, 10.18, accuracyM: 60)),
      isEmpty,
    );
  });

  test('two lines in one trench: both, the phone does not choose', () {
    final at = FakeLocation.at(36.80073, 10.18);
    expect(linesNear([line, beside(.00006)], at), hasLength(2));
    expect(linesNear([line, beside(.0002)], at).single.line.id, line.id);
  });

  test('up to here: from where it stopped, never backwards', () {
    final near = linesNear([line], FakeLocation.at(36.8009, 10.18)).single;
    final steps = {line.id: 'Pose'};
    final place = upToHere(near, steps, const [])!;
    expect((place.step, place.fromPk, place.toPk), ('Pose', 60, 100));
    // This phone already said 100 without network.
    expect(
      upToHere(near, steps, [
        EntryPlace(name: '', lineId: line.id, step: 'Pose').between(60, 100),
      ]),
      isNull,
    );
    expect(upToHere(near, const {}, const []), isNull);
  });
}
