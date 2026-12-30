class PemeriksaanModel {
  final String id;
  final String idPasien;
  final double beratBadan; // kg
  final double tinggiBadan; // cm
  final double lingkarKepala; // cm
  final DateTime tanggalPeriksa;
  final String idKader;
  bool isSynced; // Flag untuk Offline-First

  PemeriksaanModel({
    required this.id,
    required this.idPasien,
    required this.beratBadan,
    required this.tinggiBadan,
    required this.lingkarKepala,
    required this.tanggalPeriksa,
    required this.idKader,
    this.isSynced = false,
  });

  factory PemeriksaanModel.fromJson(Map<String, dynamic> json) {
    return PemeriksaanModel(
      id: json['id'],
      idPasien: json['id_pasien'],
      beratBadan: json['berat_badan'].toDouble(),
      tinggiBadan: json['tinggi_badan'].toDouble(),
      lingkarKepala: json['lingkar_kepala'].toDouble(),
      tanggalPeriksa: DateTime.parse(json['tanggal_periksa']),
      idKader: json['id_kader'],
      isSynced: json['is_synced'] == 1 || json['is_synced'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_pasien': idPasien,
      'berat_badan': beratBadan,
      'tinggi_badan': tinggiBadan,
      'lingkar_kepala': lingkarKepala,
      'tanggal_periksa': tanggalPeriksa.toIso8601String(),
      'id_kader': idKader,
      'is_synced': isSynced ? 1 : 0, // 1 for true, 0 for false in SQLite
    };
  }
}
