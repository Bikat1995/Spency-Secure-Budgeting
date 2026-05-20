import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/security/secure_storage_service.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.pristineWhite.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shield_rounded, size: 80, color: AppColors.pristineWhite),
              ).animate().scale(delay: 200.ms, duration: 600.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 48),
              Text(
                'Absolute Privacy.\nUltimate Control.',
                style: AppTypography.textTheme.displayLarge?.copyWith(color: AppColors.pristineWhite, fontSize: 36),
              ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
              const SizedBox(height: 16),
              Text(
                'Your financial data is encrypted and stored locally on this device. We never see it, and it never leaves your phone.',
                style: AppTypography.textTheme.bodyLarge?.copyWith(color: AppColors.pristineWhite.withOpacity(0.8), height: 1.5),
              ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.2),
              const Spacer(flex: 2),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.pristineWhite,
                    foregroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    await ref.read(secureStorageServiceProvider).write(key: 'has_completed_onboarding', value: 'true');
                    if (context.mounted) {
                      context.go('/');
                    }
                  },
                  child: const Text('Get Started', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ).animate().fadeIn(delay: 1400.ms).slideY(begin: 0.2),
            ],
          ),
        ),
      ),
    );
  }
}
