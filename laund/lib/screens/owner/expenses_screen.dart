import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

const _expenseCategories = [
  'Utilities',
  'Supplies',
  'Equipment',
  'Staff',
  'Rent',
  'Marketing',
  'Maintenance',
  'Other',
];

const _paymentMethods = ['Cash', 'Mobile Money', 'Bank Transfer', 'Card'];

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final expenses = store.currentProvider!.expenses.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final total = expenses.fold(0.0, (s, e) => s + e.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showForm(context, store),
          ),
        ],
      ),
      body: expenses.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              message: 'No expenses recorded.',
              actionLabel: 'Add Expense',
              onAction: () => _showForm(context, store),
            )
          : Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      const Text('Total Expenses',
                          style: TextStyle(color: AppTheme.textSecondary)),
                      const Spacer(),
                      Text(formatAmount(total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: AppTheme.danger)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: expenses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final e = expenses[i];
                      return Card(
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppTheme.danger.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.receipt_outlined,
                                color: AppTheme.danger, size: 18),
                          ),
                          title: Text(e.description,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w500, fontSize: 14)),
                          subtitle: Text(
                              '${e.category} • ${DateFormat('d MMM yyyy').format(e.date)}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(formatAmount(e.amount),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.danger)),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    size: 18),
                                onPressed: () =>
                                    _showForm(context, store, expense: e),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: AppTheme.danger),
                                onPressed: () =>
                                    _delete(context, store, e),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  void _showForm(BuildContext context, AppStore store, {Expense? expense}) {
    final descCtrl =
        TextEditingController(text: expense?.description ?? '');
    final amountCtrl = TextEditingController(
        text: expense != null
            ? expense.amount.toStringAsFixed(2)
            : '');
    String selectedCategory =
        expense?.category ?? _expenseCategories.first;
    String selectedPayment =
        expense?.paymentMethod ?? _paymentMethods.first;
    DateTime selectedDate = expense?.date ?? DateTime.now();
    final notesCtrl =
        TextEditingController(text: expense?.notes ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(expense == null ? 'Add Expense' : 'Edit Expense',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: descCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Description'),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: amountCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Amount', prefixText: '₵ '),
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      final n = double.tryParse(v);
                      if (n == null || n <= 0) return 'Must be > 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration:
                        const InputDecoration(labelText: 'Category'),
                    items: _expenseCategories
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setModal(() => selectedCategory = v!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedPayment,
                    decoration:
                        const InputDecoration(labelText: 'Payment Method'),
                    items: _paymentMethods
                        .map((m) =>
                            DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) =>
                        setModal(() => selectedPayment = v!),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setModal(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration:
                          const InputDecoration(labelText: 'Date'),
                      child: Text(
                          DateFormat('d MMM yyyy').format(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Notes (optional)'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      if (expense == null) {
                        store.addExpense(
                          description: descCtrl.text.trim(),
                          amount: double.parse(amountCtrl.text),
                          category: selectedCategory,
                          date: selectedDate,
                          paymentMethod: selectedPayment,
                          notes: notesCtrl.text.trim().isEmpty
                              ? null
                              : notesCtrl.text.trim(),
                        );
                      } else {
                        store.updateExpense(
                          expense.id,
                          description: descCtrl.text.trim(),
                          amount: double.parse(amountCtrl.text),
                          category: selectedCategory,
                          date: selectedDate,
                          paymentMethod: selectedPayment,
                          notes: notesCtrl.text.trim().isEmpty
                              ? null
                              : notesCtrl.text.trim(),
                        );
                      }
                      Navigator.pop(ctx);
                    },
                    child: Text(expense == null ? 'Add' : 'Save'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _delete(
      BuildContext context, AppStore store, Expense e) async {
    final ok = await confirmDialog(context,
        title: 'Delete Expense',
        message: 'Delete "${e.description}"?');
    if (!ok) return;
    store.deleteExpense(e.id);
  }
}
