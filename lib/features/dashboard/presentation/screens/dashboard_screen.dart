import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../widgets/budget_progress_bar.dart';
import '../../../transactions/data/transaction_dao.dart';
import '../../../transactions/data/tables.dart';
import '../../../../core/database/database_service.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final budgetAsync = ref.watch(currentBudgetStreamProvider);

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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome Back', style: AppTypography.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                      Text('Your Dashboard', style: AppTypography.textTheme.headlineMedium?.copyWith(color: Colors.white)),
                    ],
                  ),
                  const CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                ],
              ),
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
                      final totalSpent = transactions.fold<double>(0, (sum, t) => sum + t.amount);
                      final budget = budgetAsync.value?.totalTarget ?? 0.0;
                      final available = budget > 0 ? (budget - totalSpent) : totalSpent;
                      
                      final formatter = NumberFormat.currency(symbol: '\$');

                      return CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(budget > 0 ? 'Available Balance' : 'Total Spent', style: AppTypography.textTheme.bodyMedium)
                                      .animate().fadeIn().slideY(begin: 0.2),
                                  const SizedBox(height: 8),
                                  Text(formatter.format(budget > 0 ? available : totalSpent), style: AppTypography.textTheme.displayLarge)
                                      .animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
                                  const SizedBox(height: 32),
                                  _buildBudgetCard(totalSpent, budget).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.95, 0.95)),
                                  const SizedBox(height: 32),
                                  Text('Weekly Spending', style: AppTypography.textTheme.headlineMedium)
                                      .animate().fadeIn(delay: 300.ms),
                                  const SizedBox(height: 16),
                                  _buildChart(transactions).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                                  const SizedBox(height: 120),
                                ],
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

  Widget _buildBudgetCard(double spent, double budget) {
    final formatter = NumberFormat.currency(symbol: '\$');
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primaryBlue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Monthly Budget', style: AppTypography.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${formatter.format(spent)} / ${budget > 0 ? formatter.format(budget) : 'Set Budget in Settings'}',
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: budget > 0 ? 16 : 12, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          BudgetProgressBar(spentAmount: spent, totalBudget: budget),
        ],
      ),
    );
  }

  Widget _buildChart(List<TransactionModel> transactions) {
    if (transactions.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(color: AppColors.pristineWhite, borderRadius: BorderRadius.circular(16)),
        child: Center(child: Text('Log expenses to see trends', style: AppTypography.textTheme.bodyMedium)),
      );
    }

    final now = DateTime.now();
    final List<double> dailyTotals = List.filled(7, 0.0);
    double maxY = 0;

    for (var t in transactions) {
      final diff = now.difference(t.date).inDays;
      if (diff >= 0 && diff < 7) {
        final index = 6 - diff;
        dailyTotals[index] += t.amount;
        if (dailyTotals[index] > maxY) maxY = dailyTotals[index];
      }
    }

    if (maxY == 0) maxY = 100;
    else maxY = maxY * 1.2; 

    final spots = List.generate(7, (i) => FlSpot(i.toDouble(), dailyTotals[i]));

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pristineWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.deepSlateGray.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          minY: 0,
          maxY: maxY,
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final date = now.subtract(Duration(days: 6 - value.toInt()));
                  final titles = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(titles[date.weekday - 1], style: AppTypography.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.35,
              color: AppColors.accentBlue,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [AppColors.accentBlue.withOpacity(0.2), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
