class PasienModel {
  final String id;
  final String nik; // Untuk QR Code
  final String nama;
  final String jenisKelamin; // 'L' atau 'P'
  final int usiaBulan;
  final String namaIbu;
  final DateTime tanggalLahir;

  PasienModel({
    required this.id,
    required this.nik,
    required this.nama,
    required this.jenisKelamin,
    required this.usiaBulan,
    required this.namaIbu,
    required this.tanggalLahir,
  });

  factory PasienModel.fromJson(Map<String, dynamic> json) {
    return PasienModel(
      id: json['id'],
      nik: json['nik'],
      nama: json['nama'],
      jenisKelamin: json['jenis_kelamin'],
      usiaBulan: json['usia_bulan'],
      namaIbu: json['nama_ibu'],
      tanggalLahir: DateTime.parse(json['tanggal_lahir']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nik': nik,
      'nama': nama,
      'jenis_kelamin': jenisKelamin,
      'usia_bulan': usiaBulan,
      'nama_ibu': namaIbu,
      'tanggal_lahir': tanggalLahir.toIso8601String(),
    };
  }
}
