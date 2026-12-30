import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/database/database_helper.dart';
import '../../../data/services/api_service.dart';
import '../../../theme/app_colors.dart';
import '../../patients/pages/data_anak_screen.dart';
import '../../widgets/satu_sehat_search_sheet.dart';
import '../util/qr_validator.dart';
import '../widgets/scanner_overlay_painter.dart';

export '../util/qr_validator.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

typedef ScanQRScreen = QrScannerScreen;

class _QrScannerScreenState extends State<QrScannerScreen>
    with SingleTickerProviderStateMixin {
  late MobileScannerController _controller;
  late AnimationController _animController;
  late Animation<double> _scanAnimation;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
    );

    _animController = AnimationController(
      duration: const Duration(milliseconds: 2200),
      vsync: this,
    );

    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      _animController.value = 0.5;
    } else {
      _animController.repeat(reverse: true);
    }

    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _showFeedbackSnackBar({
    required String message,
    required IconData icon,
    required Color backgroundColor,
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _handleBarcodeDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? rawValue = barcodes.first.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) return;

    setState(() {
      _isProcessing = true;
    });

    if (QrValidator.isNonPosyanduPayload(rawValue) ||
        !QrValidator.isValidPosyanduFormat(rawValue)) {
      if (mounted) {
        HapticFeedback.vibrate();
        _showFeedbackSnackBar(
          message:
              'QR Code tidak valid! Gunakan QR Code resmi dari Admin Posyandu.',
          icon: Icons.gpp_bad_rounded,
          backgroundColor: const Color(0xFFD32F2F),
        );
      }

      await Future.delayed(const Duration(seconds: 3));
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
      return;
    }

    try {
      await _controller.stop();
      HapticFeedback.mediumImpact();

      if (!mounted) return;

      Map<String, dynamic>? matchedPatient;

      try {
        final url = Uri.parse(
          '${ApiService.baseUrl}/pasien/scan/${Uri.encodeComponent(rawValue)}',
        );
        final response = await http.get(url, headers: {
          'Accept': 'application/json'
        }).timeout(const Duration(seconds: 4));

        if (response.statusCode == 200) {
          final resData = jsonDecode(response.body);
          if ((resData['status'] == 'success' || resData['success'] == true) &&
              resData['data'] != null) {
            matchedPatient = Map<String, dynamic>.from(resData['data']);

            try {
              await DatabaseHelper.instance.insertPasien({
                'nik': matchedPatient['nik'] ?? rawValue,
                'nama': matchedPatient['nama'] ?? 'Pasien Posyandu',
                'kategori': matchedPatient['kategori'] ?? 'Balita',
                'alamat': matchedPatient['alamat'] ?? 'Posyandu Kenanga',
                'is_synced': 1,
              });
            } catch (_) {}
          }
        }
      } catch (e) {
        debugPrint('[Scanner] Server check fallback ke SQLite: $e');
      }

      if (matchedPatient == null) {
        try {
          final localPatients = await DatabaseHelper.instance.getAllPasien();
          for (final p in localPatients) {
            if (p['nik']?.toString() == rawValue ||
                p['id']?.toString() == rawValue ||
                p['nama']?.toString().toLowerCase() == rawValue.toLowerCase()) {
              matchedPatient = p;
              break;
            }
          }
        } catch (e) {
          debugPrint('Error mencocokkan pasien lokal: $e');
        }
      }

      if (!mounted) return;

      if (matchedPatient == null) {
        HapticFeedback.vibrate();
        _showFeedbackSnackBar(
          message:
              'Data pasien tidak ditemukan! Pastikan QR Code terdaftar di Posyandu.',
          icon: Icons.search_off_rounded,
          backgroundColor: const Color(0xFFE65100),
        );
        await Future.delayed(const Duration(seconds: 3));
        return;
      }

      final String patientName =
          (matchedPatient['nama']?.toString().trim().isNotEmpty ?? false)
              ? matchedPatient['nama'].toString().trim()
              : 'Pasien Posyandu';
      final String patientCategory =
          matchedPatient['kategori']?.toString().trim() ?? 'Balita';
      final String patientNik =
          matchedPatient['nik']?.toString().trim() ?? rawValue;
      final String patientAlamat =
          matchedPatient['alamat']?.toString().trim() ?? 'Posyandu Kenanga';
      final String patientGender =
          matchedPatient['jenis_kelamin']?.toString().trim() ??
              (matchedPatient['gender']?.toString().trim() ?? 'L');
      final String patientMother =
          matchedPatient['nama_ibu']?.toString().trim() ?? 'Ibu Sasaran';

      final bool isBaru = matchedPatient['is_new'] == true ||
          matchedPatient['isPasienBaru'] == true ||
          matchedPatient['status'] == 'Menunggu' ||
          matchedPatient['status'] == 'Offline';

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DataAnakScreen(
            isDariScan: true,
            nama: patientName,
            kategori: patientCategory,
            nik: patientNik,
            alamat: patientAlamat,
            gender: patientGender,
            umur: '9 Bulan',
            namaIbu: patientMother,
            isPasienBaru: isBaru,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error saat memproses QR Code: $e');
    } finally {
      if (mounted) {
        try {
          await _controller.start();
        } catch (_) {}
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const double scanBoxSize = 260.0;
    final Size screenSize = MediaQuery.of(context).size;
    final double boxLeft = (screenSize.width - scanBoxSize) / 2;
    final double boxTop = (screenSize.height * 0.38) - (scanBoxSize / 2);
    final Rect scanRect = Rect.fromLTWH(
      boxLeft,
      boxTop,
      scanBoxSize,
      scanBoxSize,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _controller,
              onDetect: _handleBarcodeDetect,
              errorBuilder: (context, error) {
                return Container(
                  color: const Color(0xFF1E293B),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.videocam_off_rounded,
                          color: Colors.white54,
                          size: 54,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Kamera tidak aktif (${error.errorCode.name})',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: ScannerHolePainter(
                scanWindow: scanRect,
                borderRadius: 20.0,
                overlayColor: Colors.black.withValues(alpha: 0.65),
              ),
            ),
          ),
          Positioned(
            left: boxLeft,
            top: boxTop,
            width: scanBoxSize,
            height: scanBoxSize,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: ScannerCornerPainter(
                      color: AppColors.blushPinkDeep,
                      cornerLength: 36.0,
                      strokeWidth: 4.5,
                      radius: 20.0,
                    ),
                  ),
                ),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      _handleBarcodeDetect(
                        const BarcodeCapture(
                          barcodes: [
                            Barcode(
                              rawValue: '2145cf38-9fd8-4f13-b0ae-7562cabc4623',
                            ),
                          ],
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.qr_code_2_rounded,
                        color: AppColors.blushPink.withValues(alpha: 0.75),
                        size: 42,
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _scanAnimation,
                  builder: (context, child) {
                    return Positioned(
                      top: _scanAnimation.value * (scanBoxSize - 20) + 10,
                      left: 14,
                      right: 14,
                      child: Container(
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: AppColors.blushPinkDeep,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.blushPinkDeep
                                  .withValues(alpha: 0.9),
                              blurRadius: 10,
                              spreadRadius: 2.5,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: boxTop + scanBoxSize + 16,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: AppColors.surface.withValues(alpha: 0.16),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _isProcessing
                            ? AppColors.warning
                            : AppColors.limeStart,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isProcessing
                          ? 'Memproses QR Pasien...'
                          : 'Arahkan ke QR Kartu KMS',
                      style: const TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: SizedBox(
                  height: 46,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Material(
                          color: AppColors.surface,
                          shape: const CircleBorder(
                            side: BorderSide(color: AppColors.outlineSubtle),
                          ),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            customBorder: const CircleBorder(),
                            child: const Padding(
                              padding: EdgeInsets.all(9),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9999),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(9999),
                                border: Border.all(
                                  color:
                                      AppColors.surface.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.blushPinkDeep,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.qr_code_scanner_rounded,
                                      color: AppColors.primary,
                                      size: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Scan QR Code',
                                    style: TextStyle(
                                      color: AppColors.onPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ValueListenableBuilder<MobileScannerState>(
                              valueListenable: _controller,
                              builder: (context, state, child) {
                                final bool isTorchOn =
                                    state.torchState == TorchState.on;
                                return _buildHeaderIconButton(
                                  icon: isTorchOn
                                      ? Icons.flash_on_rounded
                                      : Icons.flash_off_rounded,
                                  isActive: isTorchOn,
                                  activeBgColor: Colors.amber,
                                  activeIconColor: Colors.black87,
                                  onTap: () async {
                                    try {
                                      await _controller.toggleTorch();
                                    } catch (e) {
                                      debugPrint('Error toggle torch: $e');
                                    }
                                  },
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            _buildHeaderIconButton(
                              icon: Icons.flip_camera_ios_rounded,
                              onTap: () async {
                                try {
                                  await _controller.switchCamera();
                                } catch (e) {
                                  debugPrint('Error switch camera: $e');
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 14,
                left: 20,
                right: 20,
                bottom: 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outline,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pindai QR Balita, Bumil, atau Lansia',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                      fontSize: 17,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceInput,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: const Text(
                          'Cahaya Cukup',
                          style: TextStyle(
                            color: AppColors.onSurfaceMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceInput,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: const Text(
                          'Jarak 15–20 cm',
                          style: TextStyle(
                            color: AppColors.onSurfaceMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => _showCariPasienManualSheet(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_rounded, size: 19),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Input Manual / Cari Nama Pasien',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => SatuSehatSearchSheet.show(context),
                      icon: const Icon(
                        Icons.travel_explore_rounded,
                        color: AppColors.onPeriwinkle,
                        size: 18,
                      ),
                      label: const Text(
                        'Pencarian NIK (Pasien Lintas Faskes)',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AppColors.onPeriwinkle,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.periwinkleStart,
                          width: 1.5,
                        ),
                        backgroundColor: AppColors.surface,
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderIconButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
    Color activeBgColor = AppColors.blushPinkDeep,
    Color activeIconColor = Colors.white,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: isActive ? activeBgColor : Colors.white.withValues(alpha: 0.2),
          shape: CircleBorder(
            side: BorderSide(
              color: isActive
                  ? activeBgColor
                  : Colors.white.withValues(alpha: 0.35),
              width: 1.2,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Icon(
                icon,
                size: 20,
                color: isActive ? activeIconColor : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showCariPasienManualSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Pasien untuk Pemeriksaan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppThemeColors.darkSlate,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih sasaran secara manual jika QR code tidak terbaca atau kartu tertinggal',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  SatuSehatSearchSheet.show(context);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.pinkPucat,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.pinkMuda),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.cyanPastel.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.hub_outlined,
                          color: AppColors.darkTeal,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pasien dari Posyandu / Puskesmas / Kab Lain?',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                color: AppColors.darkSlate,
                              ),
                            ),
                            Text(
                              'Cari data pasien via Pencarian NIK',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.pinkDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 12,
                        color: AppColors.pinkDark,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari nama balita, ibu hamil, atau lansia...',
                    hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                    border: InputBorder.none,
                    icon: Icon(Icons.search, size: 20, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView(
                  children: [
                    _buildManualPatientItem(
                      context: context,
                      nama: 'Arka Pratama',
                      kategori: 'Balita',
                      gender: 'L',
                      umur: '9 Bulan',
                      sub: 'Ibu Ningsih',
                      detail: 'BB Terakhir: 9.9 kg • TB: 80 cm',
                    ),
                    _buildManualPatientItem(
                      context: context,
                      nama: 'Ny. Siti Rahma',
                      kategori: 'Ibu Hamil',
                      gender: 'P',
                      umur: '28 Tahun',
                      sub: 'Hamil 24 Mgg • Bpk. Ridwan',
                      detail: 'TD: 115/75 • LiLA: 24.5 cm',
                    ),
                    _buildManualPatientItem(
                      context: context,
                      nama: 'Bpk. Supardi',
                      kategori: 'Lansia',
                      gender: 'L',
                      umur: '65 Tahun',
                      sub: 'RT 03 / RW 02',
                      detail: 'TD: 125/80 mmHg • GDS: 110 mg',
                    ),
                    _buildManualPatientItem(
                      context: context,
                      nama: 'Aisyah Putri',
                      kategori: 'Balita',
                      gender: 'P',
                      umur: '14 Bulan',
                      sub: 'Ibu Dewi',
                      detail: 'BB Terakhir: 8.9 kg • TB: 77 cm',
                    ),
                    _buildManualPatientItem(
                      context: context,
                      nama: 'Ny. Fitri Handayani',
                      kategori: 'Ibu Hamil',
                      gender: 'P',
                      umur: '25 Tahun',
                      sub: 'Hamil 12 Mgg • Bpk. Dedi',
                      detail: 'TD: 120/80 • LiLA: 23.0 cm',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildManualPatientItem({
    required BuildContext context,
    required String nama,
    required String kategori,
    required String gender,
    required String umur,
    required String sub,
    required String detail,
  }) {
    final bool isBalita = kategori == 'Balita';
    final bool isBumil = kategori == 'Ibu Hamil';
    final bool isLaki = gender == 'L';

    final Color badgeBg = isBalita
        ? AppColors.babyBlue
        : (isBumil ? AppColors.softPink : AppColors.softLavender);
    final Color badgeFg = isBalita
        ? AppColors.babyBlueDark
        : (isBumil ? AppColors.softPinkDark : AppColors.softLavenderDark);

    final IconData icon = isBalita
        ? (isLaki ? Icons.child_care : Icons.face_3)
        : (isBumil
            ? Icons.pregnant_woman
            : (isLaki ? Icons.elderly : Icons.elderly_woman));

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: () {
          final bool isBaru = umur == 'Baru Datang' ||
              detail.contains('Offline') ||
              detail.contains('Belum Sinkron');
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DataAnakScreen(
                isDariScan: true,
                nama: nama,
                umur: umur,
                gender: gender,
                namaIbu: sub,
                kategori: kategori,
                isPasienBaru: isBaru,
              ),
            ),
          );
        },
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: badgeBg,
          child: Icon(icon, color: badgeFg, size: 20),
        ),
        title: Row(
          children: [
            Text(
              nama,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                kategori,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: badgeFg,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          '$umur • $detail',
          style: const TextStyle(fontSize: 11, color: Colors.black54),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: Colors.grey,
        ),
      ),
    );
  }
}
