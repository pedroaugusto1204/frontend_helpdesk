import 'mensagem_model.dart';

enum ChamadoStatus {
  aberto,
  em_andamento,
  aguardando,
  resolvido,
  fechado;

  static ChamadoStatus fromString(String value) {
    final v = value.toLowerCase().replaceAll(' ', '_');
    switch (v) {
      case 'aberto': return ChamadoStatus.aberto;
      case 'em_andamento': return ChamadoStatus.em_andamento;
      case 'em andamento': return ChamadoStatus.em_andamento;
      case 'aguardando': return ChamadoStatus.aguardando;
      case 'resolvido': return ChamadoStatus.resolvido;
      case 'fechado': return ChamadoStatus.fechado;
      default: return ChamadoStatus.aberto;
    }
  }

  String get label {
    switch (this) {
      case ChamadoStatus.aberto: return 'Aberto';
      case ChamadoStatus.em_andamento: return 'Em andamento';
      case ChamadoStatus.aguardando: return 'Aguardando';
      case ChamadoStatus.resolvido: return 'Resolvido';
      case ChamadoStatus.fechado: return 'Fechado';
    }
  }

  String get apiValue {
    switch (this) {
      case ChamadoStatus.aberto: return 'Aberto';
      case ChamadoStatus.em_andamento: return 'Em andamento';
      case ChamadoStatus.aguardando: return 'Aguardando';
      case ChamadoStatus.resolvido: return 'Resolvido';
      case ChamadoStatus.fechado: return 'Fechado';
    }
  }
}

enum ChamadoPrioridade {
  baixa,
  media,
  alta,
  urgente;

  static ChamadoPrioridade fromString(String value) {
    switch (value.toLowerCase()) {
      case 'baixa': return ChamadoPrioridade.baixa;
      case 'media': return ChamadoPrioridade.media;
      case 'média': return ChamadoPrioridade.media;
      case 'alta': return ChamadoPrioridade.alta;
      case 'urgente': return ChamadoPrioridade.urgente;
      default: return ChamadoPrioridade.baixa;
    }
  }

  String get label {
    switch (this) {
      case ChamadoPrioridade.baixa: return 'Baixa';
      case ChamadoPrioridade.media: return 'Média';
      case ChamadoPrioridade.alta: return 'Alta';
      case ChamadoPrioridade.urgente: return 'Urgente';
    }
  }
}

class ChamadoModel {
  final int id;
  final String titulo;
  final String descricao;
  final String categoria;
  final ChamadoPrioridade prioridade;
  final ChamadoStatus status;
  final int usuarioId;
  final int? tecnicoId;
  final DateTime criadoEm;
  final DateTime atualizadoEm;
  final List<MensagemModel>? mensagens;

  ChamadoModel({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.categoria,
    required this.prioridade,
    required this.status,
    required this.usuarioId,
    this.tecnicoId,
    required this.criadoEm,
    required this.atualizadoEm,
    this.mensagens,
  });

  factory ChamadoModel.fromJson(Map<String, dynamic> json) {
    List<MensagemModel>? mensagens;
    if (json['mensagens'] != null) {
      mensagens = (json['mensagens'] as List)
          .map((m) => MensagemModel.fromJson(m))
          .toList();
    }

    return ChamadoModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      titulo: json['titulo'],
      descricao: json['descricao'],
      categoria: json['categoria'],
      prioridade: ChamadoPrioridade.fromString(json['prioridade']),
      status: ChamadoStatus.fromString(json['status']),
      usuarioId: json['usuario_id'] is int ? json['usuario_id'] : int.parse(json['usuario_id'].toString()),
      tecnicoId: json['tecnico_id'] != null
          ? (json['tecnico_id'] is int ? json['tecnico_id'] : int.parse(json['tecnico_id'].toString()))
          : null,
      criadoEm: DateTime.parse(json['criado_em']),
      atualizadoEm: DateTime.parse(json['atualizado_em']),
      mensagens: mensagens,
    );
  }

  /// Count unread messages not sent by the given userId
  int unreadCount(int currentUserId) {
    if (mensagens == null) return 0;
    return mensagens!.where((m) => !m.lida && m.usuarioId != currentUserId).length;
  }
}
