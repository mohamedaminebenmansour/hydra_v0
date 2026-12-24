import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'http_hydra_api.dart';
import 'hydra_api.dart';

/// Given when building: `--dart-define=HYDRA_URL=…` (rule K10).
const hydraUrl = String.fromEnvironment('HYDRA_URL');

final hydraApiProvider = Provider<HydraApi>(
  (ref) => HttpHydraApi(Uri.parse(hydraUrl)),
);
