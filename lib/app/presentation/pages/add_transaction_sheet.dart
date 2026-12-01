import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/transaction_entity.dart';
import '../controllers/transaction_controller.dart';

class AddTransactionSheet extends StatefulWidget {
  final TransactionEntity? existingTransaction;

  const AddTransactionSheet({super.key, this.existingTransaction});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;

  late TransactionType _type;
  late String _selectedCategory;
  late String _selectedAccount;
  late DateTime _selectedDate;
  late bool _isRecurring;
  late RecurrenceFrequency _frequency;

  static const _expenseCategories = [
    'food',
    'travel',
    'shopping',
    'bills',
    'rent',
    'entertainment',
    'health',
    'education',
    'subscription',
    'other',
  ];

  static const _incomeCategories = [
    'salary',
    'freelance',
    'business',
    'investment',
    'gift',
    'other',
  ];

  static const _accounts = [
    'cash',
    'bank_account',
    'credit_card',
    'wallet',
    'savings_account',
  ];

  @override
  void initState() {
    super.initState();
    final tx = widget.existingTransaction;
    _amountCtrl = TextEditingController(
      text: tx != null ? tx.amount.toString() : '',
    );
    _noteCtrl = TextEditingController(text: tx?.note ?? '');
    _type = tx?.type ?? TransactionType.expense;
    _selectedCategory =
        tx?.categoryId ??
        (_type == TransactionType.expense ? 'food' : 'salary');
    _selectedAccount = tx?.accountId ?? 'cash';
    _selectedDate = tx?.date ?? DateTime.now();
    _isRecurring = tx?.isRecurring ?? false;
    _frequency = tx?.recurrenceFrequency ?? RecurrenceFrequency.none;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final txController = Get.find<TransactionController>();
    final amount = double.parse(_amountCtrl.text.trim());

    if (widget.existingTransaction == null) {
      await txController.createTransaction(
        amount: amount,
        type: _type,
        categoryId: _selectedCategory,
        accountId: _selectedAccount,
        note: _noteCtrl.text.trim(),
        date: _selectedDate,
        isRecurring: _isRecurring,
        recurrenceFrequency: _isRecurring
            ? _frequency
            : RecurrenceFrequency.none,
      );
    } else {
      final updated = widget.existingTransaction!.copyWith(
        amount: amount,
        type: _type,
        categoryId: _selectedCategory,
        accountId: _selectedAccount,
        note: _noteCtrl.text.trim(),
        date: _selectedDate,
        isRecurring: _isRecurring,
        recurrenceFrequency: _isRecurring
            ? _frequency
            : RecurrenceFrequency.none,
      );
      await txController.editTransaction(updated);
    }

    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _type == TransactionType.expense
        ? _expenseCategories
        : _incomeCategories;
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = categories.first;
    }

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existingTransaction == null
                    ? 'Add Transaction'
                    : 'Edit Transaction',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // Income / Expense Segmented Toggle
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Expense'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Income'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (set) => setState(() => _type = set.first),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = double.tryParse(v ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid positive amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem<String>(
                              value: c,
                              child: Text(
                                c.capitalizeFirst!,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCategory = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedAccount,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Account',
                        border: OutlineInputBorder(),
                      ),
                      items: _accounts
                          .map(
                            (a) => DropdownMenuItem<String>(
                              value: a,
                              child: Text(
                                a.replaceAll('_', ' ').capitalizeFirst!,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedAccount = val);
                        }
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Note (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  'Date: ${DateFormat.yMMMd().format(_selectedDate)}',
                ),
                trailing: TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                  child: const Text('Change'),
                ),
              ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recurring Transaction'),
                value: _isRecurring,
                onChanged: (val) {
                  setState(() {
                    _isRecurring = val;
                    if (val && _frequency == RecurrenceFrequency.none) {
                      _frequency = RecurrenceFrequency.monthly;
                    }
                  });
                },
              ),

              if (_isRecurring)
                DropdownButtonFormField<RecurrenceFrequency>(
                  value: _frequency,
                  decoration: const InputDecoration(
                    labelText: 'Frequency',
                    border: OutlineInputBorder(),
                  ),
                  items: RecurrenceFrequency.values
                      .where((f) => f != RecurrenceFrequency.none)
                      .map(
                        (f) => DropdownMenuItem(
                          value: f,
                          child: Text(f.name.capitalizeFirst!),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _frequency = val!),
                ),

              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submit,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Save Transaction'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
