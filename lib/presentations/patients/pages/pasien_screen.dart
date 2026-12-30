import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../../core/database/database_helper.dart';
import '../../../shared/custom_bottom_nav.dart';
import '../../../theme/app_colors.dart';
import '../../widgets/satu_sehat_search_sheet.dart';
import 'data_anak_screen.dart';

enum PatientSortOption {
  terbaru,
  terlama,
  namaAsc,
  namaDesc,
  menungguFirst,
}

class PasienScreen extends StatefulWidget {
  final String initialCategory;

  const PasienScreen({super.key, this.initialCategory = 'Semua'});

  @override
  State<PasienScreen> createState() => _PasienScreenState();
}

class _PasienScreenState extends State<PasienScreen> {
  int _selectedFilter = 0; // 0 = Hari Ini, 1 = Semua
  late String _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  PatientSortOption _currentSort = PatientSortOption.terbaru;

  List<Map<String, dynamic>> _allPatients = [
    {
      'id_lokal': 1,
      'nama': 'Arka Pratama',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '9 Bulan',
      'sub': 'Ibu Ningsih',
      'detail': 'BB: 10.2 kg • TB: 82 cm',
      'status': 'Selesai',
      'isHariIni': true,
      'created_at': '2026-10-24T09:30:00.000',
    },
    {
      'id_lokal': 2,
      'nama': 'Ny. Siti Rahma',
      'kategori': 'Ibu Hamil',
      'gender': 'P',
      'umur': '28 Tahun',
      'sub': 'Hamil 24 Mgg • Bpk. Ridwan',
      'detail': 'TD: 115/75 • LiLA: 24.5 cm',
      'status': 'Selesai',
      'isHariIni': true,
      'created_at': '2026-10-24T09:15:00.000',
    },
    {
      'id_lokal': 3,
      'nama': 'Bpk. Supardi',
      'kategori': 'Lansia',
      'gender': 'L',
      'umur': '65 Tahun',
      'sub': 'RT 03 / RW 02',
      'detail': 'TD: 125/80 mmHg • GDS: 110 mg',
      'status': 'Selesai',
      'isHariIni': true,
      'created_at': '2026-10-24T09:00:00.000',
    },
    {
      'id_lokal': 4,
      'nama': 'Aisyah Putri',
      'kategori': 'Balita',
      'gender': 'P',
      'umur': '14 Bulan',
      'sub': 'Ibu Dewi',
      'detail': 'BB: 9.1 kg • TB: 78.5 cm',
      'status': 'Selesai',
      'isHariIni': true,
      'created_at': '2026-10-24T08:45:00.000',
    },
    {
      'id_lokal': 5,
      'nama': 'Ny. Fitri Handayani',
      'kategori': 'Ibu Hamil',
      'gender': 'P',
      'umur': '25 Tahun',
      'sub': 'Hamil 12 Mgg • Bpk. Dedi',
      'detail': 'TD: 120/80 • LiLA: 23.8 cm',
      'status': 'Menunggu',
      'isHariIni': true,
      'created_at': '2026-10-24T08:30:00.000',
    },
    {
      'id_lokal': 6,
      'nama': 'Kenzie Alfarezel',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '4 Bulan',
      'sub': 'Ibu Maya',
      'detail': 'BB: 6.5 kg • TB: 63 cm',
      'status': 'Menunggu',
      'isHariIni': true,
      'created_at': '2026-10-24T08:15:00.000',
    },
    {
      'id_lokal': 7,
      'nama': 'Ibu Sumarni',
      'kategori': 'Lansia',
      'gender': 'P',
      'umur': '62 Tahun',
      'sub': 'RT 01 / RW 02',
      'detail': 'TD: 135/85 mmHg • GDS: 125 mg',
      'status': 'Menunggu',
      'isHariIni': true,
      'created_at': '2026-10-24T08:00:00.000',
    },
    {
      'id_lokal': 8,
      'nama': 'Rizky Ramadhan',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '2 Tahun',
      'sub': 'Ibu Fatimah',
      'detail': 'BB: 12.3 kg • TB: 88 cm',
      'status': 'Selesai',
      'isHariIni': false,
      'created_at': '2026-10-23T09:30:00.000',
    },
    {
      'id_lokal': 9,
      'nama': 'Ny. Anisa Maharani',
      'kategori': 'Ibu Hamil',
      'gender': 'P',
      'umur': '30 Tahun',
      'sub': 'Hamil 32 Mgg • Bpk. Taufik',
      'detail': 'TD: 118/78 • LiLA: 25.0 cm',
      'status': 'Selesai',
      'isHariIni': false,
      'created_at': '2026-10-23T09:00:00.000',
    },
    {
      'id_lokal': 10,
      'nama': 'Bpk. Joko Susilo',
      'kategori': 'Lansia',
      'gender': 'L',
      'umur': '68 Tahun',
      'sub': 'RT 02 / RW 02',
      'detail': 'TD: 130/80 mmHg • GDS: 115 mg',
      'status': 'Selesai',
      'isHariIni': false,
      'created_at': '2026-10-22T08:45:00.000',
    },
    {
      'id_lokal': 11,
      'nama': 'Naura Salsabila',
      'kategori': 'Balita',
      'gender': 'P',
      'umur': '18 Bulan',
      'sub': 'Ibu Zahra',
      'detail': 'BB: 10.5 kg • TB: 83 cm',
      'status': 'Selesai',
      'isHariIni': false,
      'created_at': '2026-10-21T09:15:00.000',
    },
    {
      'id_lokal': 12,
      'nama': 'Ny. Ratna Wulandari',
      'kategori': 'Ibu Hamil',
      'gender': 'P',
      'umur': '27 Tahun',
      'sub': 'Hamil 18 Mgg • Bpk. Dimas',
      'detail': 'TD: 110/70 • LiLA: 24.0 cm',
      'status': 'Selesai',
      'isHariIni': false,
      'created_at': '2026-10-20T10:00:00.000',
    },
    {
      'id_lokal': 13,
      'nama': 'Ibu Endang Lestari',
      'kategori': 'Lansia',
      'gender': 'P',
      'umur': '60 Tahun',
      'sub': 'RT 04 / RW 02',
      'detail': 'TD: 120/80 mmHg • GDS: 105 mg',
      'status': 'Selesai',
      'isHariIni': false,
      'created_at': '2026-10-19T09:00:00.000',
    },
    {
      'id_lokal': 14,
      'nama': 'Zayan Arkana',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '6 Bulan',
      'sub': 'Ibu Ratih',
      'detail': 'BB: 7.9 kg • TB: 68 cm',
      'status': 'Selesai',
      'isHariIni': false,
      'created_at': '2026-10-18T08:30:00.000',
    },
    {
      'id_lokal': 15,
      'nama': 'Bpk. Harun Al-Rasyid',
      'kategori': 'Lansia',
      'gender': 'L',
      'umur': '71 Tahun',
      'sub': 'RT 05 / RW 02',
      'detail': 'TD: 140/90 mmHg • GDS: 130 mg',
      'status': 'Selesai',
      'isHariIni': false,
      'created_at': '2026-10-17T09:15:00.000',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _loadLocalPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getSortLabel(PatientSortOption sort) {
    switch (sort) {
      case PatientSortOption.terbaru:
        return 'Terbaru';
      case PatientSortOption.terlama:
        return 'Terlama';
      case PatientSortOption.namaAsc:
        return 'Nama (A-Z)';
      case PatientSortOption.namaDesc:
        return 'Nama (Z-A)';
      case PatientSortOption.menungguFirst:
        return 'Menunggu';
    }
  }

  Future<void> _loadLocalPatients() async {
    try {
      final dbPatients = await DatabaseHelper.instance.getAllPasien();
      if (dbPatients.isNotEmpty && mounted) {
        final List<Map<String, dynamic>> loaded = [];
        for (final row in dbPatients) {
          final isSynced = (row['is_synced'] == 1);
          final bool isHariIni =
              (row['is_hari_ini'] == 1) || (row['is_hari_ini'] == null);
          loaded.add({
            'id_lokal': row['id'],
            'nama': row['nama'] ?? 'Pasien Baru',
            'kategori': row['kategori'] ?? 'Balita',
            'gender': row['gender'] ?? 'L',
            'umur': row['umur'] ?? 'Baru Datang',
            'sub': row['sub'] ?? (row['alamat'] ?? 'Posyandu Kenanga'),
            'detail': row['detail'] ?? '',
            'status': row['status'] ?? (isSynced ? 'Selesai' : 'Menunggu'),
            'nik': row['nik']?.toString(),
            'alamat': row['alamat']?.toString(),
            'created_at': row['created_at'],
            'isHariIni': isHariIni,
            'isPasienBaru': (row['status'] == 'Menunggu' ||
                row['umur'] == 'Baru Datang' ||
                (row['detail'] ?? '').toString().trim().isEmpty ||
                (row['detail'] ?? '').toString().contains('Offline')),
          });
        }
        setState(() => _allPatients = loaded);
      }
    } catch (e) {
      debugPrint('[PasienScreen] Error loading local SQLite patients: $e');
    }
  }

  DateTime _parseDate(dynamic val) {
    if (val is DateTime) return val;
    if (val is String && val.isNotEmpty) {
      final parsed = DateTime.tryParse(val);
      if (parsed != null) return parsed;
    }
    return DateTime(2026, 1, 1);
  }

  List<Map<String, dynamic>> _getFilteredPatients() {
    final list = _allPatients.where((p) {
      if (_selectedFilter == 0 && p['isHariIni'] != true) return false;
      if (_selectedCategory != 'Semua' && p['kategori'] != _selectedCategory) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase().trim();
        final fields = [
          p['nama'],
          p['sub'],
          p['detail'],
          p['nik'],
          p['status'],
          p['kategori'],
        ].map((v) => (v ?? '').toString().toLowerCase());
        if (!fields.any((f) => f.contains(q))) return false;
      }
      return true;
    }).toList();

    switch (_currentSort) {
      case PatientSortOption.terbaru:
        list.sort((a, b) {
          final dateComp =
              _parseDate(b['created_at']).compareTo(_parseDate(a['created_at']));
          if (dateComp != 0) return dateComp;
          final idA = a['id_lokal'] is int ? a['id_lokal'] as int : 0;
          final idB = b['id_lokal'] is int ? b['id_lokal'] as int : 0;
          return idB.compareTo(idA);
        });
        break;
      case PatientSortOption.terlama:
        list.sort((a, b) {
          final dateComp =
              _parseDate(a['created_at']).compareTo(_parseDate(b['created_at']));
          if (dateComp != 0) return dateComp;
          final idA = a['id_lokal'] is int ? a['id_lokal'] as int : 0;
          final idB = b['id_lokal'] is int ? b['id_lokal'] as int : 0;
          return idA.compareTo(idB);
        });
        break;
      case PatientSortOption.namaAsc:
        list.sort((a, b) => (a['nama'] ?? '')
            .toString()
            .toLowerCase()
            .compareTo((b['nama'] ?? '').toString().toLowerCase()));
        break;
      case PatientSortOption.namaDesc:
        list.sort((a, b) => (b['nama'] ?? '')
            .toString()
            .toLowerCase()
            .compareTo((a['nama'] ?? '').toString().toLowerCase()));
        break;
      case PatientSortOption.menungguFirst:
        list.sort((a, b) {
          final mA = a['status'] == 'Menunggu' ? 0 : 1;
          final mB = b['status'] == 'Menunggu' ? 0 : 1;
          if (mA != mB) return mA.compareTo(mB);
          return _parseDate(b['created_at'])
              .compareTo(_parseDate(a['created_at']));
        });
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _getFilteredPatients();

    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 2),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadLocalPatients,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildHeader(),
                      const SizedBox(height: 16),
                      _buildSearchBar(),
                      const SizedBox(height: 10),
                      _buildSatuSehatQuickStrip(),
                      const SizedBox(height: 12),
                      _buildTimeAndSortBar(),
                      const SizedBox(height: 12),
                      _buildCategoryChips(),
                      const SizedBox(height: 12),
                      _buildCountBar(filtered.length),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverToBoxAdapter(child: _buildEmptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildPatientCard(filtered[index]),
                      childCount: filtered.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data Sasaran',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                  letterSpacing: -0.25,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Integrasi Layanan Primer • Posyandu Kenanga',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _showExportModal(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.outlineSubtle),
              ),
              child: const Icon(
                Icons.file_download_outlined,
                color: AppColors.onSurface,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (val) => setState(() => _searchQuery = val),
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.onSurfaceInput,
      ),
      decoration: InputDecoration(
        hintText: 'Cari nama atau NIK...',
        hintStyle: const TextStyle(
          fontSize: 14,
          color: AppColors.onSurfaceMuted,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.onSurfaceMuted,
          size: 20,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(
                  Icons.clear_rounded,
                  size: 18,
                  color: AppColors.onSurfaceMuted,
                ),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              )
            : null,
        filled: true,
        fillColor: AppColors.surfaceInput,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9999),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildSatuSehatQuickStrip() {
    return InkWell(
      onTap: () => SatuSehatSearchSheet.show(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.periwinkleEnd.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.periwinkleStart.withValues(alpha: 0.6),
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.hub_outlined, size: 17, color: AppColors.onPeriwinkle),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Cari Pasien Lintas Faskes (NIK)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onPeriwinkle,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 6),
            Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: AppColors.onPeriwinkle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeAndSortBar() {
    final int hariIniCount =
        _allPatients.where((p) => p['isHariIni'] == true).length;
    final int semuaCount = _allPatients.length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceInput,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: _buildTimePill(
                    label: 'Hari Ini ($hariIniCount)',
                    isActive: _selectedFilter == 0,
                    onTap: () => setState(() => _selectedFilter = 0),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: _buildTimePill(
                    label: 'Semua ($semuaCount)',
                    isActive: _selectedFilter == 1,
                    onTap: () => setState(() => _selectedFilter = 1),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: () => _showSortModal(context),
          borderRadius: BorderRadius.circular(9999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceInput,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.swap_vert_rounded,
                  size: 16,
                  color: AppColors.onSurface,
                ),
                const SizedBox(width: 4),
                Text(
                  _getSortLabel(_currentSort),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimePill({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: isActive ? AppColors.softShadow : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive ? AppColors.onSurface : AppColors.onSurfaceMuted,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    final currentScope = _selectedFilter == 0
        ? _allPatients.where((p) => p['isHariIni'] == true).toList()
        : _allPatients;

    final items = [
      {
        'key': 'Semua',
        'label': 'Semua (${currentScope.length})',
        'bg': AppColors.surfaceInput,
      },
      {
        'key': 'Balita',
        'label':
            'Balita (${currentScope.where((p) => p['kategori'] == 'Balita').length})',
        'bg': AppColors.blushPinkSoft,
      },
      {
        'key': 'Ibu Hamil',
        'label':
            'Ibu Hamil (${currentScope.where((p) => p['kategori'] == 'Ibu Hamil').length})',
        'bg': AppColors.periwinkleEnd,
      },
      {
        'key': 'Lansia',
        'label':
            'Lansia (${currentScope.where((p) => p['kategori'] == 'Lansia').length})',
        'bg': AppColors.limeEnd,
      },
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((cat) {
          final isSel = _selectedCategory == cat['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () =>
                  setState(() => _selectedCategory = cat['key'] as String),
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSel ? AppColors.primary : cat['bg'] as Color,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  cat['label'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isSel ? AppColors.onPrimary : AppColors.onSurface,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCountBar(int count) {
    return Text(
      'Menampilkan $count Sasaran',
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurfaceMuted,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.surfaceInput,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 26,
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Data sasaran tidak ditemukan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Coba kata kunci lain atau cari berdasarkan NIK lintas faskes.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> p) {
    final String name = p['nama'] as String;
    final String kategori = p['kategori'] as String;
    final String gender = p['gender'] as String;
    final String umur = p['umur'] as String;
    final String sub = p['sub'] as String;
    final String detail = p['detail'] as String;
    final String status = p['status'] as String;

    final bool isSelesai = status == 'Selesai';
    final Color avatarBg = kategori == 'Balita'
        ? AppColors.blushPinkSoft
        : (kategori == 'Ibu Hamil'
            ? AppColors.periwinkleEnd
            : AppColors.limeEnd);
    final IconData avatarIcon = kategori == 'Balita'
        ? Icons.child_care_rounded
        : (kategori == 'Ibu Hamil'
            ? Icons.pregnant_woman_rounded
            : (gender == 'L'
                ? Icons.elderly_rounded
                : Icons.elderly_woman_rounded));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          final bool isPasienBaru = p['isPasienBaru'] == true ||
              status == 'Menunggu' ||
              umur == 'Baru Datang';

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DataAnakScreen(
                isDariScan: false,
                id: p['id_lokal'] is int ? p['id_lokal'] as int : null,
                nama: name,
                gender: gender,
                umur: umur,
                namaIbu: sub,
                alamat: p['alamat']?.toString() ?? 'Posyandu Kenanga',
                kategori: kategori,
                nik: p['nik']?.toString(),
                isPasienBaru: isPasienBaru,
              ),
            ),
          );
          if (mounted) _loadLocalPatients();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: avatarBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(avatarIcon, size: 20, color: AppColors.onSurface),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$umur • $sub',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detail.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceInput,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          detail,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelesai
                          ? AppColors.successContainer
                          : AppColors.warningContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSelesai
                            ? AppColors.onSuccessContainer
                            : AppColors.onWarningContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _showEditPasienModal(p),
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceInput,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 13,
                            color: AppColors.onSurfaceMuted,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Ubah',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // === MODAL EDIT DATA PASIEN ===
  void _showEditPasienModal(Map<String, dynamic> p) {
    final namaCtrl = TextEditingController(text: p['nama']?.toString() ?? '');
    final umurCtrl = TextEditingController(text: p['umur']?.toString() ?? '');
    final subCtrl = TextEditingController(text: p['sub']?.toString() ?? '');
    final alamatCtrl =
        TextEditingController(text: p['alamat']?.toString() ?? '');
    String selectedGender = p['gender']?.toString() ?? 'L';
    String selectedKategori = p['kategori']?.toString() ?? 'Balita';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                top: 14,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.outline,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ubah Data Pasien',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              Text(
                                'Perbarui nama, jenis kelamin, dan identitas',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: AppColors.onSurfaceMuted),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildModalInput('Nama Lengkap Pasien *', namaCtrl,
                        'Masukkan nama pasien'),
                    const SizedBox(height: 14),
                    const Text(
                      'Jenis Kelamin (Gender) *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildGenderToggle(
                            label: 'Laki-laki (L)',
                            icon: Icons.male_rounded,
                            isSelected: selectedGender == 'L',
                            selectedBg: AppColors.periwinkleEnd,
                            onTap: () =>
                                setModalState(() => selectedGender = 'L'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildGenderToggle(
                            label: 'Perempuan (P)',
                            icon: Icons.female_rounded,
                            isSelected: selectedGender == 'P',
                            selectedBg: AppColors.blushPink,
                            onTap: () =>
                                setModalState(() => selectedGender = 'P'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Kategori Sasaran ILP *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          'Balita',
                          'Ibu Hamil',
                          'Lansia',
                          'Remaja',
                        ].map((kat) {
                          final isSel = selectedKategori == kat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () => setModalState(
                                () => selectedKategori = kat,
                              ),
                              borderRadius: BorderRadius.circular(9999),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSel
                                      ? AppColors.primary
                                      : AppColors.surfaceInput,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  kat,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isSel
                                        ? AppColors.onPrimary
                                        : AppColors.onSurfaceMuted,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildModalInput('Usia / Umur *', umurCtrl,
                        'Contoh: 9 Bulan / 28 Tahun'),
                    const SizedBox(height: 14),
                    _buildModalInput('Nama Ibu / Pendamping', subCtrl,
                        'Contoh: Ibu Ningsih'),
                    const SizedBox(height: 14),
                    _buildModalInput('Alamat Domisili', alamatCtrl,
                        'Contoh: RT 03 / RW 05, Kenanga'),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          final newNama = namaCtrl.text.trim();
                          if (newNama.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Nama pasien tidak boleh kosong!'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }

                          final newUmur = umurCtrl.text.trim().isNotEmpty
                              ? umurCtrl.text.trim()
                              : (p['umur']?.toString() ?? '');
                          final newSub = subCtrl.text.trim().isNotEmpty
                              ? subCtrl.text.trim()
                              : (p['sub']?.toString() ?? '');
                          final newAlamat = alamatCtrl.text.trim().isNotEmpty
                              ? alamatCtrl.text.trim()
                              : (p['alamat']?.toString() ?? '');

                          await DatabaseHelper.instance.updatePasien(
                            id: p['id_lokal'] is int
                                ? p['id_lokal'] as int
                                : null,
                            nik: p['nik']?.toString(),
                            originalNama: p['nama']?.toString(),
                            data: {
                              'nama': newNama,
                              'gender': selectedGender,
                              'kategori': selectedKategori,
                              'umur': newUmur,
                              'sub': newSub,
                              'alamat': newAlamat,
                            },
                          );

                          await _loadLocalPatients();

                          if (ctx.mounted) Navigator.pop(ctx);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Data pasien $newNama berhasil diperbarui!',
                                ),
                                backgroundColor: AppColors.success,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Simpan Perubahan',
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
            );
          },
        );
      },
    );
  }

  Widget _buildModalInput(
    String label,
    TextEditingController controller,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceInput),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.onSurfaceMuted,
            ),
            filled: true,
            fillColor: AppColors.surfaceInput,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderToggle({
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color selectedBg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: AppColors.onSurface),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: AppColors.onSurface,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === MODAL SORT ===
  void _showSortModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(ctx).padding.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outline,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Urutkan Data Sasaran',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.onSurfaceMuted),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildSortOptionItem(
                  ctx,
                  option: PatientSortOption.terbaru,
                  title: 'Terbaru ke Terlama',
                  subtitle: 'Pendaftaran & kunjungan terbaru di atas',
                  icon: Icons.access_time_rounded,
                ),
                _buildSortOptionItem(
                  ctx,
                  option: PatientSortOption.terlama,
                  title: 'Terlama ke Terbaru',
                  subtitle: 'Pendaftaran & data awal posyandu di atas',
                  icon: Icons.history_rounded,
                ),
                _buildSortOptionItem(
                  ctx,
                  option: PatientSortOption.namaAsc,
                  title: 'Nama Sasaran (A - Z)',
                  subtitle: 'Urutkan berdasarkan abjad A ke Z',
                  icon: Icons.sort_by_alpha_rounded,
                ),
                _buildSortOptionItem(
                  ctx,
                  option: PatientSortOption.namaDesc,
                  title: 'Nama Sasaran (Z - A)',
                  subtitle: 'Urutkan berdasarkan abjad Z ke A',
                  icon: Icons.sort_by_alpha_rounded,
                ),
                _buildSortOptionItem(
                  ctx,
                  option: PatientSortOption.menungguFirst,
                  title: 'Prioritas Menunggu',
                  subtitle: 'Sasaran yang belum diperiksa di posisi atas',
                  icon: Icons.pending_actions_rounded,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortOptionItem(
    BuildContext ctx, {
    required PatientSortOption option,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool isSelected = _currentSort == option;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          setState(() => _currentSort = option);
          Navigator.pop(ctx);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color:
                isSelected ? AppColors.blushPinkSoft : AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
                  isSelected ? AppColors.blushPink : AppColors.outlineSubtle,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.blushPink : AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: AppColors.onSurface),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // === MODAL EKSPOR LAPORAN (13a & 13b) ===
  void _showExportModal(BuildContext context) {
    String exportKategori = 'Semua';
    String exportFormat = 'PDF';
    String exportPeriode = 'Hari Ini';
    final Set<String> selectedPatientKeys = <String>{};

    String patientKey(Map<String, dynamic> p) =>
        '${p['nama'] ?? ''}_${p['kategori'] ?? ''}_${p['nik'] ?? ''}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final periodPatients = _allPatients.where((p) {
              if (exportPeriode == 'Hari Ini' && p['isHariIni'] != true) {
                return false;
              }
              return true;
            }).toList();

            final targetList = periodPatients.where((p) {
              if (exportKategori == 'Pilih') {
                return selectedPatientKeys.contains(patientKey(p));
              }
              if (exportKategori != 'Semua' && p['kategori'] != exportKategori) {
                return false;
              }
              return true;
            }).toList();

            final balitaCount = _allPatients
                .where((p) =>
                    (exportPeriode != 'Hari Ini' || p['isHariIni'] == true) &&
                    p['kategori'] == 'Balita')
                .length;
            final bumilCount = _allPatients
                .where((p) =>
                    (exportPeriode != 'Hari Ini' || p['isHariIni'] == true) &&
                    p['kategori'] == 'Ibu Hamil')
                .length;
            final lansiaCount = _allPatients
                .where((p) =>
                    (exportPeriode != 'Hari Ini' || p['isHariIni'] == true) &&
                    p['kategori'] == 'Lansia')
                .length;
            final totalCount = _allPatients
                .where((p) =>
                    exportPeriode != 'Hari Ini' || p['isHariIni'] == true)
                .length;

            return Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(ctx).padding.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.outline,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: AppColors.blushPinkSoft,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.file_download_outlined,
                                  color: AppColors.onBlush,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ekspor Laporan Posyandu',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.onSurface,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      'Unduh register penimbangan & rekam medis',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.onSurfaceMuted,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.onSurfaceMuted,
                          ),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Kategori Sasaran',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildExportChip(
                          label: 'Semua Sasaran ($totalCount)',
                          isSelected: exportKategori == 'Semua',
                          onTap: () =>
                              setSheetState(() => exportKategori = 'Semua'),
                        ),
                        _buildExportChip(
                          label: 'Balita ($balitaCount)',
                          isSelected: exportKategori == 'Balita',
                          onTap: () =>
                              setSheetState(() => exportKategori = 'Balita'),
                        ),
                        _buildExportChip(
                          label: 'Ibu Hamil ($bumilCount)',
                          isSelected: exportKategori == 'Ibu Hamil',
                          onTap: () =>
                              setSheetState(() => exportKategori = 'Ibu Hamil'),
                        ),
                        _buildExportChip(
                          label: 'Lansia ($lansiaCount)',
                          isSelected: exportKategori == 'Lansia',
                          onTap: () =>
                              setSheetState(() => exportKategori = 'Lansia'),
                        ),
                        _buildExportChip(
                          label: 'Pilih Pasien (${selectedPatientKeys.length})',
                          isSelected: exportKategori == 'Pilih',
                          onTap: () =>
                              setSheetState(() => exportKategori = 'Pilih'),
                        ),
                      ],
                    ),
                    if (exportKategori == 'Pilih') ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pilih Pasien yang Diunduh',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setSheetState(() {
                                if (selectedPatientKeys.length ==
                                    periodPatients.length) {
                                  selectedPatientKeys.clear();
                                } else {
                                  selectedPatientKeys
                                    ..clear()
                                    ..addAll(periodPatients.map(patientKey));
                                }
                              });
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              selectedPatientKeys.length ==
                                      periodPatients.length
                                  ? 'Kosongkan'
                                  : 'Pilih Semua',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 190),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outlineSubtle),
                        ),
                        child: periodPatients.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: Text(
                                    'Tidak ada pasien pada periode ini',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.onSurfaceMuted,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                itemCount: periodPatients.length,
                                separatorBuilder: (_, __) => const Divider(
                                  height: 1,
                                  color: AppColors.outlineSubtle,
                                ),
                                itemBuilder: (context, index) {
                                  final p = periodPatients[index];
                                  final key = patientKey(p);
                                  final isChecked =
                                      selectedPatientKeys.contains(key);
                                  return CheckboxListTile(
                                    dense: true,
                                    value: isChecked,
                                    activeColor: AppColors.primary,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    title: Text(
                                      p['nama']?.toString() ?? '-',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      '${p['kategori']} • ${p['umur']}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.onSurfaceMuted,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onChanged: (checked) {
                                      setSheetState(() {
                                        if (checked == true) {
                                          selectedPatientKeys.add(key);
                                        } else {
                                          selectedPatientKeys.remove(key);
                                        }
                                      });
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    const Text(
                      'Format Dokumen',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildFormatCard(
                              title: 'Format PDF (.pdf)',
                              subtitle: 'Rekap resmi siap cetak',
                              icon: Icons.picture_as_pdf_outlined,
                              isSelected: exportFormat == 'PDF',
                              onTap: () =>
                                  setSheetState(() => exportFormat = 'PDF'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildFormatCard(
                              title: 'Excel / CSV (.csv)',
                              subtitle: 'Tabel register data SIP',
                              icon: Icons.table_view_outlined,
                              isSelected: exportFormat == 'CSV',
                              onTap: () =>
                                  setSheetState(() => exportFormat = 'CSV'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Periode',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildPeriodePill(
                            label: 'Hari Ini (Sesi Aktif)',
                            isSelected: exportPeriode == 'Hari Ini',
                            onTap: () =>
                                setSheetState(() => exportPeriode = 'Hari Ini'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildPeriodePill(
                            label: 'Bulan Ini (Semua)',
                            isSelected: exportPeriode == 'Bulan Ini',
                            onTap: () => setSheetState(
                                () => exportPeriode = 'Bulan Ini'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.limeEnd,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.limeStart),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.onLime,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Akan mengunduh ${targetList.length} data $exportKategori ($exportPeriode) ke format $exportFormat.',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onLime,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: targetList.isEmpty
                            ? null
                            : () async {
                                Navigator.pop(ctx);
                                final savedFile = await _generateExportFile(
                                  kategori: exportKategori == 'Pilih'
                                      ? 'Pasien_Terpilih'
                                      : exportKategori,
                                  format: exportFormat,
                                  periode: exportPeriode,
                                  patients: targetList,
                                );
                                if (context.mounted) {
                                  _showDownloadSuccessDialog(
                                    context,
                                    savedFile: savedFile,
                                    totalData: targetList.length,
                                    kategori: exportKategori == 'Pilih'
                                        ? 'Pasien Terpilih'
                                        : exportKategori,
                                    format: exportFormat,
                                  );
                                }
                              },
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text(
                          'Unduh Dokumen Sekarang',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExportChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blushPink : AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? AppColors.blushPinkDeep : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.onBlush : AppColors.onSurfaceMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildFormatCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blushPinkSoft : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isSelected ? AppColors.blushPinkDeep : AppColors.outlineSubtle,
            width: isSelected ? 1.6 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 20,
              color:
                  isSelected ? AppColors.onBlush : AppColors.onSurfaceMuted,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodePill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(9999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.onPrimary : AppColors.onSurfaceMuted,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Future<File> _generateExportFile({
    required String kategori,
    required String format,
    required String periode,
    required List<Map<String, dynamic>> patients,
  }) async {
    Directory dir;
    if (Platform.isAndroid) {
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (await downloadDir.exists()) {
        try {
          final testFile = File(
              '${downloadDir.path}/.test_${DateTime.now().millisecondsSinceEpoch}');
          await testFile.writeAsString('test');
          await testFile.delete();
          dir = downloadDir;
        } catch (_) {
          dir = await getApplicationDocumentsDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory();
      }
    } else {
      dir = await getApplicationDocumentsDirectory();
    }

    final cleanKat = kategori.replaceAll(' ', '_');
    final extension = format.toLowerCase().contains('csv') ? 'csv' : 'pdf';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'Laporan_Posyandu_${cleanKat}_$timestamp.$extension';
    final file = File('${dir.path}/$fileName');

    if (extension == 'csv') {
      final StringBuffer buffer = StringBuffer();
      buffer.writeln(
          'No,NIK,Nama,Kategori,Gender,Usia,Pendamping,Detail Pengukuran,Status');
      for (int i = 0; i < patients.length; i++) {
        final p = patients[i];
        buffer.writeln(
            '${i + 1},"${p['nik'] ?? '-'}","${p['nama']}","${p['kategori']}","${p['gender']}","${p['umur']}","${p['sub']}","${p['detail']}","${p['status']}"');
      }
      return await file.writeAsString(buffer.toString());
    }

    final pdf = pw.Document();
    final nowText = DateTime.now().toLocal().toString().split('.').first;
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) => [
          pw.Text(
            'LAPORAN REGISTER PEMERIKSAAN POSYANDU',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Posyandu Kenanga RW 02 • Integrasi Layanan Primer (ILP Kemenkes)',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 12),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Kategori Target : $kategori',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Periode         : $periode',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Waktu Unduh     : $nowText',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Total Sasaran   : ${patients.length} Orang',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Kader Pembina   : Kader Maya (ID: KDR-0492)',
                    style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF1A1D26),
            ),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            headers: const [
              'No',
              'Nama Pasien',
              'Kategori / Usia',
              'Pengukuran',
              'Status',
            ],
            data: List<List<String>>.generate(patients.length, (i) {
              final p = patients[i];
              return [
                '${i + 1}',
                '${p['nama']} (${p['gender'] == 'L' ? 'L' : 'P'})',
                '${p['kategori']} • ${p['umur']}',
                '${p['detail']}',
                '${p['status']}',
              ];
            }),
          ),
          pw.SizedBox(height: 24),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text('Mengetahui,', style: const pw.TextStyle(fontSize: 10)),
                pw.Text('Bidan Desa Pembina Posyandu Kenanga',
                    style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 36),
                pw.Text('( Bdn. Siti Rahmawati, S.Tr.Keb )',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    )),
              ],
            ),
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    return await file.writeAsBytes(bytes);
  }

  void _showDownloadSuccessDialog(
    BuildContext context, {
    required File savedFile,
    required int totalData,
    required String kategori,
    required String format,
  }) {
    final fileName = savedFile.path.split('/').last;
    final folderLabel = savedFile.path.contains('/Download')
        ? 'Folder HP: Download / Unduhan'
        : 'Folder HP: Dokumen Aplikasi';

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: AppColors.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Unduhan Berhasil!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$totalData data $kategori (.${format.toLowerCase()}) berhasil disimpan.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceInput,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.folder_open_rounded,
                        size: 18,
                        color: AppColors.onSurfaceMuted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$folderLabel • $fileName',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await SharePlus.instance.share(
                            ShareParams(
                              files: [XFile(savedFile.path)],
                              text:
                                  'Laporan Posyandu Kenanga - $kategori ($format)',
                            ),
                          );
                        },
                        icon: const Icon(Icons.ios_share_rounded, size: 15),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.onSurface,
                          side: const BorderSide(color: AppColors.outline),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        label: const Text(
                          'Bagikan / Simpan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          elevation: 0,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Selesai',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
