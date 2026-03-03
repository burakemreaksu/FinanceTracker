import 'package:finance_tracker_app/models/account.dart';
import 'package:finance_tracker_app/repositories/account_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_tracker_app/providers/auth_provider.dart';

final accountRepositoryProvider = Provider((ref) => AccountRepository(ref.read(dioClientProvider)));

class AccountState {
  final bool isLoading;
  final List<Account> accounts;
  final String? error;

  AccountState({this.isLoading = false, this.accounts = const [], this.error});

  AccountState copyWith({
    bool? isLoading,
    List<Account>? accounts,
    String? error,
  }) {
    return AccountState(
      isLoading: isLoading ?? this.isLoading,
      accounts: accounts ?? this.accounts,
      error: error,
    );
  }
}

class AccountNotifier extends StateNotifier<AccountState> {
  final AccountRepository _repository;

  AccountNotifier(this._repository) : super(AccountState());

  Future<void> loadAccounts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final accounts = await _repository.getAccounts();
      state = state.copyWith(isLoading: false, accounts: accounts);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Hesaplar yüklenirken hata oluştu',
      );
    }
  }

  Future<void> createAccount(String name, String type, double balance) async {
    try {
      await _repository.createAccount(name, type, balance);
      await loadAccounts();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Hesap oluşturulurken hata oluştu',
      );
    }
  }

  Future<void> deleteAccount(String id) async {
    try {
      await _repository.deleteAccount(id);
      await loadAccounts();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Hesap silinirken hata oluştu',
      );
    }
  }
}

final accountProvider = StateNotifierProvider<AccountNotifier, AccountState>((ref) {
  return AccountNotifier(ref.read(accountRepositoryProvider));
});
