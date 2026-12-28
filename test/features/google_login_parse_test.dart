import 'package:chat_app/features/auth/data/google_login.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseGoogleLoginCallback reads login_code and login_error', () {
    final ok = parseGoogleLoginCallback(
      Uri.parse('chatvcb://login?login_code=abc'),
    );
    expect(ok.code, 'abc');
    expect(ok.error, isNull);

    final err = parseGoogleLoginCallback(
      Uri.parse('chatvcb://login?login_error=denied'),
    );
    expect(err.error, 'denied');
    expect(err.code, isNull);
  });
}