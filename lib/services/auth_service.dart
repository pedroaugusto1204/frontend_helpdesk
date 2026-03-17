import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import '../core/constants.dart';

class AuthService {
  final ApiService _api;

  AuthService(this._api);

  /// Login returns the full API response map {success, data: {token, usuario}}
  Future<Map<String, dynamic>> login(String email, String senha) async {
    try {
      final response = await _api.dio.post(
        AppConstants.loginEndpoint,
        data: {'email': email, 'senha': senha},
      );
      return response.data;
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao fazer login';
    }
  }

  Future<Map<String, dynamic>> register({
    required String nome,
    required String email,
    required String senha,
    required String tipo,
  }) async {
    try {
      final response = await _api.dio.post(
        AppConstants.registerEndpoint,
        data: {
          'nome': nome,
          'email': email,
          'senha': senha,
          'tipo': tipo,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao criar conta';
    }
  }
}
