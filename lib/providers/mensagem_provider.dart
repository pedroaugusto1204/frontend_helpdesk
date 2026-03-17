import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mensagem_model.dart';
import '../services/mensagem_service.dart';
import 'auth_provider.dart';

final mensagemServiceProvider = Provider((ref) => MensagemService(ref.watch(apiServiceProvider)));

class MensagensNotifier extends StateNotifier<AsyncValue<List<MensagemModel>>> {
  final MensagemService _service;
  final String chamadoId;

  MensagensNotifier(this._service, this.chamadoId) : super(const AsyncValue.loading()) {
    fetchMensagens();
  }

  Future<void> fetchMensagens() async {
    try {
      final mensagens = await _service.getMensagens(chamadoId);
      state = AsyncValue.data(mensagens);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> enviarMensagem(String mensagem) async {
    try {
      final nova = await _service.enviarMensagem(chamadoId, mensagem);
      final atuais = state.value ?? [];
      state = AsyncValue.data([...atuais, nova]);
    } catch (e) {
      rethrow;
    }
  }
}

final mensagensProvider = StateNotifierProvider.family<MensagensNotifier, AsyncValue<List<MensagemModel>>, String>((ref, id) {
  return MensagensNotifier(ref.watch(mensagemServiceProvider), id);
});
