import 'package:finance_tracker_app/core/dio_client.dart';
import 'package:finance_tracker_app/models/transaction.dart';

class TransactionRepository {
  final DioClient _dioClient;

  TransactionRepository(this._dioClient);

  Future<void> transfer({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String? note,
    required String transactionDate,
  }) async {
    await _dioClient.dio.post(
      '/transactions/transfer',
      data: {
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'amount': amount,
        if (note != null) 'note': note,
        'transactionDate': transactionDate,
      },
    );
  }

  Future<void> createTransaction({
    required String accountId,
    required String categoryId,
    required double amount,
    required String type,
    String? note,
    required String transactionDate,
  }) async {
    await _dioClient.dio.post(
      '/transactions',
      data: {
        'accountId': accountId,
        'categoryId': categoryId,
        'amount': amount,
        'type': type,
        if (note != null) 'note': note,
        'transactionDate': transactionDate,
      },
    );
  }

  Future<List<Transaction>> getTransactions({
    String? accountId,
    String? type,
    String? cursor,
    int limit = 20,
  }) async {
    final response = await _dioClient.dio.get(
      '/transactions',
      queryParameters: {
        if (accountId != null) 'accountId': accountId,
        if (type != null) 'type': type,
        if (cursor != null) 'cursor': cursor,
        'limit': limit,
      },
    );

    return (response.data['data'] as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  Future<void> deleteTransaction(String id) async {
    await _dioClient.dio.delete('/transactions/$id');
  }

  Future<void> updateTransaction(
    String id, {
    String? categoryId,
    double? amount,
    required String note,
    required String transactionDate,
  }) async {
    await _dioClient.dio.patch(
      '/transactions/$id',
      data: {
        'amount': ?amount,
        'categoryId': ?categoryId,
        'note': note.isEmpty ? null : note,
        'transactionDate': transactionDate,
      },
    );
  }
}
