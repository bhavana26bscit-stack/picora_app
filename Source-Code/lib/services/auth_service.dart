import '../core/app_constants.dart';
import '../models/heritage_item.dart';
import '../utils/sha256.dart';
import 'storage_service.dart';

class AuthResult {
  const AuthResult({required this.success, this.user, this.error});

  final bool success;
  final UserAccount? user;
  final String? error;
}

/// Offline-first local authentication service with SHA-256 hashing and lockout protection.
class AuthService {
  AuthService(this._storage);

  final StorageService _storage;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String _hashPassword(String email, String password) {
    return sha256Hex('picora::${email.trim().toLowerCase()}::$password');
  }

  List<UserAccount> _loadUsers() {
    return _storage.getJsonList(AppConstants.keyUsers).map(UserAccount.fromJson).toList();
  }

  Future<void> _saveUsers(List<UserAccount> users) async {
    await _storage.setJsonList(AppConstants.keyUsers, users.map((u) => u.toJson()).toList());
  }

  UserAccount? getCurrentUser() {
    final activeEmail = _storage.getString(AppConstants.keyActiveEmail);
    if (activeEmail == null || activeEmail.isEmpty) return null;
    final users = _loadUsers();
    for (final u in users) {
      if (u.email.toLowerCase() == activeEmail.toLowerCase()) {
        return u;
      }
    }
    return null;
  }

  static String? validateName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your full name.';
    if (v.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your email address.';
    if (!_emailRegex.hasMatch(v)) return 'Please enter a valid email address.';
    return null;
  }

  static String? validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter a password.';
    if (v.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  Duration? getRemainingLockout() {
    final raw = _storage.getString(AppConstants.keyLockoutUntil);
    if (raw == null || raw.isEmpty) return null;
    final until = DateTime.tryParse(raw);
    if (until == null) return null;
    final diff = until.difference(DateTime.now());
    if (diff.isNegative || diff.inSeconds <= 0) return null;
    return diff;
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final nameErr = validateName(name);
    if (nameErr != null) return AuthResult(success: false, error: nameErr);

    final emailErr = validateEmail(email);
    if (emailErr != null) return AuthResult(success: false, error: emailErr);

    final pwErr = validatePassword(password);
    if (pwErr != null) return AuthResult(success: false, error: pwErr);

    if (password != confirmPassword) {
      return const AuthResult(success: false, error: 'Passwords do not match.');
    }

    final normalizedEmail = email.trim().toLowerCase();
    final users = _loadUsers();
    if (users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return const AuthResult(success: false, error: 'An account with this email already exists.');
    }

    final account = UserAccount(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _hashPassword(normalizedEmail, password),
      createdAt: DateTime.now(),
    );

    users.add(account);
    await _saveUsers(users);
    await _storage.setString(AppConstants.keyActiveEmail, normalizedEmail);
    await _storage.setInt(AppConstants.keyFailedAttempts, 0);
    await _storage.remove(AppConstants.keyLockoutUntil);
    return AuthResult(success: true, user: account);
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final lockout = getRemainingLockout();
    if (lockout != null) {
      final secs = lockout.inSeconds;
      return AuthResult(
        success: false,
        error: 'Too many failed attempts. Try again in ${secs}s.',
      );
    }

    final emailErr = validateEmail(email);
    if (emailErr != null) return AuthResult(success: false, error: emailErr);
    if (password.isEmpty) return const AuthResult(success: false, error: 'Please enter your password.');

    final normalizedEmail = email.trim().toLowerCase();
    final users = _loadUsers();
    UserAccount? match;
    for (final u in users) {
      if (u.email.toLowerCase() == normalizedEmail) {
        match = u;
        break;
      }
    }

    final expectedHash = _hashPassword(normalizedEmail, password);
    if (match == null || match.passwordHash != expectedHash) {
      final attempts = _storage.getInt(AppConstants.keyFailedAttempts) + 1;
      await _storage.setInt(AppConstants.keyFailedAttempts, attempts);
      if (attempts >= AppConstants.maxLoginAttempts) {
        final until = DateTime.now().add(AppConstants.lockoutDuration);
        await _storage.setString(AppConstants.keyLockoutUntil, until.toIso8601String());
        return const AuthResult(
          success: false,
          error: 'Account temporarily locked after 5 failed attempts. Try again in 2 minutes.',
        );
      }
      final remaining = AppConstants.maxLoginAttempts - attempts;
      return AuthResult(
        success: false,
        error: 'Invalid email or password ($remaining attempts left).',
      );
    }

    await _storage.setInt(AppConstants.keyFailedAttempts, 0);
    await _storage.remove(AppConstants.keyLockoutUntil);
    await _storage.setString(AppConstants.keyActiveEmail, normalizedEmail);
    return AuthResult(success: true, user: match);
  }

  Future<AuthResult> updateDisplayName(String newName) async {
    final current = getCurrentUser();
    if (current == null) {
      return const AuthResult(success: false, error: 'You are not signed in.');
    }
    final err = validateName(newName);
    if (err != null) return AuthResult(success: false, error: err);

    final users = _loadUsers();
    final updated = current.copyWith(name: newName.trim());
    final next = users.map((u) => u.id == current.id ? updated : u).toList();
    await _saveUsers(next);
    return AuthResult(success: true, user: updated);
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final current = getCurrentUser();
    if (current == null) {
      return const AuthResult(success: false, error: 'You are not signed in.');
    }
    if (current.passwordHash != _hashPassword(current.email, currentPassword)) {
      return const AuthResult(success: false, error: 'Current password is incorrect.');
    }
    final pwErr = validatePassword(newPassword);
    if (pwErr != null) return AuthResult(success: false, error: pwErr);
    if (newPassword != confirmPassword) {
      return const AuthResult(success: false, error: 'New passwords do not match.');
    }

    final users = _loadUsers();
    final updated = current.copyWith(passwordHash: _hashPassword(current.email, newPassword));
    final next = users.map((u) => u.id == current.id ? updated : u).toList();
    await _saveUsers(next);
    return AuthResult(success: true, user: updated);
  }

  Future<void> logout() async {
    await _storage.remove(AppConstants.keyActiveEmail);
  }

  Future<void> deleteCurrentAccount() async {
    final current = getCurrentUser();
    if (current == null) return;
    final users = _loadUsers()..removeWhere((u) => u.id == current.id);
    await _saveUsers(users);
    await _storage.remove(AppConstants.keyActiveEmail);
  }
}
