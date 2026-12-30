import 'package:flutter/material.dart';
import '../../../core/database/database_helper.dart';
import '../../../data/services/sync_service.dart';
import '../../../shared/custom_bottom_nav.dart';
import '../../../theme/app_colors.dart';
import '../../patients/pages/catat_pasien_baru_screen.dart';
import '../../patients/pages/data_anak_screen.dart';
import '../../patients/pages/pasien_screen.dart';
import '../../qr/pages/scan_qr_screen.dart';
import '../../widgets/satu_sehat_search_sheet.dart';
import '../state/risk_alert_notifier.dart';
import 'peta_sebaran_screen.dart';
import 'rekap_screen.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _pendingCount = 0;
  List<dynamic> _unsyncedPasien = [];
  List<dynamic> _unsyncedPemeriksaan = [];

  int _balitaCount = 0;
  int _bumilCount = 0;
  int _lansiaCount = 0;
  int _hadirHariIni = 0;
  int _targetHariIni = 0;
  List<Map<String, dynamic>> _recentPatients = [];

  DateTime _parseDate(dynamic val) {
    if (val is DateTime) return val;
    if (val is String && val.isNotEmpty) {
      final parsed = DateTime.tryParse(val);
      if (parsed != null) return parsed;
    }
    return DateTime(2026, 1, 1);
  }

  Map<String, dynamic> _mapPatientToRecentItem(Map<dynamic, dynamic> row) {
    final String kategori = row['kategori']?.toString() ?? 'Balita';
    final String umur = row['umur']?.toString() ?? 'Baru Datang';
    final String detail = row['detail']?.toString().trim() ?? '';
    final String status = row['status']?.toString() ?? 'Menunggu';

    IconData icon = Icons.child_care_rounded;
    Color iconBg = AppColors.blushPinkSoft;
    if (kategori == 'Ibu Hamil') {
      icon = Icons.pregnant_woman_rounded;
      iconBg = AppColors.periwinkleEnd;
    } else if (kategori == 'Lansia') {
      icon = Icons.elderly_rounded;
      iconBg = AppColors.limeEnd;
    }

    final String shortKategori = kategori == 'Ibu Hamil' ? 'Hamil' : kategori;
    final String shortDetail =
        detail.isNotEmpty ? detail.split('•').first.trim() : status;

    return {
      'id': row['id'] is int ? row['id'] as int : null,
      'nik': row['nik']?.toString(),
      'nama': row['nama']?.toString() ?? 'Pasien Posyandu',
      'kategori': kategori,
      'gender': row['gender']?.toString() ?? 'L',
      'umur': umur,
      'namaIbu': row['sub']?.toString() ?? 'Keluarga',
      'alamat': row['alamat']?.toString() ?? 'Posyandu Kenanga',
      'subtitle': '$shortKategori • $umur',
      'metric': shortDetail,
      'icon': icon,
      'iconBg': iconBg,
      'isPasienBaru': (status == 'Menunggu' ||
          umur == 'Baru Datang' ||
          detail.isEmpty),
    };
  }

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final pasienUnsynced =
          await DatabaseHelper.instance.getUnsyncedData('pasien');
      final pemeriksaanUnsynced =
          await DatabaseHelper.instance.getUnsyncedData('pemeriksaan');
      final allPasien = await DatabaseHelper.instance.getAllPasien();

      if (!mounted) return;
      setState(() {
        _unsyncedPasien = pasienUnsynced;
        _unsyncedPemeriksaan = pemeriksaanUnsynced;
        _pendingCount = pasienUnsynced.length + pemeriksaanUnsynced.length;

        if (allPasien.isNotEmpty) {
          _balitaCount =
              allPasien.where((p) => p['kategori'] == 'Balita').length;
          _bumilCount =
              allPasien.where((p) => p['kategori'] == 'Ibu Hamil').length;
          _lansiaCount =
              allPasien.where((p) => p['kategori'] == 'Lansia').length;

          final todayPatients = allPasien
              .where((p) => p['is_hari_ini'] == 1 || p['is_hari_ini'] == null)
              .toList();
          _targetHariIni = todayPatients.length;
          _hadirHariIni =
              todayPatients.where((p) => p['status'] == 'Selesai').length;

          final sorted = List<Map<dynamic, dynamic>>.from(
            allPasien.whereType<Map>(),
          )..sort((a, b) {
              final dateCmp = _parseDate(b['created_at'])
                  .compareTo(_parseDate(a['created_at']));
              if (dateCmp != 0) return dateCmp;
              final idA = a['id'] is int ? a['id'] as int : 0;
              final idB = b['id'] is int ? b['id'] as int : 0;
              return idB.compareTo(idA);
            });
          _recentPatients =
              sorted.take(5).map(_mapPatientToRecentItem).toList();
        }
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final int totalSasaran = _balitaCount + _bumilCount + _lansiaCount;
    final int persenTarget = _targetHariIni == 0
        ? 0
        : ((_hadirHariIni / _targetHariIni) * 100).round().clamp(0, 100);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildTopBar(context),
              const SizedBox(height: 22),
              _buildGreeting(),
              const SizedBox(height: 18),
              _buildSearchTrigger(context),
              const SizedBox(height: 24),
              _buildRingkasanSection(context, persenTarget),
              const SizedBox(height: 20),
              _buildSasaranIlpSection(context, totalSasaran),
              const SizedBox(height: 20),
              _buildQuickUtilities(context),
              const SizedBox(height: 24),
              _buildPemeriksaanTerbaru(context),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 0),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final bool isSynced = _pendingCount == 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Image.asset(
                'assets/images/logo_kader.png',
                width: 52,
                height: 52,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Posyandu Kenanga',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'RW 02 • ILP Aktif',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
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
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Sync Status Pill
            InkWell(
              onTap: () async {
                await _loadDashboardData();
                if (!context.mounted) return;
                _showPendingSyncDialog(context);
              },
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: isSynced
                      ? AppColors.successContainer
                      : AppColors.errorContainer,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isSynced ? AppColors.success : AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isSynced ? 'Tersinkron' : '$_pendingCount Pending',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSynced
                            ? AppColors.onSuccessContainer
                            : AppColors.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Notification Bell
            Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _showNotifikasiSheet(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.outlineSubtle),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.onSurface,
                        size: 20,
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable: activeRiskCountNotifier,
                        builder: (context, riskCount, _) {
                          if (riskCount <= 0) return const SizedBox.shrink();
                          return Positioned(
                            top: 8,
                            right: 9,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppColors.blushPinkDeep,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Text(
            'Selamat Pagi,\nKader Maya',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
        ),
        SizedBox(width: 8),
        Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: Icon(
            Icons.waving_hand_rounded,
            color: AppColors.blushPinkDeep,
            size: 26,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchTrigger(BuildContext context) {
    return InkWell(
      onTap: () => SatuSehatSearchSheet.show(context),
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.search_rounded,
              color: AppColors.onSurfaceMuted,
              size: 20,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Cari pasien atau NIK...',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.onSurfaceMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRingkasanSection(BuildContext context, int persenTarget) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Ringkasan Hari Ini',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                  letterSpacing: -0.1,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RekapScreen()),
                );
              },
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: AppColors.outlineSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 12,
                      color: AppColors.onSurfaceMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _formatTanggalHariIni(),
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
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Card: Periwinkle Blue (Hadir Hari Ini)
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RekapScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.periwinkleGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.group_rounded,
                                color: AppColors.onPeriwinkle,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.surface.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  '$persenTarget% Target',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onPeriwinkle,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$_hadirHariIni / $_targetHariIni',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onPeriwinkle,
                                letterSpacing: -0.25,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Hadir Hari Ini',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onPeriwinkle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Right Card: Blush Pink (Indikasi Risiko)
              Expanded(
                child: InkWell(
                  onTap: () => _showIndikasiRisikoSheet(context),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.blushGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.monitor_heart_rounded,
                                color: AppColors.onBlush,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.surface.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: const Text(
                                  'Tindak Lanjut',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onBlush,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ValueListenableBuilder<int>(
                          valueListenable: activeRiskCountNotifier,
                          builder: (context, riskCount, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$riskCount',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onBlush,
                                    letterSpacing: -0.25,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Indikasi Risiko',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.onBlush,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSasaranIlpSection(BuildContext context, int totalSasaran) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Sasaran ILP',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '$totalSasaran Terdaftar',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildCategoryPill(
              context: context,
              label: 'Balita',
              count: _balitaCount,
              target: 35,
              icon: Icons.child_care_rounded,
              bgColor: AppColors.blushPinkSoft,
              borderColor: AppColors.blushPink,
              progressColor: AppColors.onBlush,
            ),
            const SizedBox(width: 8),
            _buildCategoryPill(
              context: context,
              label: 'Bumil',
              count: _bumilCount,
              target: 15,
              icon: Icons.pregnant_woman_rounded,
              bgColor: AppColors.periwinkleEnd,
              borderColor: AppColors.periwinkleStart,
              progressColor: AppColors.onPeriwinkle,
            ),
            const SizedBox(width: 8),
            _buildCategoryPill(
              context: context,
              label: 'Lansia',
              count: _lansiaCount,
              target: 25,
              icon: Icons.elderly_rounded,
              bgColor: AppColors.limeEnd,
              borderColor: AppColors.limeStart,
              progressColor: AppColors.onLime,
            ),
          ],
        ),
      ],
    );
  }

  String _formatTanggalHariIni() {
    final now = DateTime.now();
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${hari[now.weekday - 1]}, ${now.day} ${bulan[now.month - 1]}';
  }

  Widget _buildCategoryPill({
    required BuildContext context,
    required String label,
    required int count,
    required int target,
    required IconData icon,
    required Color bgColor,
    required Color borderColor,
    required Color progressColor,
  }) {
    final double progress = (target > 0 ? count / target : 0.0).clamp(0.0, 1.0);
    return Expanded(
      child: InkWell(
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const PasienScreen()),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: AppColors.onSurface),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$count/$target',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(9999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: Colors.white.withValues(alpha: 0.7),
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickUtilities(BuildContext context) {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildUtilityCard(
                  icon: Icons.qr_code_scanner_rounded,
                  iconBg: AppColors.blushPinkSoft,
                  label: 'Scan QR KMS',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ScanQRScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildUtilityCard(
                  icon: Icons.person_add_alt_1_rounded,
                  iconBg: AppColors.periwinkleEnd,
                  label: 'Daftar Tamu Baru',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const CatatScreen(initialTab: 0, isSubPage: true),
                      ),
                    ).then((_) => _loadDashboardData());
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Mini Preview Strip: Jadwal Posyandu Hari Ini
        InkWell(
          onTap: () => _showJadwalPosyanduSheet(context),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.blushPinkSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.blushPink),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.event_note_rounded,
                    size: 18,
                    color: AppColors.onBlush,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jadwal Posyandu Hari Ini',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '08:00 - 11:30 WIB • Balai RW 02',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.onSurfaceMuted,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Mini Preview Strip: Peta Sebaran Wilayah
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PetaSebaranScreen(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outlineSubtle),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.limeEnd,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.map_outlined,
                    size: 18,
                    color: AppColors.onLime,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Peta Sebaran Wilayah',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        'RW 02 • 3 Titik Pos Aktif',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.onSurfaceMuted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUtilityCard({
    required IconData icon,
    required Color iconBg,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outlineSubtle),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: AppColors.onSurface),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPemeriksaanTerbaru(BuildContext context) {
    final fallbackItems = [
      {
        'nama': 'Arka Pratama',
        'kategori': 'Balita',
        'gender': 'L',
        'umur': '9 Bulan',
        'namaIbu': 'Ibu Ningsih',
        'subtitle': 'Balita • 9 Bln',
        'metric': 'BB 10.2 kg',
        'icon': Icons.child_care_rounded,
        'iconBg': AppColors.blushPinkSoft,
      },
      {
        'nama': 'Ny. Siti Rahma',
        'kategori': 'Ibu Hamil',
        'gender': 'P',
        'umur': '28 Tahun',
        'namaIbu': 'Hamil 24 Mgg • Bpk. Ridwan',
        'subtitle': 'Hamil • 24 Mg',
        'metric': 'TD 115/75',
        'icon': Icons.pregnant_woman_rounded,
        'iconBg': AppColors.periwinkleEnd,
      },
      {
        'nama': 'Bpk. Supardi',
        'kategori': 'Lansia',
        'gender': 'L',
        'umur': '65 Tahun',
        'namaIbu': 'RT 03 / RW 02',
        'subtitle': 'Lansia • 65 Thn',
        'metric': 'TD 125/80',
        'icon': Icons.elderly_rounded,
        'iconBg': AppColors.limeEnd,
      },
      {
        'nama': 'Aisyah Putri',
        'kategori': 'Balita',
        'gender': 'P',
        'umur': '14 Bulan',
        'namaIbu': 'Ibu Dewi',
        'subtitle': 'Balita • 14 Bln',
        'metric': 'BB 9.1 kg',
        'icon': Icons.child_care_rounded,
        'iconBg': AppColors.blushPinkSoft,
      },
      {
        'nama': 'Ny. Fitri Handayani',
        'kategori': 'Ibu Hamil',
        'gender': 'P',
        'umur': '25 Tahun',
        'namaIbu': 'Hamil 12 Mgg • Bpk. Dedi',
        'subtitle': 'Hamil • 12 Mg',
        'metric': 'LiLA 23.0 cm',
        'icon': Icons.pregnant_woman_rounded,
        'iconBg': AppColors.periwinkleEnd,
      },
    ];
    final recentItems =
        _recentPatients.isNotEmpty ? _recentPatients : fallbackItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pemeriksaan Terbaru',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
            letterSpacing: -0.1,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
        ...recentItems.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildRecentExamListCard(context, item),
          ),
        ),
      ],
    );
  }

  void _showIndikasiRisikoSheet(BuildContext context) {
    final riskItems = [
      {
        'nama': 'Rafi Pratama',
        'kategori': 'Balita',
        'detail': 'BB tidak naik 2x berturut-turut (KMS T).',
        'badge': 'Tindak Lanjut',
        'icon': Icons.child_care_rounded,
        'bg': AppColors.blushPinkSoft,
      },
      {
        'nama': 'Ny. Fitri Handayani',
        'kategori': 'Ibu Hamil',
        'detail': 'LiLA 23.0 cm (< 23.5 cm), indikasi KEK.',
        'badge': 'Perlu PMT',
        'icon': Icons.pregnant_woman_rounded,
        'bg': AppColors.periwinkleEnd,
      },
      {
        'nama': 'Bpk. Harun Al-Rasyid',
        'kategori': 'Lansia',
        'detail': 'Tekanan darah 140/90 mmHg, perlu pemantauan rutin.',
        'badge': 'Pantau TD',
        'icon': Icons.elderly_rounded,
        'bg': AppColors.limeEnd,
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(ctx).padding.bottom + 24,
          ),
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
                          'Indikasi Risiko Hari Ini',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Sasaran yang perlu perhatian & tindak lanjut kader',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...riskItems.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outlineSubtle),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item['bg'] as Color,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          size: 20,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['nama'] as String,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['detail'] as String,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.blushPinkSoft,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          item['badge'] as String,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onBlush,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentExamListCard(
    BuildContext context,
    Map<String, dynamic> item,
  ) {
    return InkWell(
      onTap: () => _openPatientDetail(context, item),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outlineSubtle),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: item['iconBg'] as Color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                item['icon'] as IconData,
                size: 18,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['nama'] as String,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item['subtitle'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              item['metric'] as String,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openPatientDetail(BuildContext context, Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DataAnakScreen(
          isDariScan: false,
          id: item['id'] is int ? item['id'] as int : null,
          nik: item['nik']?.toString(),
          nama: item['nama'] as String,
          kategori: item['kategori'] as String,
          gender: item['gender'] as String,
          umur: item['umur'] as String,
          namaIbu: item['namaIbu'] as String,
          alamat: item['alamat']?.toString() ?? 'Posyandu Kenanga',
          isPasienBaru: item['isPasienBaru'] == true,
        ),
      ),
    ).then((_) => _loadDashboardData());
  }

  // === MODAL SINKRONISASI OFFLINE + ALERT SUKSES/GAGAL ===
  void _showPendingSyncDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(sheetCtx).padding.bottom + 24,
          ),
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
                    child: Text(
                      'Status Sinkronisasi Offline',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildCloseCircleButton(() => Navigator.pop(sheetCtx)),
                ],
              ),
              const SizedBox(height: 16),

              // Top Summary Banner (Blush Pink Gradient)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.blushGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.75),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _pendingCount == 0
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_sync_rounded,
                        color: AppColors.onBlush,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _pendingCount == 0
                                ? 'Semua Data Tersinkron'
                                : '$_pendingCount Data Menunggu Sinkronisasi',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onBlush,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _pendingCount == 0
                                ? 'Data lokal dan server telah cocok'
                                : 'Terkirim otomatis saat online',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.onBlush.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Pending items list
              if (_pendingCount == 0)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.successContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Semua data pasien dan pemeriksaan sudah tersimpan aman di server.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSuccessContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                ..._unsyncedPasien.take(2).map(
                      (p) => _buildPendingItemPill(
                        '${p['nama'] ?? 'Pasien Baru'} • Registrasi Baru',
                      ),
                    ),
                ..._unsyncedPemeriksaan.take(2).map(
                      (pm) => _buildPendingItemPill(
                        'Pemeriksaan #${pm['id'] ?? pm['id_pasien'] ?? 'ILP'} • Pengukuran',
                      ),
                    ),
                if (_pendingCount > 4)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(
                      '+ ${_pendingCount - 4} data lainnya menunggu antrean...',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 20),

              // Primary Deep Charcoal CTA
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(sheetCtx);
                    final result = await SyncService.instance.syncNow();
                    await _loadDashboardData();
                    if (!context.mounted) return;
                    _showSyncStatusAlert(
                      context,
                      success: result.success,
                      message: result.message,
                    );
                  },
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: const Text(
                    'Sinkronkan Sekarang',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
        );
      },
    );
  }

  void _showSyncStatusAlert(
    BuildContext context, {
    required bool success,
    required String message,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor:
            success ? AppColors.successContainer : AppColors.errorContainer,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            Icon(
              success ? Icons.check_circle_rounded : Icons.warning_rounded,
              color: success ? AppColors.success : AppColors.error,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: success
                      ? AppColors.onSuccessContainer
                      : AppColors.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingItemPill(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceInput,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.warning,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Antre',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ],
      ),
    );
  }

  // === MODAL PEMBERITAHUAN & PENGINGAT ===
  void _showNotifikasiSheet(BuildContext context) {
    final int sisaRisiko = activeRiskCountNotifier.value;
    final bool rafiSudah = sisaRisiko < 2;
    final bool fitriSudah = sisaRisiko == 0;
    String selectedFilter = 'Semua';

    final notifikasiList = [
      {
        'judul': rafiSudah
            ? 'Selesai: Rafi Pratama (Balita)'
            : 'Alert Risiko: Rafi Pratama (Balita)',
        'pesan': rafiSudah
            ? 'Tindak lanjut intervensi PMT & rujukan telah dicatat.'
            : 'Balita • BB Tidak Naik (2T) — Perlu PMT & Rujukan',
        'waktu': '15m lalu',
        'kategori': 'Risiko',
        'icon': Icons.priority_high_rounded,
        'iconBg': AppColors.surface,
        'iconColor': rafiSudah ? AppColors.success : AppColors.error,
        'isUrgent': !rafiSudah,
        'isRiskItem': true,
      },
      {
        'judul': fitriSudah
            ? 'Selesai: Ny. Fitri Handayani'
            : 'Alert Risiko: Ny. Fitri Handayani',
        'pesan': fitriSudah
            ? 'Pendampingan konseling gizi KEK sudah ditindaklanjuti.'
            : 'LiLA 22.0 cm indikasi KEK — Perlu tindak lanjut',
        'waktu': '40m lalu',
        'kategori': 'Risiko',
        'icon': Icons.monitor_heart_rounded,
        'iconBg': AppColors.surface,
        'iconColor': fitriSudah ? AppColors.success : AppColors.error,
        'isUrgent': !fitriSudah,
        'isRiskItem': true,
      },
      {
        'judul': 'Jadwal Posyandu Kenanga Aktif',
        'pesan': '42 dari 50 sasaran hadir hari ini di Balai RW 02.',
        'waktu': '1j lalu',
        'kategori': 'Jadwal',
        'icon': Icons.event_available_rounded,
        'iconBg': AppColors.periwinkleEnd,
        'iconColor': AppColors.onPeriwinkle,
        'isUrgent': false,
        'isRiskItem': false,
      },
      {
        'judul': 'Logistik PMT & Vitamin A',
        'pesan': 'Paket PMT & Vitamin A siap dibagikan di Meja 4.',
        'waktu': '2j lalu',
        'kategori': 'Logistik',
        'icon': Icons.inventory_2_outlined,
        'iconBg': AppColors.limeEnd,
        'iconColor': AppColors.onLime,
        'isUrgent': false,
        'isRiskItem': false,
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final filteredNotifs = selectedFilter == 'Semua'
                ? notifikasiList
                : notifikasiList
                    .where((n) => n['kategori'] == selectedFilter)
                    .toList();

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
                        child: Text(
                          'Pemberitahuan & Pengingat',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildCloseCircleButton(() => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children:
                          ['Semua', 'Risiko', 'Jadwal', 'Logistik'].map((tab) {
                        final isSel = selectedFilter == tab;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () =>
                                setSheetState(() => selectedFilter = tab),
                            borderRadius: BorderRadius.circular(9999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSel
                                    ? AppColors.primary
                                    : AppColors.surfaceInput,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Text(
                                tab,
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
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.56,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: filteredNotifs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final notif = filteredNotifs[index];
                        final bool isUrgent = notif['isUrgent'] == true;
                        return InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () {
                            Navigator.pop(ctx);
                            final kat = notif['kategori'] as String;
                            if (notif['isRiskItem'] == true) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RekapScreen(
                                    showRiskSheetInitially: true,
                                  ),
                                ),
                              );
                            } else if (kat == 'Jadwal') {
                              _showJadwalPosyanduSheet(context);
                            } else {
                              _showSyncStatusAlert(
                                context,
                                success: true,
                                message: notif['pesan'] as String,
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isUrgent
                                  ? AppColors.blushPinkSoft
                                  : AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isUrgent
                                    ? AppColors.blushPink
                                    : AppColors.outlineSubtle,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: notif['iconBg'] as Color,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    notif['icon'] as IconData,
                                    size: 20,
                                    color: notif['iconColor'] as Color,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              notif['judul'] as String,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.onSurface,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            notif['waktu'] as String,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.onSurfaceMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notif['pesan'] as String,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.onSurfaceMuted,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showJadwalPosyanduSheet(BuildContext context) {
    final jadwalItems = [
      {
        'tag': 'HARI INI • SEDANG BERJALAN',
        'tagBg': AppColors.limeEnd,
        'title': 'Posyandu Kenanga - Layanan Utama ILP',
        'lokasi': 'Balai RW 02, Posyandu Kenanga',
        'jam': '08:00 - 11:30 WIB',
        'layanan': 'Timbang Balita, ANC Ibu Hamil & Cek Lansia',
      },
      {
        'tag': 'BESOK • KAMIS',
        'tagBg': AppColors.blushPinkSoft,
        'title': 'Sweeping Imunisasi & PMT Pemulihan',
        'lokasi': 'Balai RW 02, Posyandu Kenanga',
        'jam': '08:30 - 11:30 WIB',
        'layanan': 'Imunisasi tertunda & pembagian kudapan lokal',
      },
      {
        'tag': 'JUMAT',
        'tagBg': AppColors.periwinkleEnd,
        'title': 'Skrining PTM & Senam Lansia',
        'lokasi': 'Halaman Posyandu Kenanga',
        'jam': '07:30 - 10:00 WIB',
        'layanan': 'Senam bugar, cek tensi & gula darah lansia',
      },
    ];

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
                    child: Text(
                      'Jadwal Kegiatan Posyandu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _buildCloseCircleButton(() => Navigator.pop(ctx)),
                ],
              ),
              const SizedBox(height: 16),
              ...jadwalItems.map(
                (item) => Container(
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: item['tagBg'] as Color,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          item['tag'] as String,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['title'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item['lokasi']} • ${item['jam']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['layanan'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCloseCircleButton(VoidCallback onTap) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.outlineSubtle),
          ),
          child: const Icon(
            Icons.close_rounded,
            size: 18,
            color: AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}
