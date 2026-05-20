import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../../data/transaction_dao.dart';

class TransactionHistoryScreen extends ConsumerWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Text('Expenses', style: AppTypography.textTheme.headlineMedium?.copyWith(color: Colors.white, fontSize: 28)),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.backgroundTint,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  child: transactionsAsync.when(
                    data: (transactions) {
                      if (transactions.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.receipt_long_rounded, size: 64, color: AppColors.mutedSlate.withOpacity(0.5)),
                              const SizedBox(height: 16),
                              Text('No transactions yet.', style: AppTypography.textTheme.bodyLarge),
                            ],
                          ).animate().fadeIn(),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.only(top: 32, left: 24, right: 24, bottom: 120),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final t = transactions[index];
                          final formatter = NumberFormat.currency(symbol: '\$');
                          final dateStr = DateFormat('MMM d, yyyy').format(t.date);
                          
                          final categoryName = t.category.toLowerCase();
                          IconData iconData = Icons.category_rounded;
                          Color iconColor = AppColors.accentBlue;
                          
                          if (categoryName.contains('shopping')) {
                            iconData = Icons.shopping_bag_rounded;
                            iconColor = AppColors.dangerRed;
                          } else if (categoryName.contains('fuel') || categoryName.contains('gas')) {
                            iconData = Icons.local_gas_station_rounded;
                            iconColor = AppColors.successGreen;
                          } else if (categoryName.contains('bill')) {
                            iconData = Icons.receipt_rounded;
                            iconColor = AppColors.vibrantOrange;
                          } else if (categoryName.contains('rent')) {
                            iconData = Icons.home_rounded;
                            iconColor = AppColors.deepPurple;
                          } else if (categoryName.contains('grocer')) {
                            iconData = Icons.shopping_cart_rounded;
                            iconColor = AppColors.warningAmber;
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Dismissible(
                              key: ValueKey(t.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerRed,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(Icons.delete_rounded, color: AppColors.pristineWhite),
                              ),
                              onDismissed: (_) {
                                ref.read(transactionDaoProvider).deleteTransaction(t);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.pristineWhite,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.deepSlateGray.withOpacity(0.03),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    )
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: iconColor.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Icon(iconData, color: iconColor, size: 24),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(t.category, style: AppTypography.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                                          const SizedBox(height: 4),
                                          Text(t.notes?.isNotEmpty == true ? t.notes! : dateStr, 
                                            style: AppTypography.textTheme.bodyMedium?.copyWith(fontSize: 12, color: AppColors.mutedSlate),
                                            maxLines: 1, overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                    Text('-${formatter.format(t.amount)}', 
                                      style: AppTypography.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.dangerRed)),
                                  ],
                                ),
                              ),
                            ).animate()
                             .fadeIn(delay: (50 * index).ms, duration: 400.ms)
                             .slideX(begin: 0.1),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, st) => Center(child: Text('Error: $e')),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
