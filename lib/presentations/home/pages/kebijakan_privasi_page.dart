import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class KebijakanPrivasiPage extends StatefulWidget {
  final bool tampilkanPersetujuan;
  final VoidCallback? onSetuju;

  const KebijakanPrivasiPage({
    super.key,
    this.tampilkanPersetujuan = false,
    this.onSetuju,
  });

  @override
  State<KebijakanPrivasiPage> createState() => _KebijakanPrivasiPageState();
}

class _KebijakanPrivasiPageState extends State<KebijakanPrivasiPage> {
  bool _disetujui = false;

  static const List<Map<String, String>> _poinKebijakan = [
    {
      'judul': '1. Gambaran Umum',
      'isi':
          'KADER+ digunakan oleh kader posyandu untuk mencatat dan memantau data kegiatan Posyandu lintas siklus hidup serta mendukung proses sinkronisasi data ke sistem yang dikelola pihak berwenang.',
    },
    {
      'judul': '2. Data yang Dikumpulkan',
      'isi':
          'Identitas dasar sasaran/pasien (nama, NIK, jenis kelamin, alamat), data pemantauan kesehatan sesuai kegiatan posyandu, informasi akun kader/pengelola, serta status sinkronisasi data.',
    },
    {
      'judul': '3. Tujuan Penggunaan Data',
      'isi':
          'Pencatatan kegiatan posyandu, pemantauan sasaran, penyusunan rekapitulasi/pelaporan berjenjang, dan pengelolaan layanan sesuai kewenangan.',
    },
    {
      'judul': '4. Penyimpanan Lokal & Sinkronisasi',
      'isi':
          'Data dapat disimpan sementara di perangkat lokal agar pencatatan tetap berjalan saat jaringan kurang stabil, lalu dikirim ke server saat koneksi tersedia dan status sinkronisasinya diperbarui.',
    },
    {
      'judul': '5. Kerahasiaan & Keamanan',
      'isi':
          'Akses data dibatasi sesuai peran pengguna. Kader dan pengelola wajib menjaga kerahasiaan data pasien/sasaran serta dilarang menyebarluaskan atau memakai data di luar keperluan layanan resmi.',
    },
    {
      'judul': '6. Perubahan & Kontak',
      'isi':
          'Kebijakan dapat diperbarui sewaktu-waktu sesuai kebutuhan sistem atau ketentuan pengelola. Pertanyaan terkait data dapat menghubungi instansi/puskesmas pengelola resmi.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: AppColors.outlineSubtle),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 16,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Kebijakan Privasi',
          style: TextStyle(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppColors.blushGradient,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.blushPink),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.privacy_tip_outlined,
                            color: AppColors.onBlush,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Kebijakan Privasi KADER+',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onBlush,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Terakhir diperbarui: 29 Desember 2026',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onBlush.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._poinKebijakan.map(
                    (poin) => _BagianKebijakan(
                      judul: poin['judul']!,
                      isi: poin['isi']!,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.tampilkanPersetujuan)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: const Border(
                    top: BorderSide(color: AppColors.outlineSubtle),
                  ),
                  boxShadow: AppColors.softShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AppColors.primary,
                      value: _disetujui,
                      onChanged: (val) {
                        setState(() {
                          _disetujui = val ?? false;
                        });
                      },
                      title: const Text(
                        'Saya telah membaca dan menyetujui Kebijakan Privasi KADER+ serta menjaga kerahasiaan data.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.onSurface,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _disetujui ? widget.onSetuju : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Lanjutkan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BagianKebijakan extends StatelessWidget {
  final String judul;
  final String isi;

  const _BagianKebijakan({
    required this.judul,
    required this.isi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isi,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.onSurfaceMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
