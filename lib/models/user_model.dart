enum UserType {
  usuario,
  tecnico;

  String toJson() => name;
  static UserType fromJson(String json) => UserType.values.byName(json);

  String get label => this == UserType.usuario ? 'Usuário' : 'Técnico de TI';
}

class UserModel {
  final int id;
  final String nome;
  final String email;
  final UserType tipo;

  UserModel({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nome: json['nome'],
      email: json['email'],
      tipo: UserType.fromJson(json['tipo']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'tipo': tipo.toJson(),
    };
  }
}
