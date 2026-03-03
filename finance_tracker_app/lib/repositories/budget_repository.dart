

import 'package:finance_tracker_app/core/dio_client.dart';
import 'package:finance_tracker_app/models/budget.dart';
import 'package:finance_tracker_app/models/budget_status.dart';

class BudgetRepository {
  final DioClient _dioClient;

  BudgetRepository(this._dioClient);

  Future<List<Budget>> getBudgets() async {
    final response = await _dioClient.dio.get('/budgets');
    return (response.data as List)
        .map((e) => Budget.fromJson(e))
        .toList();
  }

  Future<BudgetStatus> getBudgetStatus(String budgetId) async {
    final response = await _dioClient.dio.get('/budgets/$budgetId/status');
    return BudgetStatus.fromJson(response.data);
  }

  Future<Budget> createBudget({
    required String categoryId,
    required String period,
    required double limitAmount,
    required String startDate,
    required String endDate,
  }) async {
    final response = await _dioClient.dio.post('/budgets', data: {
      'categoryId': categoryId,
      'period': period,
      'limitAmount': limitAmount,
      'startDate': startDate,
      'endDate': endDate,
    });
    return Budget.fromJson(response.data);
  }

  Future<void> deleteBudget(String id) async {
    await _dioClient.dio.delete('/budgets/$id');
  }
}