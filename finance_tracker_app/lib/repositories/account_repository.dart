
import 'package:finance_tracker_app/core/dio_client.dart';
import 'package:finance_tracker_app/models/account.dart';
import '../models/category.dart';

class AccountRepository {
  final DioClient _dioClient;

  AccountRepository(this._dioClient);


  Future<List<Account>> getAccounts() async {
    final response = await _dioClient.dio.get('/accounts');
    return (response.data as List).map((json) => Account.fromJson(json)).toList();
  }

  Future<Account> createAccount(String name, String type, double initialBalance) async {
    final response = await _dioClient.dio.post('/accounts', data: {
      'name': name,
      'type': type,
      'initialBalance': initialBalance,
    });

    return Account.fromJson(response.data);
  }

  Future<void> deleteAccount(String id) async {
    await _dioClient.dio.delete('/accounts/$id');
  }
  
}