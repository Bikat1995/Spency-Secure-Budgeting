import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'secure_storage_service.dart';

part 'app_lifecycle_observer.g.dart';

@Riverpod(keepAlive: true)
class AppLifecycleObserver extends _$AppLifecycleObserver with WidgetsBindingObserver {
  DateTime? _pausedTime;
  final _localAuth = LocalAuthentication();
  
  @override
  bool build() {
    WidgetsBinding.instance.addObserver(this);
    return false; // represents whether the app is currently locked
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused) {
      _pausedTime = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedTime != null) {
        final diff = DateTime.now().difference(_pausedTime!);
        if (diff.inSeconds > 60) {
          _checkLock();
        }
      }
      _pausedTime = null;
    }
  }

  Future<void> _checkLock() async {
    final storage = ref.read(secureStorageServiceProvider);
    final isEnabled = await storage.read(key: 'biometrics_enabled') == 'true';
    if (isEnabled) {
      state = true;
      _authenticate();
    }
  }

  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      authenticated = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access your secure budget',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (e) {
      // Handle error
    }
    if (authenticated) {
      state = false; // Unlock
    }
  }
}
