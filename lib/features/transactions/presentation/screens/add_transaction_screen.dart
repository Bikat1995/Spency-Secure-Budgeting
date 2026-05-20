import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:drift/drift.dart' as drift;
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../data/transaction_dao.dart';
import '../../../../core/database/database_service.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  
  final List<String> _defaultCategories = ['Shopping', 'Fuel', 'Monthly Bills', 'Rent', 'Groceries', 'Custom...'];
  String _selectedCategory = 'Shopping';
  final _customCategoryController = TextEditingController();
  bool _isCustomCategory = false;

  void _saveTransaction() async {
    final amountText = _amountController.text.replaceAll(',', '');
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid amount')));
      return;
    }

    final category = _isCustomCategory ? _customCategoryController.text.trim() : _selectedCategory;
    if (category.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a category')));
      return;
    }

    final auth = ref.read(authProvider);
    final userId = auth.userProfile?['id'] ?? 'unknown';

    await ref.read(transactionDaoProvider).insertTransaction(
      TransactionsCompanion(
        userId: drift.Value(userId),
        amount: drift.Value(amount),
        date: drift.Value(_selectedDate),
        category: drift.Value(category),
        notes: drift.Value(_notesController.text.trim()),
      ),
    );

    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text('Add Transaction', style: AppTypography.textTheme.headlineMedium?.copyWith(color: Colors.white)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Blue Header Area
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Expense', style: AppTypography.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('\$ ', style: AppTypography.textTheme.displayLarge?.copyWith(color: Colors.white, fontSize: 32)),
                    IntrinsicWidth(
                      child: TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: AppTypography.textTheme.displayLarge?.copyWith(color: Colors.white, fontSize: 48),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: '0.00',
                          hintStyle: TextStyle(color: Colors.white38),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // White Form Area
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32.0),
              decoration: const BoxDecoration(
                color: AppColors.pristineWhite,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Date', style: AppTypography.textTheme.bodyMedium?.copyWith(color: AppColors.mutedSlate)),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(DateFormat('MMMM d, yyyy').format(_selectedDate), style: AppTypography.textTheme.bodyLarge),
                            const Icon(Icons.calendar_today_rounded, size: 20, color: AppColors.mutedSlate),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Category', style: AppTypography.textTheme.bodyMedium?.copyWith(color: AppColors.mutedSlate)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCategory,
                          isExpanded: true,
                          icon: const Icon(Icons.arrow_drop_down_rounded, color: AppColors.mutedSlate),
                          items: _defaultCategories.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value, style: AppTypography.textTheme.bodyLarge),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedCategory = val;
                                _isCustomCategory = val == 'Custom...';
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    if (_isCustomCategory) ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: _customCategoryController,
                        decoration: InputDecoration(
                          hintText: 'Enter custom category',
                          filled: true,
                          fillColor: AppColors.backgroundTint,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text('Notes', style: AppTypography.textTheme.bodyMedium?.copyWith(color: AppColors.mutedSlate)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        hintText: 'e.g. Bought a new phone',
                        filled: true,
                        fillColor: AppColors.backgroundTint,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        onPressed: _saveTransaction,
                        child: const Text('Add Transaction', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
