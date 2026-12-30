import 'package:flutter/material.dart';
import '../../../data/services/api_service.dart';
import '../../../shared/custom_bottom_nav.dart';
import '../../../theme/app_colors.dart';
import '../../auth/pages/login_page.dart';
import '../../home/pages/kebijakan_privasi_page.dart';
import '../../home/pages/peta_sebaran_screen.dart';
import 'bantuan_panduan_screen.dart';
import 'detail_akun_screen.dart';
import 'ubah_password_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  bool _isAutoSync = true;
  bool _isSyncing = false;

  void _toggleAutoSync([bool? value]) async {
    final newValue = value ?? !_isAutoSync;
    setState(() => _isAutoSync = newValue);

    if (newValue) {
      setState(() => _isSyncing = true);
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.cloud_sync_rounded,
                    color: AppColors.onSuccess, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Auto-Sync Lapangan Aktif. Menyinkronkan data ke server...',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }

      try {
        await ApiService.syncAll();
      } catch (e) {
        debugPrint('[ProfilScreen] Error syncAll: $e');
      }

      if (mounted) setState(() => _isSyncing = false);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.cloud_off_rounded,
                    color: AppColors.onPrimary, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Auto-Sync Lapangan Dinonaktifkan (Mode Offline)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 3),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Profil Kader',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                  letterSpacing: -0.25,
                ),
              ),
              const SizedBox(height: 18),
              _buildProfileCard(),
              const SizedBox(height: 16),
              _buildStatsRow(),
              const SizedBox(height: 20),
              _buildSettingsGroup(context),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Kader Plus Mobile v2.4 • Kemenkes RI',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.blushGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Maya',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.onBlush,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(9999),
            ),
            child: const Text(
              'Kader Posyandu Kenanga',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.onBlush,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ID: KDR-0492',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.onBlush.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return IntrinsicHeight(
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
                  const Icon(
                    Icons.fact_check_outlined,
                    size: 22,
                    color: AppColors.onPeriwinkle,
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '48',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onPeriwinkle,
                        ),
                      ),
                      Text(
                        'Diperiksa Bulan Ini',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.onPeriwinkle.withValues(alpha: 0.8),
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
                gradient: AppColors.limeGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(
                    Icons.cloud_done_outlined,
                    size: 22,
                    color: AppColors.onLime,
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '100%',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onLime,
                        ),
                      ),
                      Text(
                        'Data Tersinkron',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.onLime.withValues(alpha: 0.8),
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
    );
  }

  Widget _buildSettingsGroup(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineSubtle),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            // Auto-Sync Toggle
            InkWell(
              onTap: () => _toggleAutoSync(),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceInput,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isSyncing
                            ? Icons.sync_rounded
                            : Icons.cloud_sync_outlined,
                        size: 18,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Auto-Sync Lapangan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Switch(
                      value: _isAutoSync,
                      onChanged: _toggleAutoSync,
                      activeThumbColor: AppColors.surface,
                      activeTrackColor: AppColors.primary,
                      inactiveThumbColor: AppColors.onSurfaceMuted,
                      inactiveTrackColor: AppColors.surfaceInput,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.outlineSubtle),
            _buildMenuRow(
              icon: Icons.badge_outlined,
              label: 'Detail Akun',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DetailAkunScreen(),
                  ),
                );
              },
            ),
            const Divider(height: 1, color: AppColors.outlineSubtle),
            _buildMenuRow(
              icon: Icons.lock_reset_rounded,
              label: 'Ubah Kata Sandi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UbahPasswordScreen(),
                  ),
                );
              },
            ),
            const Divider(height: 1, color: AppColors.outlineSubtle),
            _buildMenuRow(
              icon: Icons.map_outlined,
              label: 'Peta Sebaran Wilayah',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PetaSebaranScreen(),
                  ),
                );
              },
            ),
            const Divider(height: 1, color: AppColors.outlineSubtle),
            _buildMenuRow(
              icon: Icons.help_outline_rounded,
              label: 'Bantuan & Panduan Kader',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BantuanPanduanScreen(),
                  ),
                );
              },
            ),
            const Divider(height: 1, color: AppColors.outlineSubtle),
            _buildMenuRow(
              icon: Icons.privacy_tip_outlined,
              label: 'Kebijakan Privasi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const KebijakanPrivasiPage(),
                  ),
                );
              },
            ),
            const Divider(height: 1, color: AppColors.outlineSubtle),
            // Keluar Akun
            InkWell(
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (Route<dynamic> route) => false,
                );
              },
              child: Container(
                color: AppColors.errorContainer.withValues(alpha: 0.35),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        size: 18,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Keluar Akun',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.surfaceInput,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: AppColors.onSurface),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
                overflow: TextOverflow.ellipsis,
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
}
