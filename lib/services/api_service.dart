import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants.dart';

class ApiService {
  final Dio dio;
  final FlutterSecureStorage storage;

  ApiService()
      : dio = Dio(BaseOptions(
          baseUrl: AppConstants.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        )),
        storage = const FlutterSecureStorage() {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Não adiciona token em rotas de auth
          if (!options.path.contains('/auth/')) {
            final token = await storage.read(key: AppConstants.tokenKey);
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            // Token expirado ou inválido
            await storage.delete(key: AppConstants.tokenKey);
            // Aqui poderíamos disparar um evento para o provider de auth
          }
          
          // Tradução de mensagens de erro
          String message = 'Ocorreu um erro inesperado';
          if (e.type == DioExceptionType.connectionTimeout) {
            message = 'Tempo de conexão esgotado';
          } else if (e.type == DioExceptionType.receiveTimeout) {
            message = 'Servidor demorou a responder';
          } else if (e.response != null) {
            message = e.response?.data['message'] ?? 'Erro no servidor: ${e.response?.statusCode}';
          } else if (e.type == DioExceptionType.connectionError) {
            message = 'Sem conexão com o servidor. Verifique se a API está rodando.';
          }

          return handler.next(e.copyWith(message: message));
        },
      ),
    );
  }
}
