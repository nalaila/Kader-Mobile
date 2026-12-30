import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/database/database_helper.dart';
import '../../../theme/app_colors.dart';
import 'catat_pasien_baru_screen.dart';

class DataAnakScreen extends StatefulWidget {
  final bool isDariScan;
  final int? id;
  final String nama;
  final String umur;
  final String gender;
  final String namaIbu;
  final String alamat;
  final String golDarah;
  final String statusImunisasi;
  final String kategori;
  final String? nik;
  final String? faskesAsal;
  final bool isLintasWilayah;
  final bool isPasienBaru;

  const DataAnakScreen({
    super.key,
    required this.isDariScan,
    this.id,
    this.nama = 'Arka Pratama',
    this.umur = '9 Bulan',
    this.gender = 'L',
    this.namaIbu = 'Ibu Ningsih',
    this.alamat = 'RT 04 / RW 02, Kel. Sukamaju',
    this.golDarah = 'O Rhesus (+)',
    this.statusImunisasi = 'Lengkap',
    this.kategori = 'Balita',
    this.nik,
    this.faskesAsal,
    this.isLintasWilayah = false,
    this.isPasienBaru = false,
  });

  @override
  State<DataAnakScreen> createState() => _DataAnakScreenState();
}

class _DataAnakScreenState extends State<DataAnakScreen> {
  final _bbController = TextEditingController();
  final _tbController = TextEditingController();
  final _lkController = TextEditingController();
  final _tensiController = TextEditingController();
  final _gdsController = TextEditingController();
  final _scrollController = ScrollController();
  final _firstInputFocusNode = FocusNode();
  late bool _isPasienBaru;

  late String _currentNama;
  late String _currentGender;
  late String _currentKategori;
  late String _currentUmur;
  late String _currentNamaIbu;
  late String _currentAlamat;

  @override
  void initState() {
    super.initState();
    _currentNama =
        widget.nama.trim().isNotEmpty ? widget.nama.trim() : 'Pasien Posyandu';
    _currentGender = widget.gender;
    _currentKategori = widget.kategori;
    _currentUmur = widget.umur;
    _currentNamaIbu = widget.namaIbu;
    _currentAlamat = widget.alamat;

    // Jika belum ada pemeriksaan tersimpan (misal baru di-scan/baru masuk), anggap belum ada riwayat/grafik
    _isPasienBaru = widget.isPasienBaru ||
        widget.isDariScan ||
        widget.umur == 'Baru Datang' ||
        widget.nama.toLowerCase().contains('pasien baru') ||
        (widget.nik != null && widget.nik!.startsWith('NEW-'));
  }

  @override
  void dispose() {
    _bbController.dispose();
    _tbController.dispose();
    _lkController.dispose();
    _tensiController.dispose();
    _gdsController.dispose();
    _scrollController.dispose();
    _firstInputFocusNode.dispose();
    super.dispose();
  }

  Future<void> _kirimKeWhatsApp(String text) async {
    Clipboard.setData(ClipboardData(text: text));
    final encoded = Uri.encodeComponent(text);
    final waUri = Uri.parse('whatsapp://send?text=$encoded');
    final webUri = Uri.parse('https://api.whatsapp.com/send?text=$encoded');

    try {
      if (await canLaunchUrl(waUri)) {
        await launchUrl(waUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}

    try {
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}
  }

  Future<void> _simpanPemeriksaan() async {
    final bb = _bbController.text.trim();
    final tb = _tbController.text.trim();
    final lk = _lkController.text.trim();
    final tensi = _tensiController.text.trim();
    final gds = _gdsController.text.trim();

    String detailStr;
    if (_currentKategori == 'Ibu Hamil') {
      detailStr =
          'TD: ${tensi.isNotEmpty ? tensi : "115/75"} • LiLA: ${lk.isNotEmpty ? "$lk cm" : "24.5 cm"}';
    } else if (_currentKategori == 'Lansia') {
      detailStr =
          'TD: ${tensi.isNotEmpty ? tensi : "125/80"} • GDS: ${gds.isNotEmpty ? "$gds mg" : "110 mg"}';
    } else {
      detailStr =
          'BB: ${bb.isNotEmpty ? "$bb kg" : "10.2 kg"} • TB: ${tb.isNotEmpty ? "$tb cm" : "82 cm"}';
    }

    try {
      if (bb.isNotEmpty ||
          tb.isNotEmpty ||
          lk.isNotEmpty ||
          tensi.isNotEmpty ||
          gds.isNotEmpty) {
        await DatabaseHelper.instance.updatePasien(
          id: widget.id,
          nik: widget.nik,
          originalNama: _currentNama,
          data: {
            'status': 'Selesai',
            'detail': detailStr,
            'is_hari_ini': 1,
          },
        );
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() => _isPasienBaru = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.onSuccess, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Data pemeriksaan $_currentNama berhasil disimpan!',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
                controller: _scrollController,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Blush Pink Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildCircleHeaderButton(
                              icon: Icons.arrow_back_rounded,
                              onTap: () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _currentNama,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onBlush,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildCircleHeaderButton(
                                  icon: Icons.edit_outlined,
                                  tooltip: 'Ubah Data Pasien',
                                  onTap: () => _showEditPasienModal(context),
                                ),
                                const SizedBox(width: 8),
                                _buildCircleHeaderButton(
                                  icon: Icons.share_outlined,
                                  tooltip: 'Bagikan ke WhatsApp',
                                  onTap: () => _showShareResumeModal(context),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Overlapping White Rounded Container
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 84,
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
                            if (widget.isLintasWilayah)
                              _buildLintasWilayahBanner(),
                            if (widget.isDariScan) _buildScanSuccessBanner(),
                            _buildPatientSummaryBanner(),
                            const SizedBox(height: 22),
                            _buildGraphAndMetricsSection(),
                            const SizedBox(height: 24),
                            _buildInputDataSection(context),
                            const SizedBox(height: 16),
                            _buildDataTambahanShortcutCard(context),
                            const SizedBox(height: 24),
                            _buildHistoryList(),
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

  Widget _buildCircleHeaderButton({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
  }) {
    final btn = Material(
      color: AppColors.surface.withValues(alpha: 0.72),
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
    return tooltip != null ? Tooltip(message: tooltip, child: btn) : btn;
  }

  Widget _buildLintasWilayahBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.periwinkleEnd.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.periwinkleStart),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.hub_outlined, size: 18, color: AppColors.onPeriwinkle),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PASIEN LINTAS WILAYAH',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPeriwinkle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Faskes Asal: ${widget.faskesAsal ?? "Puskesmas / Posyandu Luar Wilayah"}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.onPeriwinkle,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'NIK: ${widget.nik ?? "Terverifikasi"}',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanSuccessBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.successContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'QR Terbaca: $_currentNama ($_currentKategori) siap dicatat.',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onSuccessContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientSummaryBanner() {
    final bool isLaki = _currentGender == 'L';
    final bool isBumil = _currentKategori == 'Ibu Hamil';
    final bool isLansia = _currentKategori == 'Lansia';
    final String genderText = isLaki ? 'Laki-laki' : 'Perempuan';
    final String statusText = _isPasienBaru
        ? 'Pemeriksaan Perdana'
        : (isBumil ? 'ANC Normal' : (isLansia ? 'PTM Terkontrol' : 'BB Naik'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.blushPinkSoft, AppColors.blushPink],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_currentKategori • $_currentUmur • $genderText',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onBlush,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Pendamping: $_currentNamaIbu',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.onBlush.withValues(alpha: 0.78),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _isPasienBaru
                      ? AppColors.warningContainer
                      : AppColors.successContainer,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _isPasienBaru
                        ? AppColors.onWarningContainer
                        : AppColors.onSuccessContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InkWell(
              onTap: () => _showEditPasienModal(context),
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceInput,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_outlined,
                        size: 14, color: AppColors.onSurface),
                    SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'Ubah Data / Gender Pasien',
                        style: TextStyle(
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
              ),
            ),
            Text(
              _currentAlamat,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGraphAndMetricsSection() {
    final bool isBumil = _currentKategori == 'Ibu Hamil';
    final bool isLansia = _currentKategori == 'Lansia';

    final String title1 = isBumil
        ? 'Tensi & LiLA'
        : (isLansia ? 'Tensi & GDS' : 'Berat & Tinggi');
    final String main1 = _isPasienBaru
        ? '-'
        : (isBumil ? '115/75' : (isLansia ? '125/80' : '10.2 kg'));
    final String sub1 = _isPasienBaru
        ? 'Belum diperiksa'
        : (isBumil ? 'LiLA 24.5 cm' : (isLansia ? 'GDS 110 mg/dL' : 'TB 82.0 cm'));

    final String title2 =
        isBumil ? 'Status ANC' : (isLansia ? 'Status PTM' : 'Status Gizi');
    final String main2 = _isPasienBaru
        ? 'Perdana'
        : (isBumil ? 'Sehat' : (isLansia ? 'Terkontrol' : 'Gizi Baik'));
    final String sub2 = _isPasienBaru
        ? 'Menunggu entri'
        : (isBumil ? 'Trimester 2' : (isLansia ? 'Rutinan' : '+0.3 kg / bln'));

    final String graphTitle = isBumil
        ? 'Grafik Gizi & LiLA Bumil'
        : (isLansia ? 'Tren Tensi & Gula Darah PTM' : 'Grafik Pertumbuhan KMS');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Grafik & Pengukuran Terbaru',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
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
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(Icons.monitor_weight_outlined,
                              size: 20, color: AppColors.onPeriwinkle),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Okt 2026',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onPeriwinkle,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title1,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.onPeriwinkle
                                  .withValues(alpha: 0.78),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            main1,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onPeriwinkle,
                            ),
                          ),
                          Text(
                            sub1,
                            style: const TextStyle(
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
              const SizedBox(width: 12),
              Expanded(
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
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(Icons.trending_up_rounded,
                              size: 20, color: AppColors.onBlush),
                          Text(
                            'KMS',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onBlush,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title2,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.onBlush.withValues(alpha: 0.78),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            main2,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onBlush,
                            ),
                          ),
                          Text(
                            sub2,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onBlush,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Growth Chart Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outlineSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      graphTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Standar KIA',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_isPasienBaru)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.auto_graph_rounded,
                        size: 28,
                        color: AppColors.onSurfaceMuted,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Grafik Belum Tersedia (Pasien Baru)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Catat pemeriksaan perdana untuk memulai kurva.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: CustomPaint(painter: MockGraphPainter()),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputDataSection(BuildContext context) {
    final bool isBumil = _currentKategori == 'Ibu Hamil';
    final bool isLansia = _currentKategori == 'Lansia';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Catat Pemeriksaan Hari Ini',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 14),
        if (isBumil) ...[
          Row(
            children: [
              Expanded(
                child: _buildMetricInput(
                  label: 'Berat Badan (kg)',
                  hint: '58.5',
                  controller: _bbController,
                  focusNode: _firstInputFocusNode,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricInput(
                  label: 'Tensi (mmHg)',
                  hint: '115/75',
                  controller: _tensiController,
                  isNumeric: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildMetricInput(
            label: 'Lingkar Lengan Atas / LiLA (cm)',
            hint: '24.5',
            controller: _lkController,
          ),
        ] else if (isLansia) ...[
          Row(
            children: [
              Expanded(
                child: _buildMetricInput(
                  label: 'Tensi (mmHg)',
                  hint: '125/80',
                  controller: _tensiController,
                  focusNode: _firstInputFocusNode,
                  isNumeric: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricInput(
                  label: 'GDS (mg/dL)',
                  hint: '110',
                  controller: _gdsController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildMetricInput(
            label: 'Berat Badan (kg)',
            hint: '62.0',
            controller: _bbController,
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: _buildMetricInput(
                  label: 'Berat Badan (kg)',
                  hint: '10.2',
                  controller: _bbController,
                  focusNode: _firstInputFocusNode,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricInput(
                  label: 'Tinggi Badan (cm)',
                  hint: '82.0',
                  controller: _tbController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildMetricInput(
            label: 'Lingkar Kepala (cm)',
            hint: '46.0',
            controller: _lkController,
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _simpanPemeriksaan,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              elevation: 0,
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Simpan Data Pemeriksaan',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    FocusNode? focusNode,
    bool isNumeric = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurface,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: isNumeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceInput),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.slateMuted,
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataTambahanShortcutCard(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CatatDataTambahanScreen(
              initialTab: 1,
              initialNamaPasien: _currentNama,
              isSubPage: true,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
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
                color: AppColors.periwinkleEnd,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.note_alt_outlined,
                size: 18,
                color: AppColors.onPeriwinkle,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pencatatan Data Tambahan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    'Vitamin A, obat cacing, imunisasi, atau skrining PTM',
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
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.onSurfaceMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    final bool isBumil = _currentKategori == 'Ibu Hamil';
    final bool isLansia = _currentKategori == 'Lansia';

    final List<Map<String, String>> visits = isBumil
        ? [
            {'bulan': 'Trimester 2 (24 Mg)', 'detail': 'BB 58 kg • TD 115/75'},
            {
              'bulan': 'Trimester 2 (20 Mg)',
              'detail': 'BB 56.5 kg • TD 110/70'
            },
          ]
        : (isLansia
            ? [
                {'bulan': 'Oktober 2026', 'detail': 'TD 125/80 • GDS 110 mg'},
                {'bulan': 'September 2026', 'detail': 'TD 130/85 • GDS 115 mg'},
              ]
            : [
                {'bulan': 'September 2026', 'detail': 'BB 9.8 kg • TB 73.2 cm'},
                {'bulan': 'Agustus 2026', 'detail': 'BB 9.4 kg • TB 71.8 cm'},
              ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Riwayat Kunjungan',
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
                _isPasienBaru ? '0 Kunjungan (Pasien Baru)' : '2 Terakhir',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isPasienBaru)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outlineSubtle),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.history_toggle_off_rounded,
                  size: 28,
                  color: AppColors.onSurfaceMuted,
                ),
                SizedBox(height: 8),
                Text(
                  'Belum Ada Riwayat Kunjungan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Silakan isi form pemeriksaan di atas untuk memulai catatan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          )
        else
          ...visits.map(
            (v) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      v['bulan']!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      v['detail']!,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton.icon(
            onPressed: () {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  260.0,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                );
              }
              _firstInputFocusNode.requestFocus();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Formulir entri pemeriksaan aktif. Silakan masukkan hasil di atas.',
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: Text(
              isBumil
                  ? 'Entri Pemeriksaan ANC (Kader)'
                  : (isLansia
                      ? 'Entri Skrining PTM (Kader)'
                      : 'Entri Penimbangan Baru (Kader)'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.onSurface,
              side: const BorderSide(color: AppColors.outline),
              shape: const StadiumBorder(),
            ),
          ),
        ),
      ],
    );
  }

  // === MODAL EDIT DATA & GENDER PASIEN ===
  void _showEditPasienModal(BuildContext context) {
    final namaCtrl = TextEditingController(text: _currentNama);
    final umurCtrl = TextEditingController(text: _currentUmur);
    final namaIbuCtrl = TextEditingController(text: _currentNamaIbu);
    final alamatCtrl = TextEditingController(text: _currentAlamat);
    String selectedGender = _currentGender;
    String selectedKategori = _currentKategori;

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
                          child: Text(
                            'Ubah Data Pasien',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: AppColors.onSurfaceMuted),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildEditField('Nama Lengkap Pasien *', namaCtrl),
                    const SizedBox(height: 12),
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
                          child: _buildGenderChoice(
                            label: 'Laki-laki (L)',
                            isSelected: selectedGender == 'L',
                            bgColor: AppColors.periwinkleEnd,
                            onTap: () =>
                                setModalState(() => selectedGender = 'L'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildGenderChoice(
                            label: 'Perempuan (P)',
                            isSelected: selectedGender == 'P',
                            bgColor: AppColors.blushPink,
                            onTap: () =>
                                setModalState(() => selectedGender = 'P'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Kategori Sasaran ILP',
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
                        children: ['Balita', 'Ibu Hamil', 'Lansia'].map((kat) {
                          final isSel = selectedKategori == kat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () =>
                                  setModalState(() => selectedKategori = kat),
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
                    const SizedBox(height: 12),
                    _buildEditField('Usia / Umur', umurCtrl),
                    const SizedBox(height: 12),
                    _buildEditField('Nama Ibu / Pendamping', namaIbuCtrl),
                    const SizedBox(height: 12),
                    _buildEditField('Alamat Domisili', alamatCtrl),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          final newNama = namaCtrl.text.trim();
                          if (newNama.isEmpty) return;

                          final newUmur = umurCtrl.text.trim().isNotEmpty
                              ? umurCtrl.text.trim()
                              : _currentUmur;
                          final newNamaIbu = namaIbuCtrl.text.trim().isNotEmpty
                              ? namaIbuCtrl.text.trim()
                              : _currentNamaIbu;
                          final newAlamat = alamatCtrl.text.trim().isNotEmpty
                              ? alamatCtrl.text.trim()
                              : _currentAlamat;

                          try {
                            await DatabaseHelper.instance.updatePasien(
                              id: widget.id,
                              nik: widget.nik,
                              originalNama: _currentNama,
                              data: {
                                'nama': newNama,
                                'gender': selectedGender,
                                'kategori': selectedKategori,
                                'umur': newUmur,
                                'sub': newNamaIbu,
                                'alamat': newAlamat,
                              },
                            );
                          } catch (_) {}

                          if (mounted) {
                            setState(() {
                              _currentNama = newNama;
                              _currentGender = selectedGender;
                              _currentKategori = selectedKategori;
                              _currentUmur = newUmur;
                              _currentNamaIbu = newNamaIbu;
                              _currentAlamat = newAlamat;
                            });
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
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

  Widget _buildEditField(String label, TextEditingController ctrl) {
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
          controller: ctrl,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceInput,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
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

  Widget _buildGenderChoice({
    required String label,
    required bool isSelected,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? bgColor : AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1.4,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: AppColors.onSurface,
          ),
        ),
      ),
    );
  }

  // === MODAL SHARE HASIL PEMERIKSAAN (STITCH 11) ===
  void _showShareResumeModal(BuildContext context) {
    final String jenisKelamin =
        _currentGender == 'L' ? 'Laki-laki' : 'Perempuan';
    final String bb = _bbController.text.trim().isNotEmpty
        ? '${_bbController.text.trim()} kg'
        : '10.2 kg';
    final String tb = _tbController.text.trim().isNotEmpty
        ? '${_tbController.text.trim()} cm'
        : '82.0 cm';
    final String statusText =
        _isPasienBaru ? 'Kunjungan Perdana' : 'Pertumbuhan Baik & Normal';

    final String shareMessage = '''
*HASIL PEMERIKSAAN POSYANDU KENANGA*
Nama: $_currentNama ($jenisKelamin)
Kategori: $_currentKategori • $_currentUmur
Pengukuran: BB $bb • TB $tb
Status: $statusText
Catatan: Tetap jaga pola asuh & nutrisi seimbang.
'''
        .trim();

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bagikan Hasil Pemeriksaan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          'Kirim resume ke WhatsApp orang tua/keluarga',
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
              const SizedBox(height: 14),
              const Text(
                'Pratinjau Pesan WhatsApp:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              // Structured Preview Card (Soft Lime Tint)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.limeEnd.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.limeStart),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'HASIL PEMERIKSAAN POSYANDU KENANGA',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onLime,
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: AppColors.limeStart, height: 18),
                    _buildShareRow('Nama', _currentNama),
                    _buildShareRow(
                        'Kategori', '$_currentKategori • $_currentUmur'),
                    _buildShareRow('Pengukuran', 'BB $bb • TB $tb'),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Status',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successContainer,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            statusText,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSuccessContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Catatan Kader: Lanjutkan pola asuh & nutrisi seimbang serta jadwal imunisasi bulan depan.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurface,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: shareMessage));
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Teks resume disalin ke clipboard!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.content_copy_rounded, size: 16),
                      label: const Text(
                        'Salin Teks',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.onSurface,
                        side: const BorderSide(color: AppColors.outline),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _kirimKeWhatsApp(shareMessage);
                      },
                      icon: const Icon(Icons.send_rounded, size: 16),
                      label: const Text(
                        'Kirim ke WA',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: AppColors.onSuccess,
                        elevation: 0,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onLime,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class MockGraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = AppColors.blushPinkDeep
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final points = [
      Offset(12, size.height * 0.78),
      Offset(size.width * 0.22, size.height * 0.64),
      Offset(size.width * 0.42, size.height * 0.52),
      Offset(size.width * 0.62, size.height * 0.48),
      Offset(size.width * 0.80, size.height * 0.34),
      Offset(size.width - 12, size.height * 0.22),
    ];

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, paint);

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, i == points.length - 1 ? 6 : 4.5, dotPaint);
      canvas.drawCircle(p, i == points.length - 1 ? 6 : 4.5, dotBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
