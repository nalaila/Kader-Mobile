import 'package:flutter/material.dart';
import 'catat_pasien_baru_screen.dart';

/// Halaman Daftar Tamu / Pasien Baru kini telah diintegrasikan
/// secara penuh ke dalam menu Catat (Tab Pasien Baru) dengan
/// tampilan modern, bersih, dan elegan (tidak monoton hijau).
class DaftarTamuScreen extends StatelessWidget {
  const DaftarTamuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CatatScreen(
      initialTab: 0,
      isSubPage: true,
    );
  }
}
