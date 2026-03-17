import 'user_model.dart';

class MensagemModel {
  final int id;
  final int chamadoId;
  final int usuarioId;
  final String mensagem;
  final bool lida;
  final DateTime criadoEm;
  final UserModel? usuario;

  MensagemModel({
    required this.id,
    required this.chamadoId,
    required this.usuarioId,
    required this.mensagem,
    required this.lida,
    required this.criadoEm,
    this.usuario,
  });

  factory MensagemModel.fromJson(Map<String, dynamic> json) {
    return MensagemModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      chamadoId: json['chamado_id'] is int ? json['chamado_id'] : int.parse(json['chamado_id'].toString()),
      usuarioId: json['usuario_id'] is int ? json['usuario_id'] : int.parse(json['usuario_id'].toString()),
      mensagem: json['mensagem'],
      lida: json['lida'] ?? false,
      criadoEm: DateTime.parse(json['criado_em']),
      usuario: json['usuario'] != null ? UserModel.fromJson(json['usuario']) : null,
    );
  }
}
