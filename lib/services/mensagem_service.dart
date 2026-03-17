import 'package:dio/dio.dart';
import '../models/mensagem_model.dart';
import 'api_service.dart';
import '../core/constants.dart';

class MensagemService {
  final ApiService _api;

  MensagemService(this._api);

  Future<List<MensagemModel>> getMensagens(String chamadoId) async {
    try {
      final response = await _api.dio.get('${AppConstants.chamadosEndpoint}/$chamadoId/mensagens');
      final data = response.data;
      final List list = data['data'] ?? data;
      return list.map((e) => MensagemModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao carregar mensagens';
    }
  }

  Future<MensagemModel> enviarMensagem(String chamadoId, String mensagem) async {
    try {
      final response = await _api.dio.post(
        '${AppConstants.chamadosEndpoint}/$chamadoId/mensagens',
        data: {'mensagem': mensagem},
      );
      final data = response.data;
      final msgData = data['data'] ?? data;
      return MensagemModel.fromJson(msgData);
    } on DioException catch (e) {
      throw e.message ?? 'Erro ao enviar mensagem';
    }
  }
}
