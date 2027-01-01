import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/capture/one_ask.dart';

void main() {
  test('the second question waits until the first is answered', () async {
    final asks = OneAsk(), place = Completer<String>(), said = <String>[];
    final first = asks.turn(() => place.future);
    final camera = asks.turn(() async {
      said.add('camera');
      return 'yes';
    });
    await pumpEventQueue();
    expect(said, isEmpty);
    place.complete('no');
    expect(await first, 'no');
    expect(await camera, 'yes');
  });

  test('a question that fails gives its turn back', () async {
    final asks = OneAsk();
    await expectLater(
      asks.turn<void>(() async => throw Exception('closed')),
      throwsException,
    );
    expect(await asks.turn(() async => 1), 1);
  });

  test(
    'a question without an answer does not keep the camera closed',
    () async {
      final asks = OneAsk(longest: const Duration(milliseconds: 10));
      unawaited(asks.turn(() => Completer<void>().future));
      expect(await asks.turn(() async => 'open'), 'open');
    },
  );
}
