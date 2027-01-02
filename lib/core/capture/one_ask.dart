import 'dart:async';

/// Android shows one permission question at a time: a second one asked while the
/// first is on the screen is refused at once, and the person never saw it. The
/// first « Travail » asks the camera and the place together: on a slow phone the
/// camera was « refused » by nobody (T425). Each question waits for its turn.
class OneAsk {
  OneAsk({this.longest = const Duration(seconds: 45)});

  /// The camera and the place of the phone share this one.
  static final phone = OneAsk();

  /// A question whose answer never comes must not keep the camera closed.
  final Duration longest;
  Future<void> _before = Future.value();

  Future<T> turn<T>(Future<T> Function() ask) async {
    final before = _before, mine = Completer<void>();
    _before = mine.future;
    try {
      await before.timeout(longest, onTimeout: () {});
      return await ask();
    } finally {
      mine.complete();
    }
  }
}
