import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../security/secure_storage_service.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(secureStorageServiceProvider));
});

class AuthState {
  final bool isAuthenticated;
  final Map<String, dynamic>? userProfile;
  final bool isLoading;
  final String? error;

  AuthState({this.isAuthenticated = false, this.userProfile, this.isLoading = false, this.error});

  AuthState copyWith({bool? isAuthenticated, Map<String, dynamic>? userProfile, bool? isLoading, String? error}) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userProfile: userProfile ?? this.userProfile,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SecureStorageService _storage;

  AuthNotifier(this._storage) : super(AuthState(isLoading: true)) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final isLoggedIn = await _storage.read(key: 'is_logged_in') == 'true';
    if (isLoggedIn) {
      final profileStr = await _storage.read(key: 'user_profile');
      if (profileStr != null) {
        state = state.copyWith(isAuthenticated: true, userProfile: jsonDecode(profileStr), isLoading: false);
        return;
      }
    }
    state = state.copyWith(isAuthenticated: false, isLoading: false);
  }

  Future<bool> signUp(String username, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userId = const Uuid().v4();
      final profile = {'id': userId, 'username': username, 'email': email, 'password': password};
      await _storage.write(key: 'user_profile', value: jsonEncode(profile));
      await _storage.write(key: 'is_logged_in', value: 'true');
      
      // Fire EmailJS API call
      _sendWelcomeEmail(username, email);

      state = state.copyWith(isAuthenticated: true, userProfile: profile, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> _sendWelcomeEmail(String username, String email) async {
    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
    try {
      await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': 'service_cn6x1xa',
          'template_id': 'template_9sg3mxi',
          'user_id': 'UCMBkkWS1bxKc5ujR',
          'template_params': {
            'username': username,
            'reply_to': email,
          }
        }),
      );
    } catch (e) {
      // Ignore email errors to not block sign up
      debugPrint('EmailJS Error: $e');
    }
  }

  Future<bool> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final profileStr = await _storage.read(key: 'user_profile');
      if (profileStr != null) {
        final profile = jsonDecode(profileStr);
        if (profile['email'] == email && profile['password'] == password) {
          await _storage.write(key: 'is_logged_in', value: 'true');
          state = state.copyWith(isAuthenticated: true, userProfile: profile, isLoading: false);
          return true;
        } else {
          state = state.copyWith(isLoading: false, error: 'Invalid email or password');
          return false;
        }
      }
      state = state.copyWith(isLoading: false, error: 'User not found');
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    await _storage.write(key: 'is_logged_in', value: 'false');
    state = state.copyWith(isAuthenticated: false, userProfile: null);
  }
}
