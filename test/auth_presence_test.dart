import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// AuthService talks to Firebase directly, so it cannot be unit-tested
// without mocks. These checks guard the two regressions fixed on
// 2026-12-30 by reading the source instead.
void main() {
  final auth = File('lib/services/auth_service.dart').readAsStringSync();
  final login = File('lib/screens/login_screen.dart').readAsStringSync();
  final signup = File('lib/screens/signup_screen.dart').readAsStringSync();

  test('sign up saves the new user as online', () {
    // The user goes straight to the home screen after signing up, so
    // saving isOnline: false showed them offline until the next login.
    final signUp = auth.substring(
      auth.indexOf('Future<User?> signUp'),
      auth.indexOf('Future<User?> login'),
    );
    expect(signUp, contains("'isOnline': true"));
    expect(signUp, isNot(contains("'isOnline': false")));
  });

  test('auth screens and service do not print user details', () {
    // print() output ships in release builds too; the old prints leaked
    // the email, uid and full User object to the device log.
    for (final source in [auth, login, signup]) {
      expect(source, isNot(contains('print(')));
    }
  });

  test('presence updates cannot block login or logout', () {
    // Both presence writes sit in their own try/catch, so a Firestore
    // failure cannot fail a good login or keep a user signed in.
    expect(auth, contains('Presence is best-effort'));
    final logout = auth.substring(auth.indexOf('Future<void> logout'));
    expect(logout.indexOf('catch'), lessThan(logout.indexOf('signOut')));
  });
}
