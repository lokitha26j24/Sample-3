import 'dart:math';

import 'package:crypto/crypto.dart';

import '../models/user_account.dart';
import '../storage/password_hasher.dart';
import '../storage/session_storage.dart';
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

/// Handles citizen account validation, registration, login, duplicate account
/// prevention, and secure persistent session lifecycle.
class AuthService {
  AuthService({UserStorage? storage, SessionStorage? sessionStorage})
    : _storage = storage ?? SqliteUserStorage(),
      _sessionStorage = sessionStorage ?? SqliteSessionStorage();

  /// Shared application-wide instance backed by SQLite storage.
  static AuthService instance = AuthService();

  static const Duration _sessionDuration = Duration(days: 7);

  final UserStorage _storage;
  final SessionStorage _sessionStorage;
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

  static String _generateSessionTokenHash() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return sha256.convert(bytes).toString();
  }

  Future<void> _persistSession(String normalizedUsername) async {
    final now = DateTime.now();
    await _sessionStorage.saveSession(
      SessionRecord(
        usernameNormalized: normalizedUsername,
        tokenHash: _generateSessionTokenHash(),
        createdAt: now.millisecondsSinceEpoch,
        expiresAt: now.add(_sessionDuration).millisecondsSinceEpoch,
      ),
    );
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
    await _persistSession(normalizedUsername);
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

    await _persistSession(normalizedUsername);
    _currentUser = stored.user;
    return AuthResult.ok(message: 'Signed in successfully.', user: stored.user);
  }

  /// Restores an active, non-expired session if its user record still exists.
  /// Clears invalid or expired sessions automatically.
  Future<UserAccount?> restoreSession({DateTime? now}) async {
    final session = await _sessionStorage.readSession();
    if (session == null || session.isExpired(now: now)) {
      await clearSession();
      return null;
    }

    final stored = await _storage.findByUsername(session.usernameNormalized);
    if (stored == null) {
      await clearSession();
      return null;
    }

    _currentUser = stored.user;
    return stored.user;
  }

  /// Updates editable profile fields for the currently signed-in user.
  Future<AuthResult> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final current = _currentUser;
    if (current == null) {
      return AuthResult.failure('No signed-in user found.');
    }

    final validationError =
        validateName(name) ?? validateEmail(email) ?? validatePhone(phone);
    if (validationError != null) {
      return AuthResult.failure(validationError);
    }

    final cleanName = name.trim();
    final cleanEmail = email.trim();
    final cleanPhone = phone.trim();

    final normalizedEmail = cleanEmail.toLowerCase();
    final normalizedPhone = _normalizePhone(cleanPhone);

    if (normalizedEmail != current.email.toLowerCase() &&
        await _storage.existsByEmail(normalizedEmail)) {
      return AuthResult.failure('An account with this email already exists.');
    }
    if (normalizedPhone != _normalizePhone(current.phone) &&
        await _storage.existsByPhone(normalizedPhone)) {
      return AuthResult.failure(
        'An account with this phone number already exists.',
      );
    }

    final updated = UserAccount(
      name: cleanName,
      username: current.username,
      email: cleanEmail,
      phone: cleanPhone,
    );

    await _storage.updateUser(updated, normalizedPhone);
    _currentUser = updated;
    return AuthResult.ok(
      message: 'Profile updated successfully.',
      user: updated,
    );
  }

  /// Signs out the current user and clears persisted session data.
  Future<void> logout() async {
    await clearSession();
  }

  /// Clears in-memory and persisted session state without deleting users.
  Future<void> clearSession() async {
    _currentUser = null;
    await _sessionStorage.clearSession();
  }

  Future<void> reset() async {
    await clearSession();
    await _storage.clear();
  }
}
