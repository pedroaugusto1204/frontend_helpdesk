import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chamado_model.dart';
import '../services/chamado_service.dart';
import 'auth_provider.dart';

final chamadoServiceProvider = Provider((ref) => ChamadoService(ref.watch(apiServiceProvider)));

class ChamadosState {
  final List<ChamadoModel> chamados;
  final bool isLoading;
  final String? error;

  ChamadosState({this.chamados = const [], this.isLoading = false, this.error});

  ChamadosState copyWith({List<ChamadoModel>? chamados, bool? isLoading, String? error}) {
    return ChamadosState(
      chamados: chamados ?? this.chamados,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChamadosNotifier extends StateNotifier<ChamadosState> {
  final ChamadoService _service;

  ChamadosNotifier(this._service) : super(ChamadosState());

  Future<void> fetchChamados() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final chamados = await _service.getChamados();
      state = state.copyWith(chamados: chamados, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> criarChamado({
    required String titulo,
    required String descricao,
    required String categoria,
    required String prioridade,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _service.criarChamado(
        titulo: titulo,
        descricao: descricao,
        categoria: categoria,
        prioridade: prioridade,
      );
      await fetchChamados();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> alterarStatus(String id, String status) async {
    try {
      await _service.alterarStatus(id, status);
      await fetchChamados();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> marcarComoLido(String id) async {
    try {
      await _service.marcarComoLido(id);
    } catch (_) {
      // silently fail — mark as read is best-effort
    }
  }
}

final chamadosProvider = StateNotifierProvider<ChamadosNotifier, ChamadosState>((ref) {
  return ChamadosNotifier(ref.watch(chamadoServiceProvider));
});

final chamadoDetalheProvider = FutureProvider.family<ChamadoModel, String>((ref, id) async {
  return ref.watch(chamadoServiceProvider).getChamadoById(id);
});
