import 'package:flutter_test/flutter_test.dart';
import 'package:servora/services/auth_service.dart';

void main() {
  late AuthService authService;

  setUp(() {
    authService = AuthService();
  });

  test('registers and logs in a valid citizen account', () {
    final registerResult = authService.register(
      name: 'Asha Rao',
      username: 'asha_rao',
      email: 'asha@example.com',
      phone: '+1 555 010 1234',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );

    expect(registerResult.success, isTrue);
    expect(registerResult.user?.username, 'asha_rao');
    expect(authService.currentUser?.email, 'asha@example.com');

    authService.logout();
    expect(authService.currentUser, isNull);

    final loginResult = authService.login(
      username: 'ASHA_RAO',
      password: 'SecurePass123',
    );
    expect(loginResult.success, isTrue);
    expect(authService.currentUser?.name, 'Asha Rao');
  });

  test('prevents duplicate username, email, and phone registration', () {
    final first = authService.register(
      name: 'Asha Rao',
      username: 'asha_rao',
      email: 'asha@example.com',
      phone: '+1 555 010 1234',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );
    expect(first.success, isTrue);

    final dupUsername = authService.register(
      name: 'Other User',
      username: 'Asha_Rao',
      email: 'other@example.com',
      phone: '+1 555 010 5678',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );
    expect(dupUsername.success, isFalse);
    expect(dupUsername.message, contains('username'));

    final dupEmail = authService.register(
      name: 'Other User',
      username: 'other_user',
      email: 'ASHA@example.com',
      phone: '+1 555 010 5678',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );
    expect(dupEmail.success, isFalse);
    expect(dupEmail.message, contains('email'));

    final dupPhone = authService.register(
      name: 'Other User',
      username: 'other_user',
      email: 'other@example.com',
      phone: '1-555-010-1234',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );
    expect(dupPhone.success, isFalse);
    expect(dupPhone.message, contains('phone'));
  });

  test('rejects invalid login credentials and mismatched passwords', () {
    final mismatch = authService.register(
      name: 'Asha Rao',
      username: 'asha_rao',
      email: 'asha@example.com',
      phone: '+1 555 010 1234',
      password: 'SecurePass123',
      confirmPassword: 'WrongPassword',
    );
    expect(mismatch.success, isFalse);
    expect(mismatch.message, 'Passwords do not match.');

    authService.register(
      name: 'Asha Rao',
      username: 'asha_rao',
      email: 'asha@example.com',
      phone: '+1 555 010 1234',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );

    final wrongPass = authService.login(
      username: 'asha_rao',
      password: 'WrongPassword',
    );
    expect(wrongPass.success, isFalse);
    expect(wrongPass.message, 'Invalid username or password.');

    final unknownUser = authService.login(
      username: 'nobody_here',
      password: 'SecurePass123',
    );
    expect(unknownUser.success, isFalse);
    expect(unknownUser.message, 'Invalid username or password.');
  });
}
