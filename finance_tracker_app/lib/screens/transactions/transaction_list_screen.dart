import 'package:finance_tracker_app/models/category.dart';
import 'package:finance_tracker_app/providers/auth_provider.dart';
import 'package:finance_tracker_app/repositories/category_repository.dart';
import 'package:finance_tracker_app/repositories/transaction_repository.dart';
import 'package:finance_tracker_app/screens/transactions/add_transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/transaction.dart';

final transactionListProvider =
    FutureProvider.autoDispose.family<List<Transaction>, String>(
        (ref, accountId) async {
  final repo = TransactionRepository(ref.read(dioClientProvider));
  return repo.getTransactions(accountId: accountId);
});

class TransactionListScreen extends ConsumerWidget {
  final String accountId;

  const TransactionListScreen({super.key, required this.accountId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionListProvider(accountId));

    return Scaffold(
      appBar: AppBar(title: const Text('İşlemler')),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (transactions) => transactions.isEmpty
            ? const Center(child: Text('Henüz işlem yok.'))
            : ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final t = transactions[index];
                  final isTransfer = t.type == 'transfer';
                  final isIncome = t.type == 'income';

                  final icon = isTransfer
                      ? Icons.swap_horiz
                      : isIncome
                          ? Icons.arrow_downward
                          : Icons.arrow_upward;
                  final color = isTransfer
                      ? Colors.blue
                      : isIncome
                          ? Colors.green
                          : Colors.red;
                  final amountPrefix =
                      isTransfer ? '' : isIncome ? '+' : '-';

                  return ListTile(
                    leading: Icon(icon, color: color),
                    title: Text(t.categoryName),
                    subtitle: Text(
                      t.note != null && t.note!.isNotEmpty
                          ? '${t.transactionDate} • ${t.note}'
                          : t.transactionDate,
                    ),
                    trailing: Text(
                      '$amountPrefix₺${t.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onLongPress: () => _showActions(context, ref, t),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTransactionScreen(accountId: accountId),
            ),
          );
          if (result == true) ref.invalidate(transactionListProvider(accountId));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showActions(BuildContext context, WidgetRef ref, Transaction t) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Düzenle'),
              onTap: () {
                Navigator.pop(sheetContext);
                _showEditDialog(context, ref, t);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Sil', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(sheetContext);
                _confirmDelete(context, ref, t);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Transaction t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('İşlemi Sil'),
        content: const Text('Bu işlemi silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              try {
                final repo =
                    TransactionRepository(ref.read(dioClientProvider));
                await repo.deleteTransaction(t.id);
                ref.invalidate(transactionListProvider(accountId));
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Silinemedi: $e')),
                  );
                }
              }
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, Transaction t) {
    showDialog(
      context: context,
      builder: (_) => _EditTransactionDialog(
        transaction: t,
        onSaved: () => ref.invalidate(transactionListProvider(accountId)),
      ),
    );
  }
}

class _EditTransactionDialog extends ConsumerStatefulWidget {
  final Transaction transaction;
  final VoidCallback onSaved;

  const _EditTransactionDialog({
    required this.transaction,
    required this.onSaved,
  });

  @override
  ConsumerState<_EditTransactionDialog> createState() =>
      _EditTransactionDialogState();
}

class _EditTransactionDialogState
    extends ConsumerState<_EditTransactionDialog> {
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  late DateTime _selectedDate;
  String? _selectedCategoryId;
  List<Category> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _amountController =
        TextEditingController(text: t.amount.toStringAsFixed(2));
    _noteController = TextEditingController(text: t.note ?? '');
    _selectedDate = DateTime.parse(t.transactionDate);
    _selectedCategoryId = t.categoryId;
    if (t.type != 'transfer') _loadCategories();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final repo = CategoryRepository(ref.read(dioClientProvider));
    final cats = await repo.getCategories();
    if (mounted) {
      setState(() {
        _categories =
            cats.where((c) => c.type == widget.transaction.type).toList();
      });
    }
  }

  Future<void> _submit() async {
    if (_amountController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final repo = TransactionRepository(ref.read(dioClientProvider));
      final dateStr =
          '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
      await repo.updateTransaction(
        widget.transaction.id,
        amount: widget.transaction.type != 'transfer'
            ? double.parse(_amountController.text)
            : null,
        categoryId: widget.transaction.type != 'transfer'
            ? _selectedCategoryId
            : null,
        note: _noteController.text,
        transactionDate: dateStr,
      );
      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Güncellenemedi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTransfer = widget.transaction.type == 'transfer';

    return AlertDialog(
      title: const Text('İşlemi Düzenle'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _amountController,
              enabled: !isTransfer,
              decoration: const InputDecoration(
                labelText: 'Tutar',
                prefixText: '₺',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            if (!isTransfer && _categories.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedCategoryId),
                initialValue: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategoryId = v),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Not (opsiyonel)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Colors.grey),
              ),
              leading: const Icon(Icons.calendar_today),
              title: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Kaydet'),
        ),
      ],
    );
  }
}
