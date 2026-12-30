import 'package:flutter/material.dart';
import '../presentations/home/pages/beranda_screen.dart';
import '../presentations/profile/pages/profil_screen.dart';
import '../presentations/patients/pages/catat_pasien_baru_screen.dart';
import '../presentations/patients/pages/pasien_screen.dart';
import '../presentations/qr/pages/scan_qr_screen.dart';
import '../theme/app_colors.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex; // 0 = Beranda, 1 = Catat, 2 = Pasien, 3 = Profil

  const CustomBottomNavBar({super.key, required this.selectedIndex});

  void _onItemTapped(BuildContext context, int index) {
    if (index == selectedIndex) return;

    Widget nextScreen;
    if (index == 0) {
      nextScreen = const BerandaScreen();
    } else if (index == 1) {
      nextScreen = const CatatScreen();
    } else if (index == 2) {
      nextScreen = const PasienScreen();
    } else {
      nextScreen = const ProfilScreen();
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 150),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.outlineSubtle, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              _buildNavItem(
                context: context,
                index: 0,
                iconInactive: Icons.home_outlined,
                iconActive: Icons.home_rounded,
                label: 'Beranda',
              ),
              _buildNavItem(
                context: context,
                index: 1,
                iconInactive: Icons.edit_note_outlined,
                iconActive: Icons.edit_note_rounded,
                label: 'Catat',
              ),
              _buildCenterQRButton(context),
              _buildNavItem(
                context: context,
                index: 2,
                iconInactive: Icons.group_outlined,
                iconActive: Icons.group_rounded,
                label: 'Pasien',
              ),
              _buildNavItem(
                context: context,
                index: 3,
                iconInactive: Icons.person_outline_rounded,
                iconActive: Icons.person_rounded,
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterQRButton(BuildContext context) {
    return Expanded(
      child: Center(
        child: Tooltip(
          message: 'Scan QR',
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            elevation: 0,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ScanQRScreen(),
                  ),
                );
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: AppColors.softShadow,
                ),
                child: const Icon(
                  Icons.qr_code_scanner,
                  color: AppColors.onPrimary,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required IconData iconInactive,
    required IconData iconActive,
    required String label,
  }) {
    final bool isSelected = selectedIndex == index;
    final Color color =
        isSelected ? AppColors.primary : AppColors.onSurfaceMuted;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(context, index),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? iconActive : iconInactive,
              color: color,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
