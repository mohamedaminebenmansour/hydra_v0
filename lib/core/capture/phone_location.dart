import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'captured.dart';
import 'one_ask.dart';
import 'ports.dart';

class PhoneLocation implements LocationPort {
  static const _longest = Duration(seconds: 10);

  /// A position of the last minute is good enough: the GPS stays asleep.
  static const _fresh = Duration(minutes: 1);

  @override
  Future<PhonePosition?> read() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var allowed = await Geolocator.checkPermission();
      if (allowed == LocationPermission.denied) {
        allowed = await OneAsk.phone.turn(Geolocator.requestPermission);
      }
      if (allowed == LocationPermission.denied ||
          allowed == LocationPermission.deniedForever) {
        return null;
      }
      return _toPhone(await _current());
    } on Exception {
      // No position is an answer: the entry leaves without it (rule C3).
      return null;
    }
  }

  Future<Position> _current() async {
    final last = await Geolocator.getLastKnownPosition();
    if (last != null &&
        last.accuracy <= 20 &&
        DateTime.now().difference(last.timestamp) < _fresh) {
      return last;
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: _longest,
      ),
    );
  }

  PhonePosition _toPhone(Position p) => PhonePosition(
    lat: p.latitude,
    lng: p.longitude,
    accuracyM: p.accuracy,
    at: p.timestamp,
    mocked: p.isMocked,
  );
}
