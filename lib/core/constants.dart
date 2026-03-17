class AppConstants {
  static const String baseUrl = 'http://10.0.2.2:8080';
  
  // Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String chamadosEndpoint = '/chamados';
  static const String mensagensEndpoint = '/mensagens';
  
  // Storage Keys
  static const String tokenKey = 'jwt_token';
  static const String userKey = 'user_data';

  // Strings
  static const String appName = 'Help Desk TI';
}
