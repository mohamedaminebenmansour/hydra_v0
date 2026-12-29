import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The version tried by hand, on a server with invented data (T368). Given when
/// building, like the address: `--dart-define=HYDRA_TEST=true`, and
/// `HYDRA_VERSION`, the number of the build on GitHub.
/// `android/app/build.gradle.kts` reads the same word for the name of the app.
class TestVersion {
  const TestVersion({required this.number, required this.server});

  final String number;

  /// The name of the server only: enough to see that it is the right one.
  final String server;
}

const _isTest = bool.fromEnvironment('HYDRA_TEST');
const _number = String.fromEnvironment('HYDRA_VERSION', defaultValue: '0');
const _address = String.fromEnvironment('HYDRA_URL');

/// Null in the real app: nothing is shown.
final testVersionProvider = Provider<TestVersion?>(
  (ref) => _isTest
      ? TestVersion(number: _number, server: Uri.parse(_address).host)
      : null,
);
