

import 'package:finance_tracker_app/models/category.dart';
import 'package:finance_tracker_app/providers/auth_provider.dart';
import 'package:finance_tracker_app/repositories/category_repository.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoryListProvider = FutureProvider<List<Category>>((ref) async {
  final repo = CategoryRepository(ref.read(dioClientProvider));
  return repo.getCategories();
});

const Map<String, IconData> _iconMap = {
  'restaurant': Icons.restaurant,
  'fastfood': Icons.fastfood,
  'local_cafe': Icons.local_cafe,
  'shopping_cart': Icons.shopping_cart,
  'store': Icons.store,
  'directions_car': Icons.directions_car,
  'flight': Icons.flight,
  'local_hospital': Icons.local_hospital,
  'fitness_center': Icons.fitness_center,
  'school': Icons.school,
  'home': Icons.home,
  'work': Icons.work,
  'movie': Icons.movie,
  'music_note': Icons.music_note,
  'sports_esports': Icons.sports_esports,
  'pets': Icons.pets,
  'savings': Icons.savings,
  'credit_card': Icons.credit_card,
  'local_gas_station': Icons.local_gas_station,
  'subscriptions': Icons.subscriptions,
};

IconData _getIconData(String? name) => _iconMap[name] ?? Icons.category;

class CategoryListScreen extends ConsumerWidget {
  const CategoryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoryListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kategoriler')),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (categories) => ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: _parseCategoryColor(cat.color),
                child: Icon(_getIconData(cat.icon), color: Colors.white),
              ),
              title: Text(cat.name),
              subtitle: Text(cat.type == 'income' ? 'Gelir' : 'Gider'),
              trailing: cat.isSystem
                  ? const Chip(label: Text('Sistem'))
                  : null,
              onLongPress: cat.isSystem
                  ? null
                  : () => _showActions(context, ref, cat),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateCategoryDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Color _parseCategoryColor(String? color) {
    if (color == null) return Colors.grey;
    final hex = color.replaceAll('#', '').trim();
    if (hex.isEmpty) return Colors.grey;
    try {
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }

  void _showActions(BuildContext context, WidgetRef ref, Category cat) {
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
                _showEditDialog(context, ref, cat);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Sil', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(sheetContext);
                _confirmDelete(context, ref, cat);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Category cat) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kategoriyi Sil'),
        content: Text('"${cat.name}" kategorisini silmek istediğinize emin misiniz?'),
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
                final repo = CategoryRepository(ref.read(dioClientProvider));
                await repo.deleteCategory(cat.id);
                ref.invalidate(categoryListProvider);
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

  void _showEditDialog(BuildContext context, WidgetRef ref, Category cat) {
    final nameController = TextEditingController(text: cat.name);
    String selectedColor = cat.color ?? 'FF5722';
    String? selectedIcon = cat.icon;

    const colors = [
      'FF5722', 'E91E63', '9C27B0', '3F51B5',
      '2196F3', '009688', '4CAF50', 'FFC107',
      'FF9800', '795548',
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Kategoriyi Düzenle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Kategori Adı'),
                ),
                const SizedBox(height: 12),
                const Text('Renk', style: TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: colors.map((hex) {
                    final color = Color(int.parse('FF$hex', radix: 16));
                    final isSelected = selectedColor == hex;
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedColor = hex),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.black, width: 2)
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const Text('İkon', style: TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _iconMap.entries.map((entry) {
                    final isSelected = selectedIcon == entry.key;
                    final bgColor = Color(int.parse('FF$selectedColor', radix: 16));
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedIcon = entry.key),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected ? bgColor : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          entry.value,
                          color: isSelected ? Colors.white : Colors.grey,
                          size: 22,
                        ),
                      ),
                    );
                  }).toList(),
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
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kategori adı boş olamaz.')),
                  );
                  return;
                }
                final repo = CategoryRepository(ref.read(dioClientProvider));
                try {
                  await repo.updateCategory(
                    cat.id,
                    name: name,
                    color: selectedColor,
                    icon: selectedIcon,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ref.invalidate(categoryListProvider);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Güncellenemedi: $e')),
                    );
                  }
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateCategoryDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    String selectedType = 'expense';
    String selectedColor = 'FF5722';
    String? selectedIcon;

    const colors = [
      'FF5722', 'E91E63', '9C27B0', '3F51B5',
      '2196F3', '009688', '4CAF50', 'FFC107',
      'FF9800', '795548',
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Yeni Kategori'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Kategori Adı'),
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: selectedType,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'expense', child: Text('Gider')),
                  DropdownMenuItem(value: 'income', child: Text('Gelir')),
                ],
                onChanged: (v) => setDialogState(() => selectedType = v!),
              ),
              const SizedBox(height: 12),
              const Text('Renk', style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: colors.map((hex) {
                  final color = Color(int.parse('FF$hex', radix: 16));
                  final isSelected = selectedColor == hex;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColor = hex),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: Colors.black, width: 2)
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              const Text('İkon', style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _iconMap.entries.map((entry) {
                  final isSelected = selectedIcon == entry.key;
                  final bgColor = Color(int.parse('FF$selectedColor', radix: 16));
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedIcon = entry.key),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected ? bgColor : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        entry.value,
                        color: isSelected ? Colors.white : Colors.grey,
                        size: 22,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kategori adı boş olamaz.')),
                  );
                  return;
                }
                final repo = CategoryRepository(ref.read(dioClientProvider));
                try {
                  await repo.createCategory(
                    name: name,
                    type: selectedType,
                    color: selectedColor,
                    icon: selectedIcon,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ref.invalidate(categoryListProvider);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Oluşturma hatası: $e')),
                    );
                  }
                }
              },
              child: const Text('Oluştur'),
            ),
          ],
        ),
      ),
    );
  }
}
