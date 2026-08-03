import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/api_client.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Authentication state.
// The JWT lives in FlutterSecureStorage (Android Keystore-backed). A plain
// `ValueNotifier` mirrors it in memory so the Dio interceptor and the router
// guard can react synchronously to login/logout/expiry.
// ─────────────────────────────────────────────────────────────────────────────

/// In-memory token mirror. Non-null when a session exists.
final authToken = ValueNotifier<String?>(null);

sealed class AuthState {
  const AuthState();
}

class AuthInitializing extends AuthState {
  const AuthInitializing();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthAuthenticated extends AuthState {
  final String token;
  const AuthAuthenticated(this.token);
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref) : super(const AuthInitializing()) {
    _restore();
  }

  static const _tokenKey = 'forge_auth_token';
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  final Ref _ref;

  Future<void> _restore() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      if (token != null && token.isNotEmpty) {
        authToken.value = token;
        state = AuthAuthenticated(token);
        return;
      }
    } catch (_) {
      // Storage read failure — treat as logged out.
    }
    state = const AuthUnauthenticated();
  }

  Future<void> login(String email, String password) async {
    final dio = _ref.read(dioProvider);
    final res = await dio.post<Map<String, dynamic>>(
      '/api/auth/login',
      data: {'email': email, 'password': password},
    );
    await _establishSession(res.data!['token'] as String);
  }

  Future<void> register({
    required String email,
    required String password,
    String? name,
  }) async {
    final dio = _ref.read(dioProvider);
    final res = await dio.post<Map<String, dynamic>>(
      '/api/auth/register',
      data: {'email': email, 'password': password, if (name != null) 'name': name},
    );
    await _establishSession(res.data!['token'] as String);
  }

  Future<void> _establishSession(String token) async {
    await _storage.write(key: _tokenKey, value: token);
    authToken.value = token;
    state = AuthAuthenticated(token);
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    authToken.value = null;
    state = const AuthUnauthenticated();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) => AuthController(ref));
