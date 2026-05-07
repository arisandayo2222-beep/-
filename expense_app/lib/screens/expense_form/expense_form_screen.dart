import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/datetime_extensions.dart';
import '../../data/models/expense.dart';
import '../../data/models/category.dart';
import '../../providers/database_provider.dart';
import '../../providers/category_providers.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/confirm_dialog.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  final String? expenseId;

  const ExpenseFormScreen({super.key, this.expenseId});

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  Expense? _editingExpense;

  bool get isEditing => widget.expenseId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExpense());
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadExpense() async {
    final expense =
        await ref.read(expenseRepositoryProvider).getById(widget.expenseId!);
    if (expense != null && mounted) {
      setState(() {
        _editingExpense = expense;
        _amountController.text = expense.amount.toStringAsFixed(0);
        _noteController.text = expense.note ?? '';
        _selectedCategoryId = expense.categoryId;
        _selectedDate = expense.date;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('カテゴリを選択してください')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(expenseRepositoryProvider);
      final amount = double.parse(_amountController.text.replaceAll(',', ''));
      final note = _noteController.text.trim();

      if (isEditing && _editingExpense != null) {
        final updated = _editingExpense!.copyWith(
          amount: amount,
          categoryId: _selectedCategoryId!,
          date: _selectedDate,
          note: note.isEmpty ? null : note,
          updatedAt: DateTime.now(),
        );
        await repo.save(updated);
      } else {
        final expense = repo.create(
          amount: amount,
          categoryId: _selectedCategoryId!,
          date: _selectedDate,
          note: note.isEmpty ? null : note,
        );
        await repo.save(expense);
      }

      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: '支出を削除',
      content: 'この支出を削除しますか？',
    );
    if (ok && mounted) {
      await ref.read(expenseRepositoryProvider).delete(widget.expenseId!);
      if (mounted) context.pop();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '支出を編集' : '支出を追加'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
              color: Theme.of(context).colorScheme.error,
            ),
        ],
      ),
      body: categoriesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => Center(child: Text('エラー: $e')),
        data: (categories) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _AmountField(controller: _amountController),
              const SizedBox(height: 16),
              _DateField(date: _selectedDate, onTap: _pickDate),
              const SizedBox(height: 16),
              _CategoryPicker(
                categories: categories,
                selectedId: _selectedCategoryId,
                onSelected: (id) => setState(() => _selectedCategoryId = id),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'メモ（任意）',
                  prefixIcon: Icon(Icons.note_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isEditing ? '更新する' : '追加する'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  final TextEditingController controller;

  const _AmountField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: false),
      decoration: const InputDecoration(
        labelText: '金額',
        prefixText: '¥ ',
        prefixIcon: Icon(Icons.currency_yen),
      ),
      style: Theme.of(context)
          .textTheme
          .headlineSmall
          ?.copyWith(fontWeight: FontWeight.bold),
      validator: (v) {
        if (v == null || v.isEmpty) return '金額を入力してください';
        final n = double.tryParse(v.replaceAll(',', ''));
        if (n == null || n <= 0) return '有効な金額を入力してください';
        return null;
      },
    );
  }
}

class _DateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DateField({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: '日付',
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Text(date.toDateLabel()),
      ),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  final List<Category> categories;
  final String? selectedId;
  final void Function(String) onSelected;

  const _CategoryPicker({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text('カテゴリ',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  )),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((cat) {
            final isSelected = selectedId == cat.id;
            final color = Color(cat.colorValue);
            return GestureDetector(
              onTap: () => onSelected(cat.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? color : color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: isSelected
                      ? null
                      : Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      IconData(cat.iconCodePoint, fontFamily: 'MaterialIcons'),
                      size: 16,
                      color: isSelected ? Colors.white : color,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      cat.name,
                      style: TextStyle(
                        color: isSelected ? Colors.white : color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
