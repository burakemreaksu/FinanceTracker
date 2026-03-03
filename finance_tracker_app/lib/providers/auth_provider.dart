import 'package:finance_tracker_app/core/dio_client.dart';
import 'package:finance_tracker_app/core/secure_storage_service.dart';
import 'package:finance_tracker_app/models/auth_response.dart';
import 'package:finance_tracker_app/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final dioClientProvider = Provider((ref) => DioClient());
final storageServiceProvider = Provider((ref) => SecureStorageService());
final authRepositoryProvider = Provider((ref) => AuthRepository(ref.read(dioClientProvider), ref.read(storageServiceProvider)));


class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? error;
  final AuthResponse? user;

  AuthState({this.isLoading = false, this.isAuthenticated = false, this.error, this.user});


  AuthState copyWith({bool? isLoading, bool? isAuthenticated, String? error, AuthResponse? user}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      error: error,
      user: user ?? this.user,
    );
  }}

  class AuthNotifier extends StateNotifier<AuthState> {
    final AuthRepository _repository;
    final SecureStorageService _storage;

    AuthNotifier(this._repository, this._storage) : super(AuthState()) {
      _checkAuth();
    }

    Future<void> _checkAuth() async {
      final isloggedIn = await _repository.isLoggedIn();
      state = state.copyWith(isAuthenticated: isloggedIn);
    }

    Future<void> login(String email, String password) async {
      state = state.copyWith(isLoading: true, error: null);
      try {
        final authResponse = await _repository.login(email, password);
        await _storage.saveTokens(accessToken: authResponse.accessToken, refreshToken: authResponse.refreshToken);
        state = state.copyWith(isLoading: false,isAuthenticated: true, user: authResponse);
      } catch (e) {
        state = state.copyWith(isLoading: false, error: 'Email veya şifre hatalı');
      }
    }

    Future<void> register(String fullName, String email, String password) async {
      state = state.copyWith(isLoading: true, error: null);
      try {
        final authResponse = await _repository.register(fullName, email, password);
        await _storage.saveTokens(accessToken: authResponse.accessToken, refreshToken: authResponse.refreshToken);
        state = state.copyWith(isLoading: false,isAuthenticated: true, user: authResponse);
      } catch (e) {
        state = state.copyWith(isLoading: false, error: 'Kayıt başarısız');
      }
    }

    Future<void> logout() async {
      await _repository.logout();
      state = AuthState();
    }


    

    
  }
  final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
    return AuthNotifier(ref.read(authRepositoryProvider), ref.read(storageServiceProvider));
  });
