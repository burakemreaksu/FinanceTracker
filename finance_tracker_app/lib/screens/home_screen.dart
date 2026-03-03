import 'package:finance_tracker_app/screens/transactions/transfer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/account_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(accountProvider.notifier).loadAccounts());
  }

  @override
  Widget build(BuildContext context) {
    final accountState = ref.watch(accountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.pie_chart),
            onPressed: () => Navigator.pushNamed(context, '/reports'),
          ),
          IconButton(
            icon: const Icon(Icons.savings),
            onPressed: () => Navigator.pushNamed(context, '/budgets'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: () => Navigator.pushNamed(context, '/categories'),
          ),
        ],
      ),
      body: accountState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : accountState.error != null
          ? Center(child: Text(accountState.error!))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: accountState.accounts.length,
              itemBuilder: (context, index) {
                final account = accountState.accounts[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.account_balance_wallet),
                    title: Text(account.name),
                    subtitle: Text(_accountTypeLabel(account.type)),
                    trailing: Text(
                      '₺${account.balance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        '/transactions',
                        arguments: account.id,
                      );
                      ref.read(accountProvider.notifier).loadAccounts();
                    },
                    onLongPress: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Hesabı Sil'),
                        content: Text('${account.name} silinsin mi?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('İptal'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: () {
                              ref
                                  .read(accountProvider.notifier)
                                  .deleteAccount(account.id);
                              Navigator.pop(context);
                            },
                            child: const Text('Sil'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'transfer',
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TransferScreen()),
              );
              if (result == true) {
                ref.read(accountProvider.notifier).loadAccounts();
              }
            },
            child: const Icon(Icons.swap_horiz),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'add_account',
            onPressed: () => _showCreateAccountDialog(context),
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  String _accountTypeLabel(String type) {
    switch (type) {
      case 'checking':
        return 'Vadesiz Hesap';
      case 'savings':
        return 'Tasarruf Hesabı';
      case 'cash':
        return 'Nakit';
      default:
        return type;
    }
  }

  void _showCreateAccountDialog(BuildContext context) {
    final nameController = TextEditingController();
    String selectedType = 'checking';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Yeni Hesap'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Hesap Adı'),
              ),
              const SizedBox(height: 16),
              DropdownButton<String>(
                value: selectedType,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'checking', child: Text('Vadesiz Hesap')),
                  DropdownMenuItem(value: 'savings', child: Text('Tasarruf Hesabı')),
                  DropdownMenuItem(value: 'cash', child: Text('Nakit')),
                ],
                onChanged: (v) => setDialogState(() => selectedType = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(accountProvider.notifier)
                    .createAccount(nameController.text, selectedType, 0);
                Navigator.pop(context);
              },
              child: const Text('Oluştur'),
            ),
          ],
        ),
      ),
    );
  }
}
