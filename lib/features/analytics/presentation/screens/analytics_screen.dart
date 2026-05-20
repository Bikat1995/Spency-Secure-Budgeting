import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../../../transactions/data/transaction_dao.dart';
import '../../../../core/database/database_service.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTransactions = ref.watch(transactionsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Text('Spending Breakdown', style: AppTypography.textTheme.headlineMedium?.copyWith(color: Colors.white, fontSize: 28)),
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
                  child: asyncTransactions.when(
                    data: (transactions) {
                      if (transactions.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Analytics', style: AppTypography.textTheme.displayLarge),
                              const Spacer(),
                              Center(child: Text('No data yet. Log some expenses!', style: AppTypography.textTheme.bodyLarge)),
                              const Spacer(),
                            ],
                          ),
                        );
                      }

                      final Map<String, double> categoryTotals = {};
                      for (var t in transactions) {
                        categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + t.amount;
                      }

                      final sortedCategories = categoryTotals.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));

                      final totalSpent = transactions.fold<double>(0, (s, t) => s + t.amount);
                      final formatter = NumberFormat.currency(symbol: '\$');

                      final colors = [
                        AppColors.primaryBlue,
                        AppColors.accentBlue,
                        const Color(0xFF5D8AA8),
                        const Color(0xFF89CFF0),
                        const Color(0xFFB0DFE5),
                        AppColors.deepSlateGray,
                      ];

                      return CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 250,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.pristineWhite,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(color: AppColors.deepSlateGray.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                                      ],
                                    ),
                                    child: PieChart(
                                      PieChartData(
                                        sectionsSpace: 2,
                                        centerSpaceRadius: 60,
                                        sections: List.generate(sortedCategories.length, (i) {
                                          final color = colors[i % colors.length];
                                          final entry = sortedCategories[i];
                                          final percentage = (entry.value / totalSpent) * 100;
                                          
                                          return PieChartSectionData(
                                            color: color,
                                            value: entry.value,
                                            title: percentage >= 5 ? '${percentage.toStringAsFixed(0)}%' : '',
                                            radius: 50.0,
                                            titleStyle: const TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: Colors.white),
                                          );
                                        }),
                                      ),
                                    ),
                                  ).animate().fadeIn(delay: 200.ms).scale(),
                                  const SizedBox(height: 32),
                                  Text('Category Breakdown', style: AppTypography.textTheme.headlineMedium)
                                      .animate().fadeIn(delay: 300.ms),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0).copyWith(bottom: 120),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final entry = sortedCategories[index];
                                  final color = colors[index % colors.length];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.pristineWhite,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 16,
                                          height: 16,
                                          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Text(entry.key, style: AppTypography.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                                        ),
                                        Text(formatter.format(entry.value), style: AppTypography.textTheme.bodyLarge),
                                      ],
                                    ),
                                  ).animate().fadeIn(delay: Duration(milliseconds: 400 + (index * 50))).slideX(begin: 0.1);
                                },
                                childCount: sortedCategories.length,
                              ),
                            ),
                          ),
                        ],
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
