import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_session.dart';

/// Result returned by [AuthService] login and registration calls.
class AuthResult {
  const AuthResult._({
    required this.isSuccess,
    this.session,
    this.errorMessage,
  });

  const AuthResult.success(AuthSession session)
      : this._(isSuccess: true, session: session);

  const AuthResult.failure(String message)
      : this._(isSuccess: false, errorMessage: message);

  final bool isSuccess;
  final AuthSession? session;
  final String? errorMessage;
}

/// Offline-first authentication and session management service for Lexivo.
class AuthService extends ChangeNotifier {
  static const _accountsKey = 'lexivo_auth_accounts';
  static const _sessionKey = 'lexivo_auth_session';

  /// Default demo account seeded when no accounts exist yet.
  static const demoEmail = 'learner@lexivo.app';
  static const demoPassword = 'secret123';
  static const demoName = 'Lexivo Learner';

  AuthSession? _currentSession;

  AuthSession? get currentSession => _currentSession;
  bool get isAuthenticated => _currentSession != null;

  /// Simple deterministic hash for local demo credential storage.
  static String _hashPassword(String email, String password) {
    final normalized = '${email.trim().toLowerCase()}::lexivo::$password';
    final bytes = utf8.encode(normalized);
    var hash = 0x811c9dc5;
    for (final b in bytes) {
      hash ^= b;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  Future<Map<String, Map<String, Object?>>> _loadAccounts(
    SharedPreferences prefs,
  ) async {
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) {
      final seeded = <String, Map<String, Object?>>{
        demoEmail: {
          'name': demoName,
          'email': demoEmail,
          'passwordHash': _hashPassword(demoEmail, demoPassword),
        },
      };
      await prefs.setString(_accountsKey, jsonEncode(seeded));
      return seeded;
    }

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(
        key,
        Map<String, Object?>.from(value as Map),
      ),
    );
  }

  Future<void> _saveAccounts(
    SharedPreferences prefs,
    Map<String, Map<String, Object?>> accounts,
  ) async {
    await prefs.setString(_accountsKey, jsonEncode(accounts));
  }

  Future<void> _persistSession(
    SharedPreferences prefs,
    AuthSession session,
  ) async {
    await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
    _currentSession = session;
    notifyListeners();
  }

  /// Restores any previously persisted active session from local storage.
  Future<AuthSession?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    await _loadAccounts(prefs);

    final raw = prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) {
      _currentSession = null;
      return null;
    }

    try {
      final decoded = Map<String, Object?>.from(jsonDecode(raw) as Map);
      _currentSession = AuthSession.fromJson(decoded);
      notifyListeners();
      return _currentSession;
    } catch (_) {
      await prefs.remove(_sessionKey);
      _currentSession = null;
      return null;
    }
  }

  /// Registers a new account and starts an authenticated session.
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    final prefs = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(prefs);

    if (accounts.containsKey(normalizedEmail)) {
      return const AuthResult.failure(
        'An account with this email already exists. Please sign in.',
      );
    }

    accounts[normalizedEmail] = {
      'name': trimmedName,
      'email': normalizedEmail,
      'passwordHash': _hashPassword(normalizedEmail, password),
    };
    await _saveAccounts(prefs, accounts);

    final session = AuthSession(
      name: trimmedName,
      email: normalizedEmail,
      signedInAt: DateTime.now(),
    );
    await _persistSession(prefs, session);
    return AuthResult.success(session);
  }

  /// Authenticates an existing local account and persists the session.
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(prefs);

    final account = accounts[normalizedEmail];
    if (account == null) {
      return const AuthResult.failure(
        'No account found for this email. Please create an account first.',
      );
    }

    final expectedHash = account['passwordHash'] as String?;
    final actualHash = _hashPassword(normalizedEmail, password);
    if (expectedHash != actualHash) {
      return const AuthResult.failure('Incorrect password. Please try again.');
    }

    final session = AuthSession(
      name: (account['name'] as String?) ?? demoName,
      email: normalizedEmail,
      signedInAt: DateTime.now(),
    );
    await _persistSession(prefs, session);
    return AuthResult.success(session);
  }

  /// Ends the active session while keeping registered accounts on the device.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _currentSession = null;
    notifyListeners();
  }
}
