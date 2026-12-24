import 'package:flutter/foundation.dart';

/// `POST /api/mobile/sign-in`: the token is shown once.
@immutable
class SignInAnswer {
  const SignInAnswer({
    required this.token,
    required this.personId,
    required this.personName,
  });

  factory SignInAnswer.fromJson(Map<String, dynamic> json) => SignInAnswer(
    token: json['token'] as String,
    personId: json['personId'] as String,
    personName: json['personName'] as String,
  );

  final String token;
  final String personId;
  final String personName;
}
