import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matrial/core/services/auth_service.dart';
import 'package:matrial/features/auth/login_screen.dart';

void main() {
  group('AuthService validation', () {
    test('valid email addresses are accepted', () {
      expect(AuthService.isValidEmail('user@example.com'), isTrue);
      expect(AuthService.isValidEmail('nama.toko@materialku.id'), isTrue);
    });

    test('invalid email addresses are rejected', () {
      expect(AuthService.isValidEmail('user@'), isFalse);
      expect(AuthService.isValidEmail(''), isFalse);
    });

    test('strong password rules are enforced', () {
      expect(AuthService.isStrongPassword('Abc12345!'), isTrue);
      expect(AuthService.isStrongPassword('12345'), isFalse);
    });

    test('friendly firebase errors explain missing configuration', () {
      final message = AuthService.friendlyMessageForFirebaseCode(
        'NOT_INITIALIZED',
        isLogin: true,
      );
      expect(message, contains('Firebase belum dikonfigurasi'));
      expect(
        AuthService.friendlyMessageForFirebaseCode(
          'ERROR_ABORTED_BY_USER',
          isGoogle: true,
        ),
        'Login Google dibatalkan.',
      );
    });
  });

  testWidgets('login screen shows credential fields and submit button', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('NOMOR HP ATAU EMAIL'), findsOneWidget);
    expect(find.text('KATA SANDI'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Masuk'), findsOneWidget);
  });
}
