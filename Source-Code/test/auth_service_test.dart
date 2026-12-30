import 'package:flutter_test/flutter_test.dart';
import 'package:servora/services/auth_service.dart';
import 'package:servora/storage/password_hasher.dart';
import 'package:servora/storage/user_storage.dart';

void main() {
  late InMemoryUserStorage storage;
  late AuthService authService;

  setUp(() {
    storage = InMemoryUserStorage();
    authService = AuthService(storage: storage);
  });

  test(
    'PasswordHasher produces unique salted PBKDF2 hashes and verifies them',
    () {
      final hash1 = PasswordHasher.hash('SecurePass123');
      final hash2 = PasswordHasher.hash('SecurePass123');

      expect(hash1, isNot(equals('SecurePass123')));
      expect(hash1, isNot(equals(hash2)));
      expect(hash1.startsWith('pbkdf2_sha256\$'), isTrue);
      expect(PasswordHasher.verify('SecurePass123', hash1), isTrue);
      expect(PasswordHasher.verify('WrongPassword', hash1), isFalse);
      expect(PasswordHasher.verify('SecurePass123', 'invalid_hash'), isFalse);
    },
  );

  test(
    'registers with hashed password and logs in a valid citizen account',
    () async {
      final registerResult = await authService.register(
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

      final stored = await storage.findByUsername('asha_rao');
      expect(stored, isNotNull);
      expect(stored!.passwordHash, isNot(equals('SecurePass123')));
      expect(
        PasswordHasher.verify('SecurePass123', stored.passwordHash),
        isTrue,
      );

      authService.logout();
      expect(authService.currentUser, isNull);

      final loginResult = await authService.login(
        username: 'ASHA_RAO',
        password: 'SecurePass123',
      );
      expect(loginResult.success, isTrue);
      expect(authService.currentUser?.name, 'Asha Rao');
    },
  );

  test('prevents duplicate username, email, and phone registration', () async {
    final first = await authService.register(
      name: 'Asha Rao',
      username: 'asha_rao',
      email: 'asha@example.com',
      phone: '+1 555 010 1234',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );
    expect(first.success, isTrue);

    final dupUsername = await authService.register(
      name: 'Other User',
      username: 'Asha_Rao',
      email: 'other@example.com',
      phone: '+1 555 010 5678',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );
    expect(dupUsername.success, isFalse);
    expect(dupUsername.message, contains('username'));

    final dupEmail = await authService.register(
      name: 'Other User',
      username: 'other_user',
      email: 'ASHA@example.com',
      phone: '+1 555 010 5678',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );
    expect(dupEmail.success, isFalse);
    expect(dupEmail.message, contains('email'));

    final dupPhone = await authService.register(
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

  test('rejects invalid login credentials and mismatched passwords', () async {
    final mismatch = await authService.register(
      name: 'Asha Rao',
      username: 'asha_rao',
      email: 'asha@example.com',
      phone: '+1 555 010 1234',
      password: 'SecurePass123',
      confirmPassword: 'WrongPassword',
    );
    expect(mismatch.success, isFalse);
    expect(mismatch.message, 'Passwords do not match.');

    await authService.register(
      name: 'Asha Rao',
      username: 'asha_rao',
      email: 'asha@example.com',
      phone: '+1 555 010 1234',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );

    final wrongPass = await authService.login(
      username: 'asha_rao',
      password: 'WrongPassword',
    );
    expect(wrongPass.success, isFalse);
    expect(wrongPass.message, 'Invalid username or password.');

    final unknownUser = await authService.login(
      username: 'nobody_here',
      password: 'SecurePass123',
    );
    expect(unknownUser.success, isFalse);
    expect(unknownUser.message, 'Invalid username or password.');
  });
}
