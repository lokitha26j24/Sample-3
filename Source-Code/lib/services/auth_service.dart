import '../models/user_account.dart';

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

class _StoredAccount {
  const _StoredAccount({
    required this.user,
    required this.normalizedPhone,
    required this.password,
  });

  final UserAccount user;
  final String normalizedPhone;
  final String password;
}

/// Handles citizen account validation, registration, login, and duplicate
/// account prevention.
class AuthService {
  AuthService();

  /// Shared application-wide instance for the current session.
  static final AuthService instance = AuthService();

  final Map<String, _StoredAccount> _accountsByUsername = {};
  final Set<String> _registeredEmails = {};
  final Set<String> _registeredPhones = {};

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

  AuthResult register({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) {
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

    if (_accountsByUsername.containsKey(normalizedUsername)) {
      return AuthResult.failure(
        'An account with this username already exists.',
      );
    }
    if (_registeredEmails.contains(normalizedEmail)) {
      return AuthResult.failure('An account with this email already exists.');
    }
    if (_registeredPhones.contains(normalizedPhone)) {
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

    _accountsByUsername[normalizedUsername] = _StoredAccount(
      user: user,
      normalizedPhone: normalizedPhone,
      password: password,
    );
    _registeredEmails.add(normalizedEmail);
    _registeredPhones.add(normalizedPhone);
    _currentUser = user;

    return AuthResult.ok(message: 'Account created successfully.', user: user);
  }

  AuthResult login({required String username, required String password}) {
    final usernameError = validateUsername(username);
    if (usernameError != null) {
      return AuthResult.failure(usernameError);
    }
    final passwordError = validatePassword(password);
    if (passwordError != null) {
      return AuthResult.failure(passwordError);
    }

    final normalizedUsername = username.trim().toLowerCase();
    final stored = _accountsByUsername[normalizedUsername];

    if (stored == null || stored.password != password) {
      return AuthResult.failure('Invalid username or password.');
    }

    _currentUser = stored.user;
    return AuthResult.ok(message: 'Signed in successfully.', user: stored.user);
  }

  void logout() {
    _currentUser = null;
  }

  void reset() {
    _accountsByUsername.clear();
    _registeredEmails.clear();
    _registeredPhones.clear();
    _currentUser = null;
  }
}
