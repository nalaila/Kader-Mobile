import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/database/database_helper.dart';
import '../../../theme/app_colors.dart';
import '../../patients/pages/data_anak_screen.dart';

class PetaSebaranScreen extends StatefulWidget {
  const PetaSebaranScreen({super.key});

  @override
  State<PetaSebaranScreen> createState() => _PetaSebaranScreenState();
}

class _PetaSebaranScreenState extends State<PetaSebaranScreen> {
  static const LatLng _pusatSidogede = LatLng(-7.7235, 109.7965);
  String _selectedCategory = 'Semua';
  Map<String, dynamic>? _selectedPatient;

  final List<Map<String, dynamic>> _patientMarkers = [
    {
      'nama': 'Posyandu Kenanga (Pusat)',
      'kategori': 'Posyandu',
      'sub': 'Posko Layanan RW 02 • Prembun',
      'point': const LatLng(-7.7235, 109.7965),
      'color': AppColors.blushPinkDeep,
      'icon': Icons.local_hospital_rounded,
    },
    {
      'nama': 'Arka Pratama',
      'kategori': 'Balita',
      'sub': '9 Bulan • RT 03 / RW 05',
      'point': const LatLng(-7.7218, 109.7978),
      'color': AppColors.periwinkleStart,
      'icon': Icons.child_care_rounded,
    },
    {
      'nama': 'Aisyah Putri',
      'kategori': 'Balita',
      'sub': '14 Bulan • RT 03 / RW 05',
      'point': const LatLng(-7.7250, 109.7952),
      'color': AppColors.periwinkleStart,
      'icon': Icons.child_care_rounded,
    },
    {
      'nama': 'Ny. Siti Rahma',
      'kategori': 'Ibu Hamil',
      'sub': 'Hamil 24 Mgg • RT 04 / RW 05',
      'point': const LatLng(-7.7210, 109.7942),
      'color': AppColors.blushPink,
      'icon': Icons.pregnant_woman_rounded,
    },
    {
      'nama': 'Ny. Fitri Handayani',
      'kategori': 'Ibu Hamil',
      'sub': 'Hamil 12 Mgg • RT 05 / RW 05',
      'point': const LatLng(-7.7262, 109.7985),
      'color': AppColors.blushPink,
      'icon': Icons.pregnant_woman_rounded,
    },
    {
      'nama': 'Bpk. Supardi',
      'kategori': 'Lansia',
      'sub': '65 Thn • RT 03 / RW 02',
      'point': const LatLng(-7.7242, 109.7996),
      'color': AppColors.limeStart,
      'icon': Icons.elderly_rounded,
    },
    {
      'nama': 'Ibu Sumarni',
      'kategori': 'Lansia',
      'sub': '62 Thn • RT 01 / RW 02',
      'point': const LatLng(-7.7202, 109.7968),
      'color': AppColors.limeStart,
      'icon': Icons.elderly_woman_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedPatient = _patientMarkers[1];
    _loadPatientsFromDb();
  }

  Future<void> _loadPatientsFromDb() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final rows = await db.query('pasien');
      if (rows.isEmpty || !mounted) return;

      final List<Map<String, dynamic>> dbMarkers = [];
      for (final row in rows) {
        final double? lat = (row['latitude'] as num?)?.toDouble();
        final double? lng = (row['longitude'] as num?)?.toDouble();
        if (lat == null || lng == null) continue;

        final String kategori = (row['kategori'] ?? 'Balita').toString();
        Color pinColor = AppColors.periwinkleStart;
        IconData pinIcon = Icons.child_care_rounded;

        if (kategori.toLowerCase().contains('hamil')) {
          pinColor = AppColors.blushPink;
          pinIcon = Icons.pregnant_woman_rounded;
        } else if (kategori.toLowerCase().contains('lansia')) {
          pinColor = AppColors.limeStart;
          pinIcon = Icons.elderly_rounded;
        }

        dbMarkers.add({
          'nama': (row['nama'] ?? 'Pasien').toString(),
          'kategori': kategori,
          'sub': '${row['umur'] ?? '-'} • ${row['alamat'] ?? 'Prembun'}',
          'point': LatLng(lat, lng),
          'color': pinColor,
          'icon': pinIcon,
        });
      }

      if (dbMarkers.isNotEmpty && mounted) {
        setState(() => _patientMarkers.addAll(dbMarkers));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final filteredMarkers = _patientMarkers.where((m) {
      if (_selectedCategory == 'Semua') return true;
      if (m['kategori'] == 'Posyandu') return true;
      return m['kategori'] == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceSubtle,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: Center(
          child: Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.outlineSubtle),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  size: 19,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Peta Sebaran Wilayah',
          style: TextStyle(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.periwinkleEnd,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Text(
              '${_patientMarkers.length - 1} Sasaran',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.onPeriwinkle,
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.outlineSubtle),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: const MapOptions(
              initialCenter: _pusatSidogede,
              initialZoom: 15.0,
              interactionOptions: InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png?v=2',
                userAgentPackageName: 'com.kaderplus.mobile',
                tileProvider: NetworkTileProvider(
                  headers: {
                    'User-Agent': 'kader_plus_mobile/1.0 (info@kaderplus.com)',
                  },
                ),
              ),
              MarkerLayer(
                markers: filteredMarkers.map((m) {
                  final bool isSelected = _selectedPatient == m;
                  final Color pinColor = m['color'] as Color;
                  return Marker(
                    point: m['point'] as LatLng,
                    width: isSelected ? 96 : 44,
                    height: isSelected ? 74 : 44,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedPatient = m),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: isSelected ? 46 : 40,
                            height: isSelected ? 46 : 40,
                            decoration: BoxDecoration(
                              color: pinColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.surface,
                                width: 2.2,
                              ),
                              boxShadow: AppColors.softShadow,
                            ),
                            child: Icon(
                              m['icon'] as IconData,
                              color: AppColors.onSurface,
                              size: isSelected ? 22 : 18,
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Text(
                                (m['nama'] as String).split(' ').first,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          // Floating Category Filter Pills
          Positioned(
            top: 14,
            left: 16,
            right: 16,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    ['Semua', 'Balita', 'Ibu Hamil', 'Lansia'].map((cat) {
                  final isSel = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategory = cat),
                      borderRadius: BorderRadius.circular(9999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(9999),
                          border: Border.all(
                            color: isSel
                                ? AppColors.primary
                                : AppColors.outlineSubtle,
                          ),
                          boxShadow: AppColors.softShadow,
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSel
                                ? AppColors.onPrimary
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Floating White Patient Preview Card
          if (_selectedPatient != null)
            Positioned(
              bottom: 20,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.outlineSubtle),
                  boxShadow: AppColors.softShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: (_selectedPatient!['color'] as Color)
                            .withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _selectedPatient!['icon'] as IconData,
                        color: AppColors.onSurface,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${_selectedPatient!['nama']} • ${_selectedPatient!['kategori']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _selectedPatient!['sub'] as String,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.onSurfaceMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_selectedPatient!['kategori'] != 'Posyandu')
                      ElevatedButton(
                        onPressed: () {
                          final sub = _selectedPatient!['sub'] as String;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DataAnakScreen(
                                isDariScan: false,
                                nama: _selectedPatient!['nama'] as String,
                                kategori:
                                    _selectedPatient!['kategori'] as String,
                                umur: sub.split('•').first.trim(),
                                alamat: sub.contains('•')
                                    ? sub.split('•').last.trim()
                                    : 'Wilayah Prembun',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          elevation: 0,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Buka Profil',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.onSurfaceMuted,
                        ),
                        onPressed: () =>
                            setState(() => _selectedPatient = null),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
