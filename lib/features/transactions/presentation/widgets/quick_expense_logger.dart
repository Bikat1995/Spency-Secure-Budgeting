import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as drift;
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../../data/transaction_dao.dart';
import '../../data/tables.dart';
import '../../../../core/database/database_service.dart';

class QuickExpenseLogger extends ConsumerStatefulWidget {
  const QuickExpenseLogger({super.key});

  @override
  ConsumerState<QuickExpenseLogger> createState() => _QuickExpenseLoggerState();
}

class _QuickExpenseLoggerState extends ConsumerState<QuickExpenseLogger> {
  final TextEditingController _amountController = TextEditingController();
  String _selectedCategory = 'Food';

  final List<String> _categories = ['Food', 'Transport', 'Utilities', 'Entertainment', 'Other'];

  void _submit() async {
    final amountText = _amountController.text;
    if (amountText.isEmpty) return;
    
    final amount = double.tryParse(amountText);
    if (amount == null) return;

    HapticFeedback.lightImpact();

    final dao = ref.read(transactionDaoProvider);
    await dao.insertTransaction(
      TransactionsCompanion(
        amount: drift.Value(amount),
        date: drift.Value(DateTime.now()),
        category: drift.Value(_selectedCategory),
      ),
    );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.pristineWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Quick Log',
            style: AppTypography.textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTypography.textTheme.displayLarge,
            decoration: InputDecoration(
              prefixText: '\$ ',
              prefixStyle: AppTypography.textTheme.displayLarge?.copyWith(color: AppColors.mutedSlate),
              border: InputBorder.none,
              hintText: '0.00',
              hintStyle: AppTypography.textTheme.displayLarge?.copyWith(color: AppColors.borderSoft),
            ),
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCategory = category);
                        HapticFeedback.selectionClick();
                      }
                    },
                    selectedColor: AppColors.primaryBlue,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.pristineWhite : AppColors.deepSlateGray,
                    ),
                    backgroundColor: AppColors.softPearlGray,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            onPressed: _submit,
            child: Text('Add Expense', style: AppTypography.textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}
