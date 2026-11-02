
class UserModel {
  final int id;
  final String name;
  final String email;
  final int? idPegawai;
  final List<String> roles;
  final String? primaryRole;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.idPegawai,
    required this.roles,
    this.primaryRole,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      idPegawai: json['id_pegawai'] as int?,
      roles: (json['roles'] as List<dynamic>? ?? [])
          .map((role) => role.toString())
          .toList(),
      primaryRole: json['primary_role'] as String?,
    );
  }

  bool get isAdmin => roles.contains('Admin');

  bool get isPegawaiGudang =>
      roles.contains('Pegawai Gudang');
}
