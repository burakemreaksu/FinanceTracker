

import 'package:finance_tracker_app/models/budget.dart';
import 'package:finance_tracker_app/models/budget_status.dart';
import 'package:finance_tracker_app/providers/auth_provider.dart';
import 'package:finance_tracker_app/repositories/budget_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final budgetRepositoryProvider = Provider((ref) =>
    BudgetRepository(ref.read(dioClientProvider)));

class BudgetState {
  final bool isLoading;
  final List<Budget> budgets;
  final String? error;

  BudgetState({
    this.isLoading = false,
    this.budgets = const [],
    this.error,
  });

  BudgetState copyWith({
    bool? isLoading,
    List<Budget>? budgets,
    String? error,
  }) =>
      BudgetState(
        isLoading: isLoading ?? this.isLoading,
        budgets: budgets ?? this.budgets,
        error: error,
      );
}

class BudgetNotifier extends StateNotifier<BudgetState> {
  final BudgetRepository _repository;

  BudgetNotifier(this._repository) : super(BudgetState());

  Future<void> loadBudgets() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final budgets = await _repository.getBudgets();
      state = state.copyWith(isLoading: false, budgets: budgets);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Bütçeler yüklenemedi.');
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _repository.deleteBudget(id);
      await loadBudgets();
    } catch (e) {
      state = state.copyWith(error: 'Bütçe silinemedi.');
    }
  }
}

final budgetProvider =
    StateNotifierProvider<BudgetNotifier, BudgetState>((ref) =>
        BudgetNotifier(ref.read(budgetRepositoryProvider)));

// Bütçe status için ayrı provider
final budgetStatusProvider =
    FutureProvider.autoDispose.family<BudgetStatus, String>((ref, budgetId) async {
  final repo = ref.read(budgetRepositoryProvider);
  return repo.getBudgetStatus(budgetId);
});