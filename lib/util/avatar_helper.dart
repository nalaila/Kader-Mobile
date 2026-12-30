import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Helper untuk menampilkan Avatar Pasien tematik berbasis Icon Vektor Bersih
Widget getAvatarKartun(
  String kategori, {
  double size = 22,
  double radius = 24,
  String? gender,
}) {
  final IconData icon = getAvatarIconData(kategori);
  final Color iconColor = getAvatarIconColor(kategori, gender: gender);
  final Color bgColor = getAvatarBgColor(kategori);

  return CircleAvatar(
    radius: radius,
    backgroundColor: bgColor,
    child: Icon(icon, color: iconColor, size: size),
  );
}

/// Mendapatkan background color avatar sesuai kategori pasien
Color getAvatarBgColor(String kategori) {
  switch (kategori.toLowerCase()) {
    case 'bayi':
    case 'balita':
      return AppColors.softBlue;
    case 'bumil':
    case 'ibu hamil':
      return AppColors.softPink;
    case 'lansia':
      return AppColors.softPurple;
    default:
      return AppColors.limePastel;
  }
}

/// Mendapatkan warna icon avatar sesuai kategori pasien dan gender
Color getAvatarIconColor(String kategori, {String? gender}) {
  switch (kategori.toLowerCase()) {
    case 'bayi':
    case 'balita':
      return (gender == 'P') ? AppColors.softPinkDark : AppColors.softBlueDark;
    case 'bumil':
    case 'ibu hamil':
      return AppColors.softPinkDark;
    case 'lansia':
      return AppColors.softPurpleDark;
    default:
      return AppColors.darkSlate;
  }
}

/// Mendapatkan icon avatar sesuai kategori pasien
IconData getAvatarIconData(String kategori) {
  switch (kategori.toLowerCase()) {
    case 'bayi':
    case 'balita':
      return Icons.child_care_rounded;
    case 'bumil':
    case 'ibu hamil':
      return Icons.pregnant_woman_rounded;
    case 'lansia':
      return Icons.elderly_rounded;
    default:
      return Icons.person_rounded;
  }
}
