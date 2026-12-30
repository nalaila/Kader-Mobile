class UserModel {
  final String id;
  final String nik;
  final String nama;
  final String role; // e.g., 'kader'

  UserModel({
    required this.id,
    required this.nik,
    required this.nama,
    this.role = 'kader',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      nik: json['nik'],
      nama: json['nama'],
      role: json['role'] ?? 'kader',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nik': nik,
      'nama': nama,
      'role': role,
    };
  }
}
