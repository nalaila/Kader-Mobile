import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../patients/pages/data_anak_screen.dart';
import '../state/risk_alert_notifier.dart';

class RekapScreen extends StatefulWidget {
  final bool showRiskSheetInitially;

  const RekapScreen({
    super.key,
    this.showRiskSheetInitially = false,
  });

  @override
  State<RekapScreen> createState() => _RekapScreenState();
}

class _RekapScreenState extends State<RekapScreen> {
  String _selectedCategory = 'Semua';
  String _selectedMonth = 'Oktober 2026';
  bool _isLineChart = true;
  bool _showAllAttendance = false;

  final List<String> _months = [
    'Oktober 2026',
    'September 2026',
    'Agustus 2026',
  ];

  final List<Map<String, dynamic>> _rekapHariIni = [
    {
      'nama': 'Arka Pratama',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '9 Bulan',
      'sub': 'Ibu Ningsih',
      'detail': 'BB: 10.2 kg (+300g) • TB: 82 cm • LK: 46 cm',
      'status': 'BB Naik (N)',
      'isNormal': true,
      'jam': '08:45 WIB',
    },
    {
      'nama': 'Ny. Siti Rahma',
      'kategori': 'Ibu Hamil',
      'gender': 'P',
      'umur': '28 Tahun',
      'sub': 'Hamil 24 Mgg • Bpk. Ridwan',
      'detail': 'TD: 115/75 mmHg • BB: 58 kg • LiLA: 24.5 cm',
      'status': 'ANC Normal',
      'isNormal': true,
      'jam': '08:30 WIB',
    },
    {
      'nama': 'Bpk. Supardi',
      'kategori': 'Lansia',
      'gender': 'L',
      'umur': '65 Tahun',
      'sub': 'RT 03 / RW 02',
      'detail': 'TD: 125/80 mmHg • GDS: 110 mg • BB: 62 kg',
      'status': 'PTM Terkontrol',
      'isNormal': true,
      'jam': '08:15 WIB',
    },
    {
      'nama': 'Aisyah Putri',
      'kategori': 'Balita',
      'gender': 'P',
      'umur': '14 Bulan',
      'sub': 'Ibu Dewi',
      'detail': 'BB: 9.1 kg (+200g) • TB: 78.5 cm • LK: 45 cm',
      'status': 'BB Naik (N)',
      'isNormal': true,
      'jam': '09:05 WIB',
    },
    {
      'nama': 'Ny. Fitri Handayani',
      'kategori': 'Ibu Hamil',
      'gender': 'P',
      'umur': '25 Tahun',
      'sub': 'Hamil 12 Mgg • Bpk. Dedi',
      'detail': 'TD: 120/80 mmHg • LiLA: 23.0 cm (Perlu PMT)',
      'status': 'Bumil KEK',
      'isNormal': false,
      'risiko':
          'LiLA < 23.5 cm (Kurang Energi Kronis). Perlu biskuit PMT pemulihan & edukasi gizi.',
      'jam': '09:20 WIB',
    },
    {
      'nama': 'Kenzie Alfarezel',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '4 Bulan',
      'sub': 'Ibu Maya',
      'detail': 'BB: 6.5 kg • TB: 63 cm • LK: 41 cm',
      'status': 'Tumbuh Normal',
      'isNormal': true,
      'jam': '09:35 WIB',
    },
    {
      'nama': 'Ibu Sumarni',
      'kategori': 'Lansia',
      'gender': 'P',
      'umur': '62 Tahun',
      'sub': 'RT 01 / RW 02',
      'detail': 'TD: 135/85 mmHg • GDS: 125 mg • BB: 58 kg',
      'status': 'Tensi Normal',
      'isNormal': true,
      'jam': '09:50 WIB',
    },
    {
      'nama': 'Rafi Pratama',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '11 Bulan',
      'sub': 'Ibu Endah',
      'detail': 'BB: 7.8 kg (-100g) • TB: 71 cm • LK: 43 cm',
      'status': 'BB Tidak Naik (2T)',
      'isNormal': false,
      'risiko':
          'Kenaikan BB tidak adekuat 2x berturut-turut (2T). Perlu konseling gizi & PMT lokal.',
      'jam': '10:05 WIB',
    },
    {
      'nama': 'Bpk. Harun Al-Rasyid',
      'kategori': 'Lansia',
      'gender': 'L',
      'umur': '71 Tahun',
      'sub': 'RT 05 / RW 02',
      'detail': 'TD: 160/95 mmHg • GDS: 210 mg/dL',
      'status': 'Hipertensi & GDS Tinggi',
      'isNormal': false,
      'risiko':
          'Tekanan darah & gula darah melebihi batas rujukan aman. Rujuk pemeriksaan ke Puskesmas.',
      'jam': '10:20 WIB',
    },
  ];

  @override
  void initState() {
    super.initState();
    _syncRiskBadge();
    if (widget.showRiskSheetInitially) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showRisikoSheet();
      });
    }
  }

  void _syncRiskBadge() {
    final activeRisk = _rekapHariIni
        .where((p) => p['isNormal'] == false && p['isHandled'] != true)
        .length;
    activeRiskCountNotifier.value = activeRisk;
  }

  IconData _getCategoryIcon(String kategori, String gender) {
    if (kategori == 'Balita') return Icons.child_care_rounded;
    if (kategori == 'Ibu Hamil') return Icons.pregnant_woman_rounded;
    return gender == 'L' ? Icons.elderly_rounded : Icons.elderly_woman_rounded;
  }

  Color _getCategoryBgColor(String kategori) {
    if (kategori == 'Balita') return AppColors.blushPinkSoft;
    if (kategori == 'Ibu Hamil') return AppColors.periwinkleEnd;
    return AppColors.limeEnd;
  }

  @override
  Widget build(BuildContext context) {
    final riskPatients =
        _rekapHariIni.where((p) => p['isNormal'] == false).toList();
    final displayedList = (_showAllAttendance ? _rekapHariIni : riskPatients)
        .where((p) =>
            _selectedCategory == 'Semua' || p['kategori'] == _selectedCategory)
        .toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.blushHeaderGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                        child: Column(
                          children: [
                            _buildTopBar(context),
                            const SizedBox(height: 16),
                            _buildMonthAndChartControls(),
                            const SizedBox(height: 14),
                            _buildHeroChart(),
                            const SizedBox(height: 16),
                            _buildProgressCard(),
                          ],
                        ),
                      ),
                      // Bottom Floating White Sheet
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight * 0.42,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                          boxShadow: AppColors.softShadow,
                        ),
                        padding: EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          MediaQuery.of(context).padding.bottom + 28,
                        ),
                        child: Column(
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
                                  child: Text(
                                    _showAllAttendance
                                        ? 'Semua Kehadiran (${displayedList.length})'
                                        : 'Terindikasi Risiko (${riskPatients.length})',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.onSurface,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: _showRisikoSheet,
                                  borderRadius: BorderRadius.circular(9999),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.blushPinkSoft,
                                      borderRadius: BorderRadius.circular(9999),
                                    ),
                                    child: const Text(
                                      'Indikasi Risiko',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.onBlush,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildCategoryChips(),
                            const SizedBox(height: 16),
                            if (displayedList.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 28),
                                child: Center(
                                  child: Text(
                                    'Tidak ada data sasaran $_selectedCategory',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.onSurfaceMuted,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...displayedList.map(
                                (p) => _buildPatientRowCard(p),
                              ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    _showAllAttendance = !_showAllAttendance;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.onSurface,
                                  side: const BorderSide(
                                    color: AppColors.outline,
                                  ),
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(
                                  _showAllAttendance
                                      ? 'Tampilkan Sasaran Risiko Saja'
                                      : 'Lihat Semua Kehadiran (${_rekapHariIni.length} Sasaran)',
                                  style: const TextStyle(
                                    fontSize: 13,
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
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildCircleIconButton(
          icon: Icons.arrow_back_rounded,
          onTap: () => Navigator.pop(context),
        ),
        const Flexible(
          child: Text(
            'Rekap Posyandu',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.onBlush,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _buildCircleIconButton(
          icon: Icons.more_vert_rounded,
          onTap: _showRisikoSheet,
        ),
      ],
    );
  }

  Widget _buildCircleIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.outlineSubtle),
          ),
          child: Icon(icon, size: 19, color: AppColors.onSurface),
        ),
      ),
    );
  }

  Widget _buildMonthAndChartControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: PopupMenuButton<String>(
            onSelected: (val) => setState(() => _selectedMonth = val),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            itemBuilder: (_) => _months
                .map((m) => PopupMenuItem(value: m, child: Text(m)))
                .toList(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _selectedMonth,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onBlush,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.expand_more_rounded,
                    size: 18,
                    color: AppColors.onBlush,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            children: [
              _buildChartToggleBtn(
                icon: Icons.show_chart_rounded,
                active: _isLineChart,
                onTap: () => setState(() => _isLineChart = true),
              ),
              const SizedBox(width: 4),
              _buildChartToggleBtn(
                icon: Icons.bar_chart_rounded,
                active: !_isLineChart,
                onTap: () => setState(() => _isLineChart = false),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChartToggleBtn({
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 17,
          color: active
              ? AppColors.onSurface
              : AppColors.onBlush.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  Widget _buildHeroChart() {
    const months = ['Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt'];
    const values = [30.0, 36.0, 33.0, 39.0, 42.0, 38.0];
    final peakText = _selectedMonth == 'Oktober 2026'
        ? '42 Hadir'
        : (_selectedMonth == 'September 2026' ? '39 Hadir' : '36 Hadir');

    return Column(
      children: [
        SizedBox(
          height: 132,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _isLineChart
                      ? const _AttendanceWavePainter(values: values)
                      : const _AttendanceBarPainter(values: values),
                ),
              ),
              Positioned(
                top: 44,
                right: 36,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: AppColors.outlineSubtle),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Text(
                    peakText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(months.length, (i) {
            final bool highlight = i >= 4;
            return Expanded(
              child: Text(
                months[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
                  color: highlight
                      ? AppColors.onBlush
                      : AppColors.onBlush.withValues(alpha: 0.68),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 48,
            height: 48,
            child: CustomPaint(
              painter: _CircularRingPainter(progress: 0.84),
              child: Center(
                child: Text(
                  '84%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Target Kehadiran',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '42 dari 50 Sasaran • Semua Usia (ILP)',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              setState(() => _showAllAttendance = !_showAllAttendance);
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.blushPinkSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.onBlush,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    const categories = ['Semua', 'Balita', 'Ibu Hamil', 'Lansia'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((cat) {
          final isSel = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedCategory = cat),
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSel ? AppColors.primary : AppColors.surfaceInput,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  cat,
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
    );
  }

  Widget _buildPatientRowCard(Map<String, dynamic> p) {
    final String name = p['nama'] as String;
    final String kategori = p['kategori'] as String;
    final String gender = p['gender'] as String;
    final String umur = p['umur'] as String;
    final String sub = p['sub'] as String;
    final String status = p['status'] as String;
    final bool isNormal = p['isNormal'] == true;
    final bool isHandled = p['isHandled'] == true;

    final Color badgeBg = isNormal
        ? AppColors.successContainer
        : (isHandled
            ? AppColors.periwinkleEnd
            : (kategori == 'Balita'
                ? AppColors.warningContainer
                : AppColors.errorContainer));
    final Color badgeFg = isNormal
        ? AppColors.onSuccessContainer
        : (isHandled
            ? AppColors.onPeriwinkle
            : (kategori == 'Balita'
                ? AppColors.onWarningContainer
                : AppColors.onErrorContainer));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DataAnakScreen(
                isDariScan: false,
                nama: name,
                gender: gender,
                umur: umur,
                namaIbu: sub,
                kategori: kategori,
                isPasienBaru: false,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outlineSubtle),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getCategoryBgColor(kategori),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getCategoryIcon(kategori, gender),
                  size: 19,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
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
                      '$kategori • $umur',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 118),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    isHandled ? 'Dipantau' : status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: badgeFg,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // === MODAL SHEET: SASARAN TERINDIKASI RISIKO & TINDAK LANJUT ===
  void _showRisikoSheet() {
    String selectedSheetCategory = 'Semua';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final allRisk =
                _rekapHariIni.where((p) => p['isNormal'] == false).toList();
            final balitaRisk =
                allRisk.where((p) => p['kategori'] == 'Balita').length;
            final bumilRisk =
                allRisk.where((p) => p['kategori'] == 'Ibu Hamil').length;
            final lansiaRisk =
                allRisk.where((p) => p['kategori'] == 'Lansia').length;
            final unhandledCount =
                allRisk.where((p) => p['isHandled'] != true).length;

            final displayedRisk = selectedSheetCategory == 'Semua'
                ? allRisk
                : allRisk
                    .where((p) => p['kategori'] == selectedSheetCategory)
                    .toList();

            final categories = [
              {'key': 'Semua', 'label': 'Semua (${allRisk.length})'},
              {'key': 'Balita', 'label': 'Balita ($balitaRisk)'},
              {'key': 'Ibu Hamil', 'label': 'Ibu Hamil ($bumilRisk)'},
              {'key': 'Lansia', 'label': 'Lansia ($lansiaRisk)'},
            ];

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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sasaran Terindikasi Risiko',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              unhandledCount == 0
                                  ? 'Semua ${allRisk.length} sasaran dalam pemantauan'
                                  : '$unhandledCount butuh tindak lanjut',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildCircleIconButton(
                        icon: Icons.close_rounded,
                        onTap: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.map((cat) {
                        final isSel = selectedSheetCategory == cat['key'];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setSheetState(
                              () =>
                                  selectedSheetCategory = cat['key'] as String,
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
                                cat['label'] as String,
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
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.55,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: displayedRisk.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final p = displayedRisk[index];
                        return _buildRiskModalCard(p, setSheetState);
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

  Widget _buildRiskModalCard(
    Map<String, dynamic> p,
    StateSetter setSheetState,
  ) {
    final String name = p['nama'] as String;
    final String kategori = p['kategori'] as String;
    final String gender = p['gender'] as String;
    final String umur = p['umur'] as String;
    final String sub = p['sub'] as String;
    final String detail = p['detail'] as String;
    final String status = p['status'] as String;
    final String risiko = p['risiko']?.toString() ??
        'Perlu pemantauan kesehatan dan tindak lanjut kader.';
    final bool isHandled = p['isHandled'] == true;
    final String? tindakan = p['tindakan'] as String?;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isHandled ? AppColors.surfaceCard : AppColors.blushPinkSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHandled ? AppColors.outlineSubtle : AppColors.blushPink,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getCategoryBgColor(kategori),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getCategoryIcon(kategori, gender),
                  size: 19,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$kategori • $umur • $sub',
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
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isHandled
                        ? AppColors.periwinkleEnd
                        : AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    isHandled ? 'Dalam Pemantauan' : status,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isHandled
                          ? AppColors.onPeriwinkle
                          : AppColors.onErrorContainer,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isHandled ? 'Tindak lanjut: $tindakan' : risiko,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.onSurfaceMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DataAnakScreen(
                          isDariScan: false,
                          nama: name,
                          gender: gender,
                          umur: umur,
                          namaIbu: sub,
                          kategori: kategori,
                          isPasienBaru: false,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.onSurface,
                    side: const BorderSide(color: AppColors.outline),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: const Text(
                    'Buka Profil',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: isHandled
                      ? null
                      : () => _showCatatTindakLanjutDialog(p, setSheetState),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text(
                    isHandled ? 'Sudah Ditindak' : 'Tindak Lanjut',
                    style: const TextStyle(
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
    );
  }

  void _showCatatTindakLanjutDialog(
    Map<String, dynamic> patient,
    StateSetter setSheetState,
  ) {
    String selectedAction = 'Pemberian PMT & Edukasi Gizi';
    final noteController = TextEditingController();
    final options = [
      'Pemberian PMT & Edukasi Gizi',
      'Rujukan ke Puskesmas / Bidan',
      'Jadwalkan Kunjungan Rumah',
    ];

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                'Tindak Lanjut: ${patient['nama']}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...options.map((opt) {
                      final isSel = selectedAction == opt;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () =>
                              setDialogState(() => selectedAction = opt),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? AppColors.blushPinkSoft
                                  : AppColors.surfaceInput,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSel
                                    ? AppColors.blushPinkDeep
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSel
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    opt,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Catatan tambahan (opsional)...',
                        filled: true,
                        fillColor: AppColors.surfaceInput,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      patient['isHandled'] = true;
                      patient['tindakan'] = selectedAction;
                      patient['catatanTindakLanjut'] =
                          noteController.text.trim();
                    });
                    _syncRiskBadge();
                    setSheetState(() {});
                    Navigator.pop(dialogCtx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Tindak lanjut untuk ${patient['nama']} berhasil dicatat.',
                        ),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _AttendanceWavePainter extends CustomPainter {
  final List<double> values;

  const _AttendanceWavePainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final double maxVal = values.reduce(math.max);
    final double minVal = values.reduce(math.min) - 6;
    final double range = math.max(1, maxVal - minVal);

    final List<Offset> points = List.generate(values.length, (i) {
      final double x = (i / (values.length - 1)) * (size.width - 20) + 10;
      final double norm = (values[i] - minVal) / range;
      final double y = size.height - 16 - (norm * (size.height - 40));
      return Offset(x, y);
    });

    final Path linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final Path fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final Paint strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, strokePaint);

    // Peak marker dot
    final peakPoint = points[4];
    canvas.drawCircle(peakPoint, 6, Paint()..color = Colors.white);
    canvas.drawCircle(
      peakPoint,
      6,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _AttendanceWavePainter oldDelegate) => false;
}

class _AttendanceBarPainter extends CustomPainter {
  final List<double> values;

  const _AttendanceBarPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    final double maxVal = values.reduce(math.max);
    final double slotWidth = size.width / values.length;
    final double barWidth = math.min(24, slotWidth * 0.48);

    for (int i = 0; i < values.length; i++) {
      final double h = (values[i] / maxVal) * (size.height - 28);
      final double left = (i * slotWidth) + (slotWidth - barWidth) / 2;
      final double top = size.height - 8 - h;
      final RRect rRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, h),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        rRect,
        Paint()
          ..color = i == 4
              ? Colors.white
              : Colors.white.withValues(alpha: 0.52),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AttendanceBarPainter oldDelegate) => false;
}

class _CircularRingPainter extends CustomPainter {
  final double progress;

  const _CircularRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width - 6) / 2;

    final trackPaint = Paint()
      ..color = AppColors.outlineSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;

    final fillPaint = Paint()
      ..color = AppColors.blushPinkDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
