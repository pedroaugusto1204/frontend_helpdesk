import 'package:dio/dio.dart';
import '../models/chamado_model.dart';
import 'api_service.dart';
import '../core/constants.dart';

class ChamadoService {
  final ApiService _api;

  ChamadoService(this._api);

  Future<List<ChamadoModel>> getChamados() async {
    try {
      final response = await _api.dio.get(AppConstants.chamadosEndpoint);
      final data = response.data;
      // API returns {success: true, data: [...]}
      final List list = data['data'] ?? data;
      return list.map((e) => ChamadoModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao carregar chamados';
    }
  }

  Future<ChamadoModel> getChamadoById(String id) async {
    try {
      final response = await _api.dio.get('${AppConstants.chamadosEndpoint}/$id');
      final data = response.data;
      // API returns {success: true, data: {...}}
      final chamadoData = data['data'] ?? data;
      return ChamadoModel.fromJson(chamadoData);
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao carregar detalhe do chamado';
    }
  }

  Future<ChamadoModel> criarChamado({
    required String titulo,
    required String descricao,
    required String categoria,
    required String prioridade,
  }) async {
    try {
      final response = await _api.dio.post(
        AppConstants.chamadosEndpoint,
        data: {
          'titulo': titulo,
          'descricao': descricao,
          'categoria': categoria,
          'prioridade': prioridade,
        },
      );
      final data = response.data;
      final chamadoData = data['data'] ?? data;
      return ChamadoModel.fromJson(chamadoData);
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao abrir chamado';
    }
  }

  Future<void> alterarStatus(String id, String status) async {
    try {
      await _api.dio.put(
        '${AppConstants.chamadosEndpoint}/$id/status',
        data: {'status': status},
      );
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao alterar status';
    }
  }

  Future<void> marcarComoLido(String id) async {
    try {
      await _api.dio.put('${AppConstants.chamadosEndpoint}/$id/ler', data: {});
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao marcar como lido';
    }
  }
}
