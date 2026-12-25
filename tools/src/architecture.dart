/// The table of `docs/ARCHITECTURE.md` §3 and §6, in a form the guards read.
/// Change both together.
library;

const maxFileLines = 400;
const maxFunctionLines = 60;
const maxBuildLines = 80;

/// One file of texts for each, with the same keys (rule K4).
const appLanguages = ['fr', 'ar', 'en'];

/// Packages any part of the app may use.
const commonPackages = {
  'flutter',
  'flutter_localizations',
  'material_ui',
  'cupertino_ui',
  'flutter_riverpod',
  'intl',
};

/// Packages a feature may use beside [commonPackages]. Everything else (camera,
/// position, database, HTTP) stays behind an adapter of `core/`.
const featurePackages = {'go_router'};

/// What each folder of `core/` may use: other folders of `core/`, and the
/// packages it wraps.
const coreFolders = <String, ({Set<String> folders, Set<String> packages})>{
  'l10n': (folders: {}, packages: {}),
  // Our drawings are SVG files, read in one place: `pictures.dart`.
  'ui': (folders: {'l10n'}, packages: {'flutter_svg'}),
  'db': (
    folders: {},
    packages: {'drift', 'drift_flutter', 'sqlite3', 'path', 'path_provider'},
  ),
  'api': (folders: {}, packages: {'http'}),
  'session': (
    folders: {'api', 'db'},
    packages: {
      'drift',
      'flutter_secure_storage',
      'device_info_plus',
      'local_auth',
    },
  ),
  'capture': (
    folders: {},
    packages: {
      'camera',
      'crypto',
      'flutter_image_compress',
      'geolocator',
      'path',
      'path_provider',
      'permission_handler',
      'just_audio',
      'record',
      'zxing2',
    },
  ),
  'entries': (
    folders: {'api', 'capture', 'db', 'session'},
    packages: {'drift', 'uuid'},
  ),
  'sync': (
    folders: {'api', 'capture', 'db', 'entries', 'session'},
    packages: {
      'connectivity_plus',
      'drift',
      'flutter_local_notifications',
      'timezone',
      'workmanager',
    },
  ),
  // The camera, the draft and « Envoyer » that every action shares.
  'form': (
    folders: {'api', 'capture', 'entries', 'l10n', 'session', 'sync', 'ui'},
    packages: {'go_router'},
  ),
};

/// Never in the app, whatever the folder (rule C1).
const refusedPackages = {'image_picker', 'file_picker', 'photo_manager'};

/// Never in a manifest of the app (rule C4).
const refusedPermissions = {
  'ACCESS_BACKGROUND_LOCATION',
  'NSLocationAlwaysUsageDescription',
  'NSLocationAlwaysAndWhenInUseUsageDescription',
};
