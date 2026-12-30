import '../models/user_account.dart';
import '../storage/password_hasher.dart';
import '../storage/user_storage.dart';

class AuthResult {
  const AuthResult._({required this.success, required this.message, this.user});

  factory AuthResult.ok({required String message, required UserAccount user}) {
    return AuthResult._(success: true, message: message, user: user);
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(success: false, message: message);
  }

  final bool success;
  final String message;
  final UserAccount? user;
}

/// Handles citizen account validation, registration, login, and duplicate
/// account prevention backed by persistent SQLite storage with hashed passwords.
class AuthService {
  AuthService({UserStorage? storage})
    : _storage = storage ?? SqliteUserStorage();

  /// Shared application-wide instance backed by SQLite.
  static AuthService instance = AuthService();

  final UserStorage _storage;
  UserAccount? _currentUser;

  UserAccount? get currentUser => _currentUser;

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your full name.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? validateUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter a username.';
    if (trimmed.length < 3) return 'Username must be at least 3 characters.';
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(trimmed)) {
      return 'Use only letters, numbers, and underscores.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email address.';
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your phone number.';
    final digitsOnly = _normalizePhone(trimmed);
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Please enter a valid phone number (10–15 digits).';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter a password.';
    if (text.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please confirm your password.';
    if (text != password) return 'Passwords do not match.';
    return null;
  }

  static String _normalizePhone(String value) {
    return value.replaceAll(RegExp(r'[^\d]'), '');
  }

  Future<AuthResult> register({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    final validationError =
        validateName(name) ??
        validateUsername(username) ??
        validateEmail(email) ??
        validatePhone(phone) ??
        validatePassword(password) ??
        validateConfirmPassword(confirmPassword, password);

    if (validationError != null) {
      return AuthResult.failure(validationError);
    }

    final cleanName = name.trim();
    final cleanUsername = username.trim();
    final cleanEmail = email.trim();
    final cleanPhone = phone.trim();

    final normalizedUsername = cleanUsername.toLowerCase();
    final normalizedEmail = cleanEmail.toLowerCase();
    final normalizedPhone = _normalizePhone(cleanPhone);

    if (await _storage.existsByUsername(normalizedUsername)) {
      return AuthResult.failure(
        'An account with this username already exists.',
      );
    }
    if (await _storage.existsByEmail(normalizedEmail)) {
      return AuthResult.failure('An account with this email already exists.');
    }
    if (await _storage.existsByPhone(normalizedPhone)) {
      return AuthResult.failure(
        'An account with this phone number already exists.',
      );
    }

    final user = UserAccount(
      name: cleanName,
      username: cleanUsername,
      email: cleanEmail,
      phone: cleanPhone,
    );

    final passwordHash = PasswordHasher.hash(password);
    await _storage.insertUser(
      StoredUserRecord(
        user: user,
        normalizedPhone: normalizedPhone,
        passwordHash: passwordHash,
      ),
    );
    _currentUser = user;

    return AuthResult.ok(message: 'Account created successfully.', user: user);
  }

  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final usernameError = validateUsername(username);
    if (usernameError != null) {
      return AuthResult.failure(usernameError);
    }
    final passwordError = validatePassword(password);
    if (passwordError != null) {
      return AuthResult.failure(passwordError);
    }

    final normalizedUsername = username.trim().toLowerCase();
    final stored = await _storage.findByUsername(normalizedUsername);

    if (stored == null ||
        !PasswordHasher.verify(password, stored.passwordHash)) {
      return AuthResult.failure('Invalid username or password.');
    }

    _currentUser = stored.user;
    return AuthResult.ok(message: 'Signed in successfully.', user: stored.user);
  }

  void logout() {
    _currentUser = null;
  }

  Future<void> reset() async {
    await _storage.clear();
    _currentUser = null;
  }
}
