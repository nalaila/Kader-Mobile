import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class BantuanPanduanScreen extends StatefulWidget {
  const BantuanPanduanScreen({super.key});

  @override
  State<BantuanPanduanScreen> createState() => _BantuanPanduanScreenState();
}

class _BantuanPanduanScreenState extends State<BantuanPanduanScreen> {
  String _searchQuery = '';
  int _selectedCategoryIndex = 0;

  final List<String> _categories = [
    'Semua',
    'Alur ILP Posyandu',
    'Standar Ukur KMS',
    'Kriteria Rujukan',
  ];

  final List<Map<String, dynamic>> _panduanList = [
    {
      'kategori': 'Alur ILP Posyandu',
      'title': 'Alur Pelayanan 5 Langkah Posyandu Siklus Hidup',
      'icon': Icons.alt_route_rounded,
      'color': AppColors.onPeriwinkle,
      'bg': AppColors.periwinkleEnd,
      'content':
          '1. Langkah 1 (Pendaftaran): Verifikasi identitas pasien melalui 16 digit NIK atau Scan Kartu/QR.\n\n'
          '2. Langkah 2 (Penimbangan & Pengukuran): Timbang berat badan, ukur panjang/tinggi badan, lingkar kepala balita, dan tensimeter + LiLA untuk ibu hamil/lansia.\n\n'
          '3. Langkah 3 (Pencatatan): Input hasil pemeriksaan ke aplikasi Kader+ (otomatis tersimpan offline jika sinyal lemah).\n\n'
          '4. Langkah 4 (Pelayanan Kesehatan & Penyuluhan): Konseling gizi, pemberian vitamin A, imunisasi dasar, atau Pemberian Makanan Tambahan (PMT).\n\n'
          '5. Langkah 5 (Validasi): Rekapitulasi data harian disinkronkan ke server puskesmas.',
    },
    {
      'kategori': 'Standar Ukur KMS',
      'title': 'Cara Pengukuran Antropometri Balita yang Benar',
      'icon': Icons.straighten_rounded,
      'color': AppColors.onPeriwinkle,
      'bg': AppColors.periwinkleEnd,
      'content':
          '• Timbangan Balita: Letakkan di permukaan datar keras. Kalibrasi ke angka 0.00 kg sebelum balita ditimbang dengan pakaian seminimal mungkin.\n\n'
          '• Panjang Badan (0-23 Bulan): Ukur telentang (Infantometer) dengan puncak kepala menempel pembatas dan telapak kaki tegak lurus 90°.\n\n'
          '• Tinggi Badan (≥ 24 Bulan): Ukur berdiri (Stadiometer) dengan 5 titik menempel dinding (kepala, bahu, bokong, betis, tumit).\n\n'
          '• Lingkar Kepala: Gunakan pita ukur non-elastis melewati bagian menonjol di atas alis dan bagian belakang kepala.',
    },
    {
      'kategori': 'Alur ILP Posyandu',
      'title': 'Pencarian Pasien NIK Lintas Wilayah',
      'icon': Icons.hub_outlined,
      'color': AppColors.onBlush,
      'bg': AppColors.blushPinkSoft,
      'content':
          'Pasien yang berasal dari luar wilayah atau pendatang (tamu) tetap dapat dilayani tanpa perlu daftar ulang manual dari awal:\n\n'
          '1. Buka menu Beranda atau menu Pasien, lalu pilih "Pencarian NIK".\n'
          '2. Ketikkan 16 digit NIK pasien yang tertera di KTP atau KIA.\n'
          '3. Sistem akan menarik otomatis rekam data riwayat kunjungan faskes sebelumnya.\n'
          '4. Tambahkan catatan pemeriksaan hari ini dan data akan langsung terhubung.',
    },
    {
      'kategori': 'Kriteria Rujukan',
      'title': 'Kapan Balita Harus Dirujuk ke Puskesmas?',
      'icon': Icons.medical_services_outlined,
      'color': AppColors.onWarningContainer,
      'bg': AppColors.warningContainer,
      'content':
          'Segera buat rujukan apabila ditemukan tanda berikut:\n\n'
          '• Garis Merah KMS: Berat badan di bawah garis merah (BGM) atau kurus sekali.\n'
          '• Status Tidak Naik (T): Dua kali berturut-turut berat badan tidak naik pada grafik bulanan.\n'
          '• Perkembangan Terlambat: Balita belum mencapai milestone motorik sesuai usianya.\n'
          '• Gejala Sakit: Diare dehidrasi, demam >3 hari, atau batuk sesak.',
    },
    {
      'kategori': 'Kriteria Rujukan',
      'title': 'Indikasi Risiko Ibu Hamil (Bumil KEK & Anemia)',
      'icon': Icons.favorite_border_rounded,
      'color': AppColors.onBlush,
      'bg': AppColors.blushPinkSoft,
      'content':
          '• Kurang Energi Kronis (KEK): Ditandai dengan ukuran Lingkar Lengan Atas (LiLA) < 23.5 cm. Wajib didaftarkan program PMT pemulihan.\n\n'
          '• Tekanan Darah Tinggi: Sistolik ≥ 140 mmHg atau Diastolik ≥ 90 mmHg (risiko preeklampsia).\n\n'
          '• Anemia: Ibu hamil pucat, mudah lelah, dan kadar Hb < 11 g/dL memerlukan tablet tambah darah (TTD) tambahan.',
    },
    {
      'kategori': 'Alur ILP Posyandu',
      'title': 'Mode Offline & Sinkronisasi Lapangan',
      'icon': Icons.wifi_off_rounded,
      'color': AppColors.onLime,
      'bg': AppColors.limeEnd,
      'content':
          'Aplikasi Kader+ dirancang bekerja "Offline-First". Selama posyandu berlangsung di tempat tanpa sinyal internet:\n\n'
          '• Seluruh data timbang ukur tersimpan aman di database lokal HP Anda.\n'
          '• Indikator "Pending Sync" di pojok kanan atas beranda akan mencatat jumlah antrean data.\n'
          '• Ketika HP terhubung WiFi atau data seluler, tekan "Sinkronkan Sekarang" untuk mengirimkan data ke server.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _panduanList.where((item) {
      final matchesSearch = _searchQuery.isEmpty ||
          item['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item['content'].toString().toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategoryIndex == 0 ||
          item['kategori'] == _categories[_selectedCategoryIndex];

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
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
          'Bantuan & Panduan',
          style: TextStyle(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceInput,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Cari topik panduan, KMS, atau rujukan...',
                  hintStyle: const TextStyle(color: AppColors.onSurfaceMuted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.onSurfaceMuted, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18, color: AppColors.onSurfaceMuted),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_categories.length, (index) {
                  final isSelected = _selectedCategoryIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_categories[index]),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedCategoryIndex = index);
                        }
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceSubtle,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9999),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : AppColors.outlineSubtle,
                        ),
                      ),
                      showCheckmark: false,
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),

            _buildEmergencyContactsCard(),
            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Daftar Panduan Praktis',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${filtered.length} Topik',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (filtered.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.outlineSubtle),
                ),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    const Text(
                      'Topik panduan tidak ditemukan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.darkSlate,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Coba gunakan kata kunci lain seperti KMS, NIK, atau LiLA',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...filtered.map((item) => _buildPanduanCard(item)),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyContactsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.periwinkleEnd,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.support_agent_rounded, color: AppColors.onPeriwinkle, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kontak Pembina Posyandu',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      'Konsultasi langsung dengan tim medis wilayah',
                      style: TextStyle(fontSize: 11, color: AppColors.onSurfaceMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildContactRow(
            name: 'Bidan Eni Rahmawati, S.Tr.Keb',
            role: 'Bidan Desa Pembina RW 02',
            phone: '0813-8899-7711',
            icon: Icons.person_pin_rounded,
            badgeColor: AppColors.blushPinkSoft,
            badgeTextColor: AppColors.onBlush,
          ),
          const Divider(height: 20, color: AppColors.outlineSubtle),
          _buildContactRow(
            name: 'Puskesmas Kecamatan Kenanga',
            role: 'Layanan Rujukan & Konsultasi Gizi',
            phone: '(021) 8876-5432',
            icon: Icons.local_hospital_rounded,
            badgeColor: AppColors.periwinkleEnd,
            badgeTextColor: AppColors.onPeriwinkle,
          ),
          const Divider(height: 20, color: AppColors.outlineSubtle),
          _buildContactRow(
            name: 'Pusat Bantuan Kader+ (WhatsApp)',
            role: 'Bantuan Teknis Aplikasi 24 Jam',
            phone: '0857-1122-3344',
            icon: Icons.chat_rounded,
            badgeColor: AppColors.limeEnd,
            badgeTextColor: AppColors.onLime,
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required String name,
    required String role,
    required String phone,
    required IconData icon,
    required Color badgeColor,
    required Color badgeTextColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: badgeTextColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.onSurface),
              ),
              const SizedBox(height: 2),
              Text(
                role,
                style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(color: AppColors.outlineSubtle),
          ),
          child: Text(
            phone,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPanduanCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: item['bg'] as Color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item['icon'] as IconData,
              color: item['color'] as Color,
              size: 20,
            ),
          ),
          title: Text(
            item['title'] as String,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.onSurface,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: item['bg'] as Color,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  item['kategori'] as String,
                  style: TextStyle(
                    fontSize: 10,
                    color: item['color'] as Color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                item['content'] as String,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurface,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
