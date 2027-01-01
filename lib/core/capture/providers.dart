import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'phone_camera.dart';
import 'phone_facts.dart';
import 'phone_files.dart';
import 'phone_location.dart';
import 'phone_scanner.dart';
import 'phone_share.dart';
import 'phone_speaker.dart';
import 'phone_voice.dart';
import 'ports.dart';

final cameraProvider = Provider<CameraPort>((ref) => PhoneCamera());
final scannerProvider = Provider<ScannerPort>((ref) => PhoneScanner());
final voiceProvider = Provider<VoicePort>((ref) => PhoneVoice());
final speakerProvider = Provider<SpeakerPort>((ref) => PhoneSpeaker());

/// The one switch of « Partager » (T197): off, HYDRA is absent from the list of
/// Android. `flutter build apk --dart-define=HYDRA_SHARE_IN=true` turns it on:
/// `build.gradle.kts` reads the same word for the manifest.
const shareInSwitch = bool.fromEnvironment('HYDRA_SHARE_IN');
final shareInProvider = Provider<bool>((ref) => shareInSwitch);

final shareProvider = Provider<SharePort>((ref) => PhoneShare());
final locationProvider = Provider<LocationPort>((ref) => PhoneLocation());
final factsProvider = Provider<FactsPort>((ref) => AndroidFacts());
final fileStoreProvider = Provider<FileStore>((ref) => PhoneFiles());

/// The hour of the phone, replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
