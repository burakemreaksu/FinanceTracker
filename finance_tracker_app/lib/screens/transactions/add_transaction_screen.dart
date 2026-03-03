

import 'package:finance_tracker_app/models/category.dart';
import 'package:finance_tracker_app/providers/auth_provider.dart';
import 'package:finance_tracker_app/repositories/category_repository.dart';
import 'package:finance_tracker_app/repositories/transaction_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final String accountId;

  const AddTransactionScreen({super.key, required this.accountId});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState
    extends ConsumerState<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedType = 'expense';
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  List<Category> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final repo = CategoryRepository(ref.read(dioClientProvider));
    final cats = await repo.getCategories();
    setState(() {
      _categories = cats
          .where((c) => c.type == _selectedType)
          .toList();
    });
  }

  void _onTypeChanged(String type) {
    setState(() {
      _selectedType = type;
      _selectedCategoryId = null;
      _categories = _categories; // trigger rebuild
    });
    _loadCategories();
  }

  Future<void> _submit() async {
    if (_amountController.text.isEmpty || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tutar ve kategori zorunlu.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = TransactionRepository(ref.read(dioClientProvider));
      await repo.createTransaction(
        accountId: widget.accountId,
        categoryId: _selectedCategoryId!,
        amount: double.parse(_amountController.text),
        type: _selectedType,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        transactionDate:
            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories =
        _categories.where((c) => c.type == _selectedType).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('İşlem Ekle')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Tip seçimi
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'income', label: Text('Gelir')),
                ButtonSegment(value: 'expense', label: Text('Gider')),
              ],
              selected: {_selectedType},
              onSelectionChanged: (val) => _onTypeChanged(val.first),
            ),
            const SizedBox(height: 16),
            // Tutar
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Tutar',
                prefixText: '₺',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            // Kategori
            DropdownButtonFormField<String>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: filteredCategories
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCategoryId = v),
            ),
            const SizedBox(height: 16),
            // Not
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Not (opsiyonel)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // Tarih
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
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}