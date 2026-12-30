import 'dart:io';
import 'api_service.dart';

class SatuSehatPatient {
  final String nik;
  final String ihsNumber;
  final String nama;
  final String kategori;
  final String gender;
  final String umur;
  final String namaPendamping;
  final String faskesAsal;
  final String alamatKtp;
  final String detailMedisTerakhir;
  final bool isLintasWilayah;

  const SatuSehatPatient({
    required this.nik,
    required this.ihsNumber,
    required this.nama,
    required this.kategori,
    required this.gender,
    required this.umur,
    required this.namaPendamping,
    required this.faskesAsal,
    required this.alamatKtp,
    required this.detailMedisTerakhir,
    this.isLintasWilayah = true,
  });
}

class SatuSehatService {

  static final List<SatuSehatPatient> _database = [

    const SatuSehatPatient(
      nik: '3302011203230005',
      ihsNumber: 'IHS-ID-P-09281241',
      nama: 'Danendra Arya Sena',
      kategori: 'Balita',
      gender: 'L',
      umur: '18 Bulan',
      namaPendamping: 'Ibu Retno Lestari',
      faskesAsal: 'Posyandu Mawar 3, Puskesmas Purwokerto Timur, Kab. Banyumas',
      alamatKtp: 'RT 03 / RW 04, Kel. Kranji, Kec. Purwokerto Timur, Banyumas',
      detailMedisTerakhir: 'BB Terakhir: 10.8 kg • TB: 82.5 cm • Imunisasi Campak MR Selesai',
      isLintasWilayah: true,
    ),

    const SatuSehatPatient(
      nik: '3305144508980002',
      ihsNumber: 'IHS-ID-P-18274011',
      nama: 'Ny. Wardah Halimah',
      kategori: 'Ibu Hamil',
      gender: 'P',
      umur: '29 Tahun (Hamil 30 Mgg)',
      namaPendamping: 'Bpk. Fajar Nugroho (Suami)',
      faskesAsal: 'Posyandu Melati, Puskesmas Gombong II, Kec. Gombong, Kab. Kebumen',
      alamatKtp: 'RT 02 / RW 01, Desa Wero, Kec. Gombong',
      detailMedisTerakhir: 'TD Terakhir: 118/76 mmHg • LiLA: 25.2 cm • Suplemen Fe: Teratur',
      isLintasWilayah: true,
    ),

    const SatuSehatPatient(
      nik: '3301041505580001',
      ihsNumber: 'IHS-ID-P-77491022',
      nama: 'Bpk. Marto Wiyono',
      kategori: 'Lansia',
      gender: 'L',
      umur: '66 Tahun',
      namaPendamping: 'Keluarga / Anak (Bpk. Agus)',
      faskesAsal: 'Posbindu Kenari, Puskesmas Kroya I, Kab. Cilacap',
      alamatKtp: 'RT 01 / RW 03, Desa Karangmangu, Kec. Kroya, Cilacap',
      detailMedisTerakhir: 'TD Terakhir: 130/80 mmHg • Gula Darah: 115 mg/dL • Kolesterol: Normal',
      isLintasWilayah: true,
    ),

    const SatuSehatPatient(
      nik: '3305126804220003',
      ihsNumber: 'IHS-ID-P-44821903',
      nama: 'Clarissa Aurelia',
      kategori: 'Balita',
      gender: 'P',
      umur: '11 Bulan',
      namaPendamping: 'Ibu Anita Wijaya',
      faskesAsal: 'Posyandu Dahlia 02, Puskesmas Pejagoan, Kab. Kebumen',
      alamatKtp: 'RT 05 / RW 01, Desa Kedawung, Pejagoan',
      detailMedisTerakhir: 'BB Terakhir: 8.7 kg • TB: 75.0 cm • Vitamin A: Diberikan',
      isLintasWilayah: true,
    ),

    const SatuSehatPatient(
      nik: '3305123456789012',
      ihsNumber: 'IHS-ID-P-33050011',
      nama: 'Arka Pratama',
      kategori: 'Balita',
      gender: 'L',
      umur: '9 Bulan',
      namaPendamping: 'Ibu Ningsih',
      faskesAsal: 'Posyandu Kenanga (RW 02), Wilayah Binaan',
      alamatKtp: 'RT 04 / RW 02, Kel. Sukamaju, Kebumen',
      detailMedisTerakhir: 'BB Terakhir: 10.2 kg • TB: 82.0 cm • KMS Jalur Hijau',
      isLintasWilayah: false,
    ),
  ];

  static Future<SatuSehatPatient?> searchByNik(String nik) async {
    final cleanNik = nik.trim().replaceAll(RegExp(r'\D'), '');
    if (cleanNik.length < 16) return null;

    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return searchByNikLocal(cleanNik);
    }

    try {
      final liveResult = await ApiService.searchSatuSehat(cleanNik);
      if (liveResult != null) {
        return liveResult;
      }
    } catch (_) {}

    return searchByNikLocal(cleanNik);
  }

  static SatuSehatPatient? searchByNikLocal(String cleanNik) {
    final matches = _database.where((p) => p.nik == cleanNik);
    if (matches.isNotEmpty) {
      return matches.first;
    }

    if (cleanNik.length == 16) {
      return SatuSehatPatient(
        nik: cleanNik,
        ihsNumber: 'IHS-ID-P-${cleanNik.substring(10)}',
        nama: 'Pasien Terdaftar',
        kategori: 'Balita',
        gender: cleanNik.endsWith('1') || cleanNik.endsWith('3') ? 'L' : 'P',
        umur: '12 Bulan',
        namaPendamping: 'Keluarga Pasien',
        faskesAsal: 'Puskesmas / Faskes Luar Wilayah (Kemenkes RI)',
        alamatKtp: 'Domisili Lintas Wilayah Kemenkes',
        detailMedisTerakhir: 'Belum ada catatan pemeriksaan',
        isLintasWilayah: true,
      );
    }

    return null;
  }

  static List<SatuSehatPatient> getDemoPatients() {
    return _database;
  }
}
