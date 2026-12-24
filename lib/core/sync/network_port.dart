import 'package:connectivity_plus/connectivity_plus.dart';

enum Network { none, mobile, wifi }

abstract interface class NetworkPort {
  Future<Network> now();
  Stream<Network> changes();
}

class PhoneNetwork implements NetworkPort {
  final _plugin = Connectivity();

  @override
  Future<Network> now() async => _best(await _plugin.checkConnectivity());

  @override
  Stream<Network> changes() => _plugin.onConnectivityChanged.map(_best);

  static Network _best(List<ConnectivityResult> found) {
    if (found.contains(ConnectivityResult.wifi) ||
        found.contains(ConnectivityResult.ethernet)) {
      return Network.wifi;
    }
    return found.every((r) => r == ConnectivityResult.none)
        ? Network.none
        : Network.mobile;
  }
}
