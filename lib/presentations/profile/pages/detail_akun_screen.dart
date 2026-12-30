import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class DetailAkunScreen extends StatefulWidget {
  const DetailAkunScreen({super.key});

  @override
  State<DetailAkunScreen> createState() => _DetailAkunScreenState();
}

class _DetailAkunScreenState extends State<DetailAkunScreen> {
  bool isEditing = false;
  late TextEditingController noHpController;
  late TextEditingController emailController;
  late TextEditingController alamatController;

  @override
  void initState() {
    super.initState();
    noHpController = TextEditingController(text: '0812-3456-7890');
    emailController = TextEditingController(text: 'maya.posyandu@kenanga.desa.id');
    alamatController = TextEditingController(text: 'Jl. Kenanga Indah No. 14, RT 03 / RW 05');
  }

  @override
  void dispose() {
    noHpController.dispose();
    emailController.dispose();
    alamatController.dispose();
    super.dispose();
  }

  void _simpanPerubahan() {
    setState(() => isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Data kontak profil berhasil diperbarui!',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.statusNormalDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: AppColors.outlineSubtle),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 16,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Detail Akun Kader',
          style: TextStyle(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: () {
                if (isEditing) {
                  _simpanPerubahan();
                } else {
                  setState(() => isEditing = true);
                }
              },
              icon: Icon(
                isEditing ? Icons.check_circle_rounded : Icons.edit_note_rounded,
                size: 17,
                color: isEditing ? AppColors.onPrimary : AppColors.onSurface,
              ),
              label: Text(
                isEditing ? 'Simpan' : 'Edit',
                style: TextStyle(
                  color: isEditing ? AppColors.onPrimary : AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: isEditing ? AppColors.primary : AppColors.blushPinkSoft,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9999),
                  side: BorderSide(
                    color: isEditing ? AppColors.primary : AppColors.blushPink,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeaderCard(),
            const SizedBox(height: 20),
            _buildSectionHeader('Informasi Pribadi', Icons.person_outline_rounded, AppColors.onBlush),
            const SizedBox(height: 10),
            _buildPersonalCard(),
            const SizedBox(height: 20),
            _buildSectionHeader('Wilayah Tugas & Faskes', Icons.local_hospital_outlined, AppColors.onPeriwinkle),
            const SizedBox(height: 10),
            _buildAssignmentCard(),
            const SizedBox(height: 20),
            _buildSectionHeader('Pelatihan & Pengalaman Tugas', Icons.workspace_premium_outlined, AppColors.onLime),
            const SizedBox(height: 10),
            _buildCertificationCard(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.blushGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.blushPink),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.blushPinkDeep, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.face_3_rounded,
                    color: AppColors.onBlush,
                    size: 40,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Siti Maya Nurhaliza',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: AppColors.outlineSubtle),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.badge_outlined, size: 12, color: AppColors.onPeriwinkle),
                    SizedBox(width: 4),
                    Text(
                      'ID: KDR-0492',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.limeEnd,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: AppColors.limeStart),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 12, color: AppColors.onLime),
                    SizedBox(width: 4),
                    Text(
                      'Kader Aktif',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onLime,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          _buildInfoRow('NIK (16 Digit)', '3305123456789012', Icons.credit_card_rounded),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          _buildInfoRow('Jenis Kelamin', 'Perempuan (P)', Icons.female_rounded),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          _buildInfoRow('Tanggal Lahir', '14 Mei 1994 (30 Tahun)', Icons.cake_outlined),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          isEditing
              ? _buildEditableField('Nomor WhatsApp', noHpController, TextInputType.phone, Icons.phone_android_rounded)
              : _buildInfoRow('Nomor WhatsApp', noHpController.text, Icons.phone_android_rounded),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          isEditing
              ? _buildEditableField('Email Kader', emailController, TextInputType.emailAddress, Icons.mail_outline_rounded)
              : _buildInfoRow('Email Kader', emailController.text, Icons.mail_outline_rounded),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          isEditing
              ? _buildEditableField('Alamat Domisili', alamatController, TextInputType.streetAddress, Icons.home_outlined)
              : _buildInfoRow('Alamat Domisili', alamatController.text, Icons.home_outlined),
        ],
      ),
    );
  }

  Widget _buildAssignmentCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          _buildInfoRow('Posyandu Induk', 'Posyandu Kenanga (RW 02)', Icons.home_work_outlined),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          _buildInfoRow('Wilayah Kerja', 'RT 03 / RW 05, Desa Sejahtera', Icons.location_on_outlined),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          _buildInfoRow('Puskesmas Pembina', 'Puskesmas Kecamatan Kenanga', Icons.local_hospital_outlined),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          _buildInfoRow('Bidan Desa Pembina', 'Bidan Eni Rahmawati, S.Tr.Keb', Icons.medical_services_outlined),
          const Divider(height: 22, color: AppColors.outlineSubtle),
          _buildInfoRow('Masa Pengabdian', 'Sejak Januari 2022 (3 Tahun)', Icons.history_rounded),
        ],
      ),
    );
  }

  Widget _buildCertificationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          _buildCertItem(
            'Standar Layanan Posyandu ILP',
            'Kementerian Kesehatan RI • 2024',
            AppColors.limeEnd,
            AppColors.onLime,
          ),
          const SizedBox(height: 12),
          _buildCertItem(
            'Pengukuran & Antropometri Presisi',
            'Dinas Kesehatan Kabupaten • 2023',
            AppColors.periwinkleEnd,
            AppColors.onPeriwinkle,
          ),
          const SizedBox(height: 12),
          _buildCertItem(
            'Konseling Gizi PMT Balita & Ibu Hamil',
            'Puskesmas Kenanga • 2023',
            AppColors.blushPinkSoft,
            AppColors.onBlush,
          ),
        ],
      ),
    );
  }

  Widget _buildCertItem(String title, String issuer, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.workspace_premium_rounded, size: 20, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  issuer,
                  style: TextStyle(
                    fontSize: 11,
                    color: fg.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.verified, size: 16, color: fg),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkSlate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEditableField(String label, TextEditingController controller, TextInputType type, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.onSurfaceMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.onSurfaceMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: type,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.onSurface),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceInput,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
