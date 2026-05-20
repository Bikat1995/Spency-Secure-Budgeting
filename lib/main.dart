import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app/routing/app_router.dart';
import 'app/theme/colors.dart';
import 'core/database/database_service.dart';
import 'core/security/secure_storage_service.dart';
import 'core/security/app_lifecycle_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize secure storage and database synchronously before app launch
  final secureStorage = SecureStorageService();
  final dbKey = await secureStorage.getOrCreateDatabaseKey();
  
  final dbExecutor = openConnection(dbKey);
  final database = AppDatabase(dbExecutor);

  final hasCompletedOnboarding = await secureStorage.read(key: 'has_completed_onboarding') == 'true';
  final isLoggedIn = await secureStorage.read(key: 'is_logged_in') == 'true';
  
  String initialLocation = '/';
  if (!hasCompletedOnboarding) {
    initialLocation = '/onboarding';
  } else if (!isLoggedIn) {
    initialLocation = '/welcome';
  }

  final router = createAppRouter(initialLocation);

  runApp(
    ProviderScope(
      overrides: [
        secureStorageServiceProvider.overrideWithValue(secureStorage),
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: SecureBudgetApp(router: router),
    ),
  );
}

class SecureBudgetApp extends ConsumerWidget {
  final GoRouter router;
  const SecureBudgetApp({super.key, required this.router});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch app lifecycle for biometric lock
    final isLocked = ref.watch(appLifecycleObserverProvider);

    return MaterialApp.router(
      title: 'Secure Budgeting',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.backgroundTint,
        primaryColor: AppColors.primaryBlue,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
      ),
      routerConfig: router,
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            if (isLocked)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    color: AppColors.pristineWhite.withOpacity(0.5),
                    child: Center(
                      child: Icon(Icons.lock, size: 64, color: AppColors.primaryBlue),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
