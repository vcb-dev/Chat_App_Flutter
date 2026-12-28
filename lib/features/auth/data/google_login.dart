import 'package:chat_app/core/config/env.dart';

/// Parse deep link hoặc callback `chatvcb://login?…` (cùng params với web/desktop).
({String? code, String? error}) parseGoogleLoginCallback(Uri uri) {
  return (
    code: uri.queryParameters['login_code'],
    error: uri.queryParameters['login_error'],
  );
}

String googleLoginStartUrl({String client = 'mobile'}) {
  final base = Env.apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
  return '$base/auth/google/start?client=$client';
}