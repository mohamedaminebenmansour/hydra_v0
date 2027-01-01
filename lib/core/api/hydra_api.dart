import 'models/entry_answers.dart';
import 'models/evening_answer.dart';
import 'models/manage_answer.dart';
import 'models/manage_warning.dart';
import 'models/sign_in_answer.dart';

/// What the app asks the server. `HttpHydraApi` in the app, a fake in tests.
abstract interface class HydraApi {
  /// Throws [CodeNeeded] when the person uses the sign-in in two steps.
  Future<SignInAnswer> signIn({
    required String email,
    required String password,
    required String phoneName,
    String? code,
  });

  /// With the code shown by the office: the text of its image, or its digits.
  Future<SignInAnswer> signInWithCode({
    required String officeCode,
    required String phoneName,
    String? code,
  });

  /// The same for a person of a subcontractor (T381): another door of the
  /// server, and a token that opens only his own pages.
  Future<SignInAnswer> signInHis({
    required String officeCode,
    required String phoneName,
  });

  Future<void> signOut(String token, {bool his = false});

  /// The answer of one address, or null when nothing changed since [etag].
  Future<Fetched?> fetch(String token, HydraPage page, {String? etag});

  /// One answer per entry: a bad one never stops the others. [his]: what a
  /// subcontractor proposes (T384).
  Future<List<EntryResult>> sendEntries(
    String token,
    List<Map<String, dynamic>> entries, {
    required DateTime sentAt,
    bool his = false,
  });

  /// What the office holds of one day (yyyy-MM-dd) of one site.
  Future<Evening> evening(String token, String siteId, String day);

  Future<void> sendFile(String token, OutgoingFile file);

  /// This person played this voice of the map.
  Future<void> sayHeard(String token, String messageId);

  /// « État du téléphone »: how this phone is (T408). Never what was recorded.
  Future<void> tellState(String token, Map<String, Object?> state);

  /// What the office said with its voice when it refused this entry, or what
  /// was left on the map.
  Future<List<int>> officeVoice(String token, String entryId);

  /// A decision of « Gestion » (T382). Throws [HydraRefusal] 409 when somebody
  /// decided before, or when what was read changed.
  Future<void> decide(String token, ManageDecision decision);

  /// « Je ne suis pas d'accord » of a subcontractor, on one line of his account
  /// (T431). Twice the same [id] is once. [kind]: ATTACHMENT, CHARGE, PAYMENT.
  Future<void> sayNo(
    String token, {
    required String contractId,
    required String id,
    required String kind,
    required String lineId,
    required String reason,
  });

  /// « Pas utile » on a warning of « Gestion », or [back] (T385).
  Future<void> warningWord(
    String token,
    ManageWarning warning, {
    required bool back,
  });

  /// A picture of « Gestion », by its address.
  Future<List<int>> picture(String token, String path);
}

enum HydraPage {
  start('/api/mobile/start'),
  mine('/api/mobile/entries'),
  money('/api/mobile/money'),
  places('/api/mobile/places'),
  manage('/api/mobile/manage'),
  his('/api/sub/start'),
  hisWork('/api/sub/work'),
  hisMine('/api/sub/entries');

  const HydraPage(this.path);
  final String path;
}

class Fetched {
  const Fetched(this.body, this.etag);
  final String body;
  final String? etag;
}

class OutgoingFile {
  const OutgoingFile({
    required this.id,
    required this.entryId,
    required this.kind,
    required this.sha256,
    required this.path,
  });

  final String id;
  final String entryId;
  final String kind;
  final String sha256;
  final String path;
}

/// The server answered no. [message] is in French, for the person.
class HydraRefusal implements Exception {
  const HydraRefusal(this.status, this.code, this.message);
  final int status;
  final String code;
  final String? message;

  /// The token is stopped, or too old: sign in again, nothing is lost.
  bool get mustSignIn => status == 401;

  @override
  String toString() => 'HydraRefusal($status, $code)';
}

/// No answer: no network, or the server does not reply.
class HydraUnreachable implements Exception {
  const HydraUnreachable(this.cause);
  final Object cause;

  @override
  String toString() => 'HydraUnreachable($cause)';
}

/// The server answers, but falls on this request (500…). The next one can pass:
/// what stops here must not stop the rest.
class HydraFailed extends HydraUnreachable {
  const HydraFailed(int super.status);
}

class CodeNeeded implements Exception {
  const CodeNeeded();
}
