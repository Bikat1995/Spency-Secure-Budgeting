import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:drift/drift.dart' as drift;
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../../../transactions/data/transaction_dao.dart';
import '../../../transactions/data/tables.dart';
import '../../../../core/database/database_service.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:local_auth/local_auth.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../../core/security/secure_storage_service.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final username = authState.userProfile?['username'] ?? 'User';
    final email = authState.userProfile?['email'] ?? 'Secure Offline Profile';

    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Colors.white24,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(username.isNotEmpty ? username[0].toUpperCase() : 'U', 
                        style: AppTypography.textTheme.headlineMedium?.copyWith(color: Colors.white, fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(username, style: AppTypography.textTheme.headlineMedium?.copyWith(color: Colors.white, fontSize: 24)),
                      Text(email, style: AppTypography.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                    ],
                  ),
                ],
              ).animate().fadeIn().slideX(),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.backgroundTint,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 32, left: 24, right: 24, bottom: 120),
                  child: Column(
                    children: [
                      _buildSettingTile(
                        context, 
                        icon: Icons.track_changes_rounded, 
                        title: 'Set Monthly Budget', 
                        onTap: () => _showBudgetDialog(context, ref),
                      ),
                      _buildSettingTile(
                        context, 
                        icon: Icons.fingerprint_rounded, 
                        title: 'Toggle Biometric Security', 
                        onTap: () => _toggleBiometrics(context, ref),
                      ),
                      _buildSettingTile(
                        context, 
                        icon: Icons.download_rounded, 
                        title: 'Export Data (CSV)', 
                        onTap: () => _exportData(context, ref),
                      ),
                      const SizedBox(height: 16),
                      _buildSettingTile(
                        context, 
                        icon: Icons.logout_rounded, 
                        title: 'Log Out', 
                        onTap: () async {
                          await ref.read(authProvider.notifier).signOut();
                          if (context.mounted) {
                            context.go('/welcome');
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.pristineWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: AppColors.deepSlateGray.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryBlue),
            const SizedBox(width: 16),
            Text(title, style: AppTypography.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded, color: AppColors.mutedSlate),
          ],
        ),
      ).animate().fadeIn().slideX(begin: 0.05),
    );
  }

  void _showBudgetDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.pristineWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Monthly Budget', style: AppTypography.textTheme.headlineMedium),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              prefixText: '\$ ',
              hintText: 'e.g. 1500',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
              onPressed: () {
                final val = double.tryParse(controller.text);
                if (val != null) {
                  final auth = ref.read(authProvider);
                  final userId = auth.userProfile?['id'] ?? 'unknown';
                  final now = DateTime.now();
                  final monthIdentifier = '${now.year}-${now.month.toString().padLeft(2, '0')}';
                  ref.read(transactionDaoProvider).insertOrUpdateBudget(
                    BudgetsCompanion(
                      monthIdentifier: drift.Value(monthIdentifier),
                      userId: drift.Value(userId),
                      totalTarget: drift.Value(val),
                    ),
                  );
                }
                Navigator.pop(context);
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggleBiometrics(BuildContext context, WidgetRef ref) async {
    final storage = ref.read(secureStorageServiceProvider);
    final isEnabled = await storage.read(key: 'biometrics_enabled') == 'true';

    final localAuth = LocalAuthentication();
    final canCheck = await localAuth.canCheckBiometrics || await localAuth.isDeviceSupported();
    if (!canCheck) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Biometrics not supported on this device.')));
      }
      return;
    }

    final authenticated = await localAuth.authenticate(
      localizedReason: isEnabled ? 'Authenticate to disable biometrics' : 'Authenticate to enable biometrics',
      options: const AuthenticationOptions(stickyAuth: true),
    );
    
    if (authenticated) {
      await storage.write(key: 'biometrics_enabled', value: isEnabled ? 'false' : 'true');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEnabled ? 'Biometrics disabled.' : 'Biometrics enabled! App locks in background.')));
      }
    }
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    try {
      final auth = ref.read(authProvider);
      final userId = auth.userProfile?['id'] ?? 'unknown';

      final dao = ref.read(transactionDaoProvider);
      final stream = dao.watchAllTransactions(userId);
      final transactions = await stream.first;

      List<List<dynamic>> rows = [];
      rows.add(["ID", "Amount", "Date", "Category", "Notes"]);
      for (var t in transactions) {
        rows.add([t.id, t.amount, t.date.toIso8601String(), t.category, t.notes ?? ""]);
      }

      String csvData = const ListToCsvConverter().convert(rows);
      final directory = await getTemporaryDirectory();
      final path = "${directory.path}/budget_export.csv";
      final file = File(path);
      await file.writeAsString(csvData);

      if (context.mounted) {
        final box = context.findRenderObject() as RenderBox?;
        await Share.shareXFiles(
          [XFile(path)], 
          text: 'My Budget Export',
          sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }
}
