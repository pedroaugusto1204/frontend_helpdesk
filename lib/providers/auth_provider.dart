import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../core/constants.dart';

final apiServiceProvider = Provider((ref) => ApiService());
final authServiceProvider = Provider((ref) => AuthService(ref.watch(apiServiceProvider)));

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({UserModel? user, bool? isLoading, String? error, bool clearUser = false}) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _service;
  final ApiService _api;

  AuthNotifier(this._service, this._api) : super(AuthState()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);
    final token = await _api.storage.read(key: AppConstants.tokenKey);
    final userData = await _api.storage.read(key: AppConstants.userKey);

    if (token != null && userData != null) {
      state = state.copyWith(
        user: UserModel.fromJson(jsonDecode(userData)),
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> login(String email, String senha) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final responseData = await _service.login(email, senha);
      // API returns {success: true, data: {token: "...", usuario: {...}}}
      final data = responseData['data'];
      final user = UserModel.fromJson(data['usuario']);
      final token = data['token'] as String;

      await _api.storage.write(key: AppConstants.tokenKey, value: token);
      await _api.storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));

      state = state.copyWith(user: user, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> register({
    required String nome,
    required String email,
    required String senha,
    required String tipo,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.register(
        nome: nome,
        email: email,
        senha: senha,
        tipo: tipo,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    await _api.storage.delete(key: AppConstants.tokenKey);
    await _api.storage.delete(key: AppConstants.userKey);
    state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider), ref.watch(apiServiceProvider));
});
