import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/services/satu_sehat_service.dart';
import '../../theme/app_colors.dart';
import '../patients/pages/data_anak_screen.dart';

class SatuSehatSearchSheet extends StatefulWidget {
  final Function(SatuSehatPatient)? onPatientSelected;

  const SatuSehatSearchSheet({
    super.key,
    this.onPatientSelected,
  });

  static void show(BuildContext context, {Function(SatuSehatPatient)? onPatientSelected}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SatuSehatSearchSheet(onPatientSelected: onPatientSelected),
    );
  }

  @override
  State<SatuSehatSearchSheet> createState() => _SatuSehatSearchSheetState();
}

class _SatuSehatSearchSheetState extends State<SatuSehatSearchSheet> {
  final TextEditingController _nikController = TextEditingController();
  bool _isLoading = false;
  SatuSehatPatient? _searchResult;
  String? _errorMessage;

  @override
  void dispose() {
    _nikController.dispose();
    super.dispose();
  }

  void _doSearch(String nik) async {
    final clean = nik.trim().replaceAll(RegExp(r'\D'), '');
    if (clean.length < 16) {
      setState(() {
        _errorMessage = 'NIK harus tepat 16 digit angka.';
        _searchResult = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _searchResult = null;
    });

    final result = await SatuSehatService.searchByNik(clean);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _searchResult = result;
      if (result == null) {
        _errorMessage = 'Data NIK tidak ditemukan.';
      }
    });
  }

  void _selectPreset(SatuSehatPatient preset) {
    _nikController.text = preset.nik;
    _doSearch(preset.nik);
  }

  void _bukaPemeriksaan(SatuSehatPatient patient) {
    if (widget.onPatientSelected != null) {
      widget.onPatientSelected!(patient);
      Navigator.pop(context);
      return;
    }

    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DataAnakScreen(
          isDariScan: false,
          nama: patient.nama,
          umur: patient.umur,
          gender: patient.gender,
          namaIbu: patient.namaPendamping,
          alamat: patient.alamatKtp,
          kategori: patient.kategori,
          nik: patient.nik,
          faskesAsal: patient.faskesAsal,
          isLintasWilayah: patient.isLintasWilayah,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final demoPresets = SatuSehatService.getDemoPatients();

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      padding: EdgeInsets.only(
        top: 18,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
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

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.softPurple,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.hub_outlined, color: AppColors.softPurpleDark, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PENCARIAN NIK',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: AppColors.darkSlate,
                              letterSpacing: 0.2,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Pencarian Pasien Lintas Wilayah via NIK',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.pinkPucat,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.pinkMuda),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: AppColors.pinkDark),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pasien dari Posyandu, Puskesmas, atau Kabupaten lain dapat dicari melalui 16 digit NIK untuk menambahkan catatan pemeriksaan di sini.',
                    style: TextStyle(fontSize: 11, color: AppColors.pinkDark, height: 1.3),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                const Icon(Icons.badge_outlined, color: AppColors.pinkUtama, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _nikController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Ketik 16 Digit NIK Pasien...',
                      hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                    onSubmitted: _doSearch,
                  ),
                ),
                if (_nikController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.cancel, size: 18, color: Colors.grey),
                    onPressed: () {
                      setState(() {
                        _nikController.clear();
                        _searchResult = null;
                        _errorMessage = null;
                      });
                    },
                  ),
                ElevatedButton(
                  onPressed: () => _doSearch(_nikController.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    elevation: 0,
                  ),
                  child: const Text('Cari NIK', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Contoh Pasien Lintas Wilayah (Klik Cepat Uji Coba):',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.darkSlate),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: demoPresets.map((preset) {
                final isSelected = _nikController.text == preset.nik;
                final String labelTag = preset.isLintasWilayah
                    ? '${preset.nama} (${preset.faskesAsal.split(",").last.trim()})'
                    : '${preset.nama} (Lokal Kenanga)';

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: Icon(
                      preset.kategori == 'Balita'
                          ? Icons.child_care
                          : (preset.kategori == 'Ibu Hamil' ? Icons.pregnant_woman : Icons.elderly),
                      size: 15,
                      color: isSelected ? Colors.white : AppColors.darkSlate,
                    ),
                    label: Text(
                      labelTag,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.darkSlate,
                      ),
                    ),
                    backgroundColor: isSelected ? AppColors.pinkUtama : Colors.grey.shade100,
                    side: BorderSide(
                      color: isSelected ? AppColors.pinkUtama : Colors.grey.shade300,
                    ),
                    onPressed: () => _selectPreset(preset),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppColors.pinkUtama),
                        SizedBox(height: 14),
                        Text(
                          'Mencari data pasien via NIK...',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Memverifikasi NIK & Rekam Medis Lintas Faskes',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : (_errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 40, color: Colors.amber.shade700),
                            const SizedBox(height: 10),
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13, color: AppColors.darkSlate),
                            ),
                          ],
                        ),
                      )
                    : (_searchResult != null
                        ? _buildResultCard(_searchResult!)
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.fingerprint_rounded, size: 52, color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                const Text(
                                  'Ketik NIK atau pilih salah satu contoh di atas',
                                  style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Sistem akan menarik data identitas & riwayat pasien dari faskes asal',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey, fontSize: 11),
                                ),
                              ],
                            ),
                          ))),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(SatuSehatPatient patient) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.pinkMuda, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.limePastel,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.limePastelBorder),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, size: 13, color: AppColors.limePastelDark),
                      SizedBox(width: 5),
                      Text(
                        'TERVERIFIKASI',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.limePastelDark),
                      ),
                    ],
                  ),
                ),
                if (patient.isLintasWilayah)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.softLavender,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.softLavenderBorder),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_horiz_rounded, size: 14, color: AppColors.softLavenderDark),
                        SizedBox(width: 4),
                        Text(
                          'LINTAS WILAYAH',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.softLavenderDark),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.pinkMuda,
                  child: Icon(
                    patient.kategori == 'Balita'
                        ? Icons.child_care_rounded
                        : (patient.kategori == 'Ibu Hamil' ? Icons.pregnant_woman : Icons.elderly),
                    color: AppColors.pinkDark,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.nama,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkSlate,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'NIK: ${patient.nik} • ${patient.ihsNumber}',
                        style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${patient.kategori} • ${patient.umur} (${patient.gender == "L" ? "Laki-laki" : "Perempuan"})',
                        style: const TextStyle(fontSize: 11, color: AppColors.pinkDark, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            _buildInfoRow(
              icon: Icons.apartment_rounded,
              iconColor: AppColors.darkTeal,
              title: 'Faskes Asal Terdaftar',
              content: patient.faskesAsal,
              isHighlight: patient.isLintasWilayah,
            ),
            const SizedBox(height: 10),

            _buildInfoRow(
              icon: Icons.home_outlined,
              iconColor: AppColors.textSecondary,
              title: 'Alamat KTP / Domisili',
              content: patient.alamatKtp,
            ),
            const SizedBox(height: 10),

            _buildInfoRow(
              icon: Icons.people_outline,
              iconColor: AppColors.textSecondary,
              title: 'Orang Tua / Pendamping',
              content: patient.namaPendamping,
            ),
            const SizedBox(height: 10),

            _buildInfoRow(
              icon: Icons.history_edu_rounded,
              iconColor: AppColors.pinkDark,
              title: 'Rekam Medis Terakhir di Faskes Asal',
              content: patient.detailMedisTerakhir,
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => _bukaPemeriksaan(patient),
                icon: const Icon(Icons.note_add_rounded, size: 19),
                label: const Text(
                  'Tambahkan Catatan Pemeriksaan di Sini',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
    bool isHighlight = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
              const SizedBox(height: 1),
              Text(
                content,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
                  color: isHighlight ? AppColors.darkSlate : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
