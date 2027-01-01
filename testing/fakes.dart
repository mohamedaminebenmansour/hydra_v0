import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:hydra_v0/core/api/hydra_api.dart';
import 'package:hydra_v0/core/api/models/entry_answers.dart';
import 'package:hydra_v0/core/api/models/evening_answer.dart';
import 'package:hydra_v0/core/api/models/manage_answer.dart';
import 'package:hydra_v0/core/api/models/manage_warning.dart';
import 'package:hydra_v0/core/api/models/sign_in_answer.dart';
import 'package:hydra_v0/core/capture/captured.dart';
import 'package:hydra_v0/core/capture/ports.dart';
import 'package:hydra_v0/core/capture/shared_sound.dart';
import 'package:hydra_v0/core/session/phone_lock.dart';
import 'package:hydra_v0/core/session/token_store.dart';
import 'package:hydra_v0/core/sync/background_job.dart';
import 'package:hydra_v0/core/sync/network_port.dart';
import 'package:hydra_v0/core/sync/reminder.dart';

/// A server in memory that keeps what it received, like the real one: the
/// same id twice is one entry.
class FakeServer implements HydraApi {
  final entries = <String, Map<String, dynamic>>{};
  final files = <String, OutgoingFile>{};
  final pages = <HydraPage, Fetched>{};
  final refusedFiles = <String>{};

  /// The server falls (500) on these entries and files, by id.
  final deadly = <String>{};

  /// The addresses that a server of before does not know.
  final unknownPages = <HydraPage>{};
  int calls = 0;
  String? stoppedToken;
  bool needsCode = false;
  Object? signInError;

  /// Called before each answer: throws to cut the network in the middle.
  void Function(int call) onCall = (_) {};

  /// The answer is lost: the server has it, the phone does not know.
  bool loseAnswer = false;

  /// The answer of the server for one entry, `created` by default.
  EntryResult? Function(Map<String, dynamic> entry) judge = (_) => null;

  void _arrive(String? token) {
    onCall(++calls);
    if (token != null && token == stoppedToken) {
      throw const HydraRefusal(401, 'SIGN_IN', null);
    }
  }

  void _leave() {
    if (loseAnswer) throw const HydraUnreachable('answer lost');
  }

  @override
  Future<SignInAnswer> signIn({
    required String email,
    required String password,
    required String phoneName,
    String? code,
  }) async {
    if (signInError case final e?) throw e;
    return _enter(code);
  }

  /// The good code of the office.
  String officeCode = '48271935';

  @override
  Future<SignInAnswer> signInWithCode({
    required String officeCode,
    required String phoneName,
    String? code,
  }) async {
    if (signInError case final e?) throw e;
    if (officeCode.replaceFirst('HYDRA-', '') != this.officeCode) {
      throw const HydraRefusal(401, 'WRONG_PHONE_CODE', 'Ce code…');
    }
    return _enter(code);
  }

  /// The good code of a subcontractor.
  static const hisCode = '9482719356';

  @override
  Future<SignInAnswer> signInHis({
    required String officeCode,
    required String phoneName,
  }) async {
    if (signInError case final e?) throw e;
    if (officeCode.replaceFirst('HYDRA-ST-', '') != hisCode) {
      throw const HydraRefusal(401, 'WRONG_PHONE_CODE', 'Ce code…');
    }
    return const SignInAnswer(
      token: 'his',
      personId: 'his',
      personName: 'Patron Exemple',
    );
  }

  SignInAnswer _enter(String? code) {
    if (needsCode && code == null) throw const CodeNeeded();
    return const SignInAnswer(
      token: 'token',
      personId: 'person',
      personName: 'Chef Exemple',
    );
  }

  @override
  Future<void> signOut(String token, {bool his = false}) async =>
      _arrive(token);

  @override
  Future<Fetched?> fetch(String token, HydraPage page, {String? etag}) async {
    _arrive(token);
    if (unknownPages.contains(page)) {
      throw const HydraRefusal(404, 'NOT_FOUND', null);
    }
    final found = pages[page];
    return found == null || found.etag == etag ? null : found;
  }

  @override
  Future<List<EntryResult>> sendEntries(
    String token,
    List<Map<String, dynamic>> sent, {
    required DateTime sentAt,
    bool his = false,
  }) async {
    _arrive(token);
    if (sent.any((e) => deadly.contains(e['id']))) throw const HydraFailed(500);
    final answers = [
      for (final e in sent) judge(e) ?? _receive(e['id'] as String, e),
    ];
    _leave();
    return answers;
  }

  EntryResult _receive(String id, Map<String, dynamic> entry) {
    final again = entries.containsKey(id);
    entries.putIfAbsent(id, () => entry);
    return EntryResult(id: id, state: again ? 'duplicate' : 'created');
  }

  /// What the office holds of the day; null for a server of before.
  Map<String, dynamic>? eveningPage;
  final eveningAsked = <String>[];

  @override
  Future<Evening> evening(String token, String siteId, String day) async {
    _arrive(token);
    eveningAsked.add('$siteId $day');
    if (eveningPage case final page?) return Evening.fromJson(page);
    throw const HydraRefusal(404, 'NOT_FOUND', null);
  }

  @override
  Future<void> sendFile(String token, OutgoingFile file) async {
    _arrive(token);
    if (deadly.contains(file.id)) throw const HydraFailed(500);
    if (refusedFiles.contains(file.id)) {
      throw const HydraRefusal(400, 'MEDIA_DAMAGED', null);
    }
    if (!entries.containsKey(file.entryId)) {
      throw const HydraRefusal(404, 'ENTRY_NOT_FOUND', null);
    }
    files[file.id] = file;
    _leave();
  }

  /// The voices of the map that this person played.
  final heard = <String>[];

  @override
  Future<void> sayHeard(String token, String messageId) async {
    _arrive(token);
    if (unknownPages.contains(HydraPage.places)) {
      throw const HydraRefusal(404, 'NOT_FOUND', null);
    }
    heard.add(messageId);
  }

  /// « État du téléphone », the last one at the end. Null: a server of before.
  List<Map<String, Object?>>? states = [];

  @override
  Future<void> tellState(String token, Map<String, Object?> state) async {
    _arrive(token);
    if (states == null) throw const HydraRefusal(404, 'NOT_FOUND', null);
    states!.add(state);
  }

  /// The voices of the office, by entry.
  final voices = <String, List<int>>{};

  @override
  Future<List<int>> officeVoice(String token, String entryId) async {
    _arrive(token);
    return voices[entryId] ??
        (throw const HydraRefusal(404, 'VOICE_NOT_FOUND', null));
  }

  /// The decisions received, and what the server answers to the next ones.
  final decisions = <ManageDecision>[];
  Object? Function(ManageDecision decision) decideError = (_) => null;

  @override
  Future<void> decide(String token, ManageDecision decision) async {
    _arrive(token);
    if (decideError(decision) case final e?) throw e;
    decisions.add(decision);
  }

  /// « Je ne suis pas d'accord » of a subcontractor, as it arrives (T431).
  final saidNo = <Map<String, String>>[];

  @override
  Future<void> sayNo(
    String token, {
    required String contractId,
    required String id,
    required String kind,
    required String lineId,
    required String reason,
  }) async {
    _arrive(token);
    saidNo.add({'kind': kind, 'lineId': lineId, 'reason': reason});
  }

  /// « Pas utile » and « Annuler », as they arrive.
  final warningWords = <Map<String, Object?>>[];

  @override
  Future<void> warningWord(
    String token,
    ManageWarning warning, {
    required bool back,
  }) async {
    _arrive(token);
    warningWords.add(warning.word(back: back));
  }

  /// The pictures of the server, by address.
  final pictures = <String, List<int>>{};

  @override
  Future<List<int>> picture(String token, String path) async {
    _arrive(token);
    return pictures[path] ??
        (throw const HydraRefusal(404, 'PHOTO_NOT_FOUND', null));
  }
}

class FakeFacts implements FactsPort {
  /// Null: Android cannot be asked, as in the background.
  PhoneFacts? facts = const PhoneFacts(
    version: '2.0.0+20',
    model: 'Samsung SM-A127F',
    system: 'Android 11',
    freeMb: 812,
    camera: true,
    place: false,
  );

  @override
  Future<PhoneFacts?> read() async => facts;
}

class FakeSpeaker implements SpeakerPort {
  final played = <String>[];

  @override
  Future<void> play(String path) async => played.add(path);

  @override
  Future<void> stop() async {}
}

class FakeNetwork implements NetworkPort {
  Network link = Network.wifi;

  @override
  Future<Network> now() async => link;

  @override
  Stream<Network> changes() => const Stream.empty();
}

class FakeCamera implements CameraPort {
  CameraAnswer answer = CameraAnswer.ready;
  bool isOpen = false;
  int shots = 0;

  @override
  Future<CameraAnswer> open() async {
    isOpen = answer == CameraAnswer.ready;
    return answer;
  }

  @override
  Widget preview() => const SizedBox.expand();

  @override
  Future<void> setTorch({required bool on}) async {}

  @override
  Future<String> shoot() async => 'raw-${++shots}.jpg';

  @override
  Future<void> close() async => isOpen = false;
}

class FakeScanner implements ScannerPort {
  CameraAnswer answer = CameraAnswer.ready;

  /// The camera sees this text. Null: the camera is closed.
  ValueChanged<String>? see;

  @override
  Future<CameraAnswer> open(ValueChanged<String> onFound) async {
    see = onFound;
    return answer;
  }

  @override
  Widget preview() => const SizedBox(height: 480);

  @override
  Future<void> close() async => see = null;
}

class FakeVoice implements VoicePort {
  bool allowed = true;

  @override
  Future<bool> start(String path) async => allowed;

  @override
  Future<void> stop() async {}
}

class FakeLocation implements LocationPort {
  /// Null: no position.
  Completer<PhonePosition?>? answer;
  int readings = 0;

  /// Where the person stands. Null: far from every line.
  PhonePosition? stands;

  /// In a good open sky, on the line of the examples or beside it.
  static PhonePosition at(double lat, double lng, {double accuracyM = 6}) =>
      PhonePosition(
        lat: lat,
        lng: lng,
        accuracyM: accuracyM,
        at: DateTime.utc(2026, 12, 24, 7, 42),
        mocked: false,
      );

  static final here = PhonePosition(
    lat: 36.806389,
    lng: 10.181667,
    accuracyM: 8.5,
    at: DateTime.utc(2026, 12, 24, 7, 42),
    mocked: false,
  );

  @override
  Future<PhonePosition?> read() {
    readings++;
    return answer?.future ?? Future.value(stands ?? here);
  }
}

class FakeShare implements SharePort {
  final waiting = <SharedSound>[];
  void Function() _arrived = () {};

  /// WhatsApp gives this file while the app is open.
  void give(String name, {int size = 1000}) {
    waiting.add(SharedSound(path: 'cache/$name', name: name, size: size));
    _arrived();
  }

  @override
  Future<List<SharedSound>> take() async {
    final all = [...waiting];
    waiting.clear();
    return all;
  }

  @override
  void onArrival(void Function() arrived) => _arrived = arrived;
}

class FakeFiles implements FileStore {
  final kept = <String>{};

  bool full = false;

  /// The next photo is a broken file.
  bool broken = false;

  /// Where a drawn picture is written for each photo; null: names only.
  Directory? folder;

  @override
  Future<bool> isFull() async => full;

  /// What [olderThan] does not give: written today.
  final fresh = <String>{};

  CapturedFile _keep(String id, MediaKind kind, String path) {
    kept.add(path);
    return CapturedFile(id: id, kind: kind, path: path, sha256: 'sha-$id');
  }

  @override
  Future<String> newPath(String name) async => 'media/$name';

  @override
  Future<CapturedFile> keepPhoto(String id, String rawPath) async {
    if (full) throw const FileSystemException('No space left on device');
    if (broken) throw const UnreadablePhoto();
    final path = '${folder?.path ?? 'media'}/$id.jpg';
    if (folder != null) File('testing/photo.jpg').copySync(path);
    return _keep(id, MediaKind.photo, path);
  }

  @override
  Future<CapturedFile?> keepVoice(String id, String path) async =>
      _keep(id, MediaKind.voice, path);

  /// A name that ends with .pdf is not a sound.
  @override
  Future<CapturedFile?> keepShared(String id, String path) async =>
      path.endsWith('.pdf')
      ? null
      : _keep(id, MediaKind.voice, 'media/$id.audio');

  @override
  Future<CapturedFile?> copy(String id, MediaKind kind, String from) async =>
      kept.contains(from) ? _keep(id, kind, 'media/$id.copy') : null;

  @override
  Future<void> delete(String path) async => kept.remove(path);

  @override
  Future<void> write(String path, List<int> bytes) async {
    kept.add(path);
    fresh.add(path);
  }

  @override
  Future<bool> has(String path) async => kept.contains(path);

  @override
  Future<List<String>> olderThan(DateTime limit) async => [
    ...kept.difference(fresh),
  ];
}

class FakeTokenStore implements TokenStore {
  FakeTokenStore([this.person]);
  SignedIn? person;

  @override
  Future<SignedIn?> read() async => person;

  @override
  Future<void> write(SignedIn? person) async => this.person = person;
}

class FakeJob implements BackgroundJob {
  int asked = 0;

  @override
  Future<void> askOnce() async => asked++;

  /// Android looks again by itself.
  bool looks = false;

  @override
  Future<void> lookOften({required bool on}) async => looks = on;
}

class FakeReminder implements Reminder {
  DateTime? at;
  String? body;

  @override
  Future<void> set(DateTime at, ReminderWords words) async {
    this.at = at;
    body = words.body;
  }

  @override
  Future<void> clear() async => at = body = null;

  /// What Android answers to « allow notifications ? ».
  bool allows = true;
  int askedAndroid = 0;

  /// The news said, with their hour. Null: at once.
  final said = <(DateTime?, String)>[];
  void Function() _touched = () {};
  void touch() => _touched();

  @override
  Future<bool> allowed() async {
    askedAndroid++;
    return allows;
  }

  @override
  Future<void> news(DateTime? at, ReminderWords words) async =>
      said.add((at, words.body));

  @override
  Future<void> clearNews() async {}

  @override
  Future<void> listen(void Function() onNews) async => _touched = onNews;
}

class FakeLock implements PhoneLock {
  bool opens = true;
  int asked = 0;

  @override
  Future<bool> open(String reason) async {
    asked++;
    return opens;
  }
}

/// A clock that the test moves.
class FakeClock {
  DateTime time = DateTime(2026, 12, 24, 8);
  DateTime now() => time;
  void add(Duration d) => time = time.add(d);
}
