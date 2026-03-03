import 'package:finance_tracker_app/models/budget.dart';
import 'package:finance_tracker_app/providers/auth_provider.dart';
import 'package:finance_tracker_app/providers/budget_provider.dart';
import 'package:finance_tracker_app/repositories/budget_repository.dart';
import 'package:finance_tracker_app/repositories/category_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BudgetListScreen extends ConsumerStatefulWidget {
  const BudgetListScreen({super.key});

  @override
  ConsumerState<BudgetListScreen> createState() => _BudgetListScreenState();
}

void _showCreateBudgetDialog(BuildContext context, WidgetRef ref) {
  final limitController = TextEditingController();
  String selectedPeriod = 'monthly';
  String? selectedCategoryId;
  List<dynamic> categories = [];
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime(DateTime.now().year, DateTime.now().month + 1, 0);

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) {
        // Kategorileri yükle
        if (categories.isEmpty) {
          CategoryRepository(ref.read(dioClientProvider))
              .getCategories()
              .then((cats) => setDialogState(() {
                    categories =
                        cats.where((c) => c.type == 'expense').toList();
                  }));
        }

        return AlertDialog(
          title: const Text('Yeni Bütçe'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedCategoryId,
                  decoration:
                      const InputDecoration(labelText: 'Kategori'),
                  items: categories
                      .map((c) => DropdownMenuItem(
                            value: c.id as String,
                            child: Text(c.name as String),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setDialogState(() => selectedCategoryId = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: limitController,
                  decoration:
                      const InputDecoration(labelText: 'Limit (₺)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: selectedPeriod,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                        value: 'monthly', child: Text('Aylık')),
                    DropdownMenuItem(
                        value: 'weekly', child: Text('Haftalık')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedPeriod = v!),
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
              onPressed: () async {
                if (selectedCategoryId == null ||
                    limitController.text.isEmpty) return;

                try {
                  await BudgetRepository(ref.read(dioClientProvider))
                      .createBudget(
                    categoryId: selectedCategoryId!,
                    period: selectedPeriod,
                    limitAmount: double.parse(limitController.text),
                    startDate:
                        '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-01',
                    endDate:
                        '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day}',
                  );

                  if (context.mounted) {
                    Navigator.pop(context);
                    ref.read(budgetProvider.notifier).loadBudgets();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Bütçe oluşturulamadı: $e')),
                    );
                  }
                }
              },
              child: const Text('Oluştur'),
            ),
          ],
        );
      },
    ),
  );
}

class _BudgetListScreenState extends ConsumerState<BudgetListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(budgetProvider.notifier).loadBudgets());
  }

  @override
  Widget build(BuildContext context) {
    final budgetState = ref.watch(budgetProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bütçeler')),
      body: budgetState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : budgetState.budgets.isEmpty
          ? const Center(child: Text('Henüz bütçe tanımlanmamış.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: budgetState.budgets.length,
              itemBuilder: (context, index) {
                final budget = budgetState.budgets[index];
                return _BudgetCard(budget: budget);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateBudgetDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _BudgetCard extends ConsumerWidget {
  final Budget budget;

  const _BudgetCard({required this.budget});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(budgetStatusProvider(budget.id));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  budget.categoryName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '₺${budget.limitAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            statusAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => const Text('Yüklenemedi'),
              data: (status) {
                // Renk: yeşil < %80, sarı %80-100, kırmızı > %100
                final color = status.warningLevel == 'exceeded'
                    ? Colors.red
                    : status.warningLevel == 'warning'
                    ? Colors.orange
                    : Colors.green;

                final progress = (status.spentPercentage / 100).clamp(0.0, 1.0);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Harcanan: ₺${status.spentAmount.toStringAsFixed(2)}',
                          style: TextStyle(color: color, fontSize: 13),
                        ),
                        Text(
                          '%${status.spentPercentage.toStringAsFixed(1)}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (status.warningLevel == 'warning')
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          '⚠️ Bütçenin %80\'ini aştınız!',
                          style: TextStyle(color: Colors.orange, fontSize: 12),
                        ),
                      ),
                    if (status.warningLevel == 'exceeded')
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          '🚨 Bütçe limitini aştınız!',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
