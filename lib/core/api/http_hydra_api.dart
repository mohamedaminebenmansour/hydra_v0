import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'hydra_api.dart';
import 'models/entry_answers.dart';
import 'models/evening_answer.dart';
import 'models/manage_answer.dart';
import 'models/manage_warning.dart';
import 'models/sign_in_answer.dart';

/// One connection, reused: each new one keeps the radio awake (PERFORMANCE §1).
class HttpHydraApi implements HydraApi {
  HttpHydraApi(this._server, [http.Client? client])
    : _http = client ?? http.Client();

  final Uri _server;
  final http.Client _http;

  static const _answerTime = Duration(seconds: 30);
  static const _fileTime = Duration(minutes: 3);

  @override
  Future<SignInAnswer> signIn({
    required String email,
    required String password,
    required String phoneName,
    String? code,
  }) => _signIn({
    'email': email,
    'password': password,
    'code': code,
    'phoneName': phoneName,
  });

  @override
  Future<SignInAnswer> signInWithCode({
    required String officeCode,
    required String phoneName,
    String? code,
  }) =>
      _signIn({'phoneCode': officeCode, 'code': code, 'phoneName': phoneName});

  @override
  Future<SignInAnswer> signInHis({
    required String officeCode,
    required String phoneName,
  }) =>
      _signIn({'code': officeCode, 'phoneName': phoneName}, '/api/sub/sign-in');

  Future<SignInAnswer> _signIn(
    Map<String, String?> who, [
    String door = '/api/mobile/sign-in',
  ]) async {
    final answer = await _send(_request('POST', door)..body = jsonEncode(who));
    if (answer.statusCode == HttpStatus.accepted) throw const CodeNeeded();
    return SignInAnswer.fromJson(_json(answer));
  }

  @override
  Future<void> signOut(String token, {bool his = false}) => _send(
    _request(
      'POST',
      his ? '/api/sub/sign-out' : '/api/mobile/sign-out',
      token: token,
    ),
  );

  @override
  Future<Fetched?> fetch(String token, HydraPage page, {String? etag}) async {
    final request = _request('GET', page.path, token: token);
    if (etag != null) request.headers['If-None-Match'] = etag;
    final answer = await _send(request);
    if (answer.statusCode == HttpStatus.notModified) return null;
    return Fetched(utf8.decode(answer.bodyBytes), answer.headers['etag']);
  }

  @override
  Future<List<EntryResult>> sendEntries(
    String token,
    List<Map<String, dynamic>> entries, {
    required DateTime sentAt,
    bool his = false,
  }) async {
    final page = his ? HydraPage.hisMine : HydraPage.mine;
    final answer = await _send(
      _request('POST', page.path, token: token)
        ..body = jsonEncode({
          'sentAt': sentAt.toUtc().toIso8601String(),
          'entries': entries,
        }),
    );
    return [
      for (final r in _json(answer)['results'] as List)
        EntryResult.fromJson(r as Map<String, dynamic>),
    ];
  }

  @override
  Future<Evening> evening(String token, String siteId, String day) async =>
      Evening.fromJson(
        _json(
          await _send(
            _request(
              'GET',
              '/api/mobile/evening',
              token: token,
              query: {'projectId': siteId, 'day': day},
            ),
          ),
        ),
      );

  @override
  Future<void> sendFile(String token, OutgoingFile file) async {
    final request = _request(
      'PUT',
      '/api/mobile/media/${file.id}',
      token: token,
      query: {
        'entryId': file.entryId,
        'kind': file.kind,
        'sha256': file.sha256,
      },
    )..headers['content-type'] = 'application/octet-stream';
    request.bodyBytes = await File(file.path).readAsBytes();
    await _send(request, _fileTime);
  }

  @override
  Future<void> sayHeard(String token, String messageId) => _send(
    _request('POST', '/api/mobile/places/heard', token: token)
      ..body = jsonEncode({
        'ids': [messageId],
      }),
  );

  @override
  Future<void> tellState(String token, Map<String, Object?> state) => _send(
    _request('PUT', '/api/mobile/state', token: token)
      ..body = jsonEncode(state),
  );

  @override
  Future<List<int>> officeVoice(String token, String entryId) async =>
      (await _send(
        _request('GET', '/api/mobile/answers/$entryId/voice', token: token),
        _fileTime,
      )).bodyBytes;

  @override
  Future<void> decide(String token, ManageDecision decision) => _send(
    _request('POST', '/api/mobile/manage/decide', token: token)
      ..body = jsonEncode(decision.toJson()),
  );

  @override
  Future<void> sayNo(
    String token, {
    required String contractId,
    required String id,
    required String kind,
    required String lineId,
    required String reason,
  }) => _send(
    _request('POST', '/api/sub/contracts/$contractId/answer', token: token)
      ..body = jsonEncode({
        'id': id,
        'kind': kind,
        'refId': lineId,
        'reason': reason,
      }),
  );

  @override
  Future<void> warningWord(
    String token,
    ManageWarning warning, {
    required bool back,
  }) => _send(
    _request('POST', '/api/mobile/manage/warnings', token: token)
      ..body = jsonEncode(warning.word(back: back)),
  );

  @override
  Future<List<int>> picture(String token, String path) async =>
      (await _send(_request('GET', path, token: token), _fileTime)).bodyBytes;

  http.Request _request(
    String method,
    String path, {
    String? token,
    Map<String, String>? query,
  }) {
    final request = http.Request(
      method,
      _server.replace(path: path, queryParameters: query),
    );
    request.headers['content-type'] = 'application/json; charset=utf-8';
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    return request;
  }

  Future<http.Response> _send(
    http.Request request, [
    Duration limit = _answerTime,
  ]) async {
    final http.Response answer;
    try {
      answer = await http.Response.fromStream(
        await _http.send(request).timeout(limit),
      ).timeout(limit);
    } on IOException catch (e) {
      throw HydraUnreachable(e);
    } on TimeoutException catch (e) {
      throw HydraUnreachable(e);
    } on http.ClientException catch (e) {
      throw HydraUnreachable(e);
    }
    if (answer.statusCode >= 500) throw HydraFailed(answer.statusCode);
    if (answer.statusCode >= 400) throw _refusal(answer);
    return answer;
  }

  static Map<String, dynamic> _json(http.Response answer) =>
      jsonDecode(utf8.decode(answer.bodyBytes)) as Map<String, dynamic>;

  static HydraRefusal _refusal(http.Response answer) {
    try {
      final body = _json(answer);
      return HydraRefusal(
        answer.statusCode,
        body['code'] as String? ?? 'REFUSED',
        body['message'] as String?,
      );
    } on FormatException {
      return HydraRefusal(answer.statusCode, 'REFUSED', null);
    } on TypeError {
      return HydraRefusal(answer.statusCode, 'REFUSED', null);
    }
  }
}
