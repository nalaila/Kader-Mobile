import 'package:flutter/material.dart';
import 'package:kader_plus_mobile/core/database/database_helper.dart';
import 'package:kader_plus_mobile/data/services/api_service.dart';
import '../../../data/services/satu_sehat_service.dart';
import '../../../shared/custom_bottom_nav.dart';
import '../../../theme/app_colors.dart';
import '../../widgets/satu_sehat_search_sheet.dart';
import 'package:geolocator/geolocator.dart';

class CatatScreen extends StatefulWidget {
  final int initialTab;
  final String? initialNamaPasien;
  final bool isSubPage;

  const CatatScreen({
    super.key,
    this.initialTab = 0,
    this.initialNamaPasien,
    this.isSubPage = false,
  });

  @override
  State<CatatScreen> createState() => _CatatScreenState();
}

typedef CatatDataTambahanScreen = CatatScreen;
typedef CatatPasienBaruScreen = CatatScreen;

class _CatatScreenState extends State<CatatScreen> {
  late int _activeTab;
  final _formKeyTambahan = GlobalKey<FormState>();
  final _formKeyBaru = GlobalKey<FormState>();

  String _kategoriBaru = 'Balita';
  String _genderBaru = 'L';
  final _nikBaruController = TextEditingController();
  final _namaBaruController = TextEditingController();
  final _tglLahirBaruController = TextEditingController();
  final _umurBaruController = TextEditingController();
  final _pendampingBaruController = TextEditingController();
  final _alamatBaruController = TextEditingController(
    text: 'RT 02 / RW 02, Posyandu Kenanga',
  );
  final _noHpBaruController = TextEditingController();
  final _catatanAwalBaruController = TextEditingController();
  String _golDarahBaru = 'Belum Tahu';
  double? _latitudeBaru;
  double? _longitudeBaru;
  bool _isGettingLocation = false;

  Future<void> _ambilTitikGps() async {
    setState(() {
      _isGettingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Kalau GPS HP mati, pakai fallback titik Sidogede
        setState(() {
          _latitudeBaru = -7.7180;
          _longitudeBaru = 109.7905;
          _isGettingLocation = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _latitudeBaru = -7.7180;
            _longitudeBaru = 109.7905;
            _isGettingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _latitudeBaru = -7.7180;
          _longitudeBaru = 109.7905;
          _isGettingLocation = false;
        });
        return;
      }

      // Ambil posisi aktual
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitudeBaru = position.latitude;
        _longitudeBaru = position.longitude;
        _isGettingLocation = false;
      });
    } catch (e) {
      // Kalau ada error apa pun, aman pakai titik Sidogede
      setState(() {
        _latitudeBaru = -7.7180;
        _longitudeBaru = 109.7905;
        _isGettingLocation = false;
      });
    }
  }

  final List<Map<String, dynamic>> _registeredPatients = [
    {
      'nama': 'Arka Pratama',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '9 Bulan',
      'pendamping': 'Ibu Ningsih',
      'dataAwal': 'BB: 10.2 kg • TB: 82 cm',
      'lila': '15.2',
      'alamat': 'RT 04 / RW 02, Kel. Sukamaju',
      'golDarah': 'O Rhesus (+)',
    },
    {
      'nama': 'Ny. Siti Rahma',
      'kategori': 'Ibu Hamil',
      'gender': 'P',
      'umur': '28 Tahun (Hamil 24 Mgg)',
      'pendamping': 'Bpk. Ridwan',
      'dataAwal': 'TD: 115/75 mmHg • BB: 58 kg',
      'lila': '24.5',
      'alamat': 'RT 02 / RW 02, Kel. Sukamaju',
      'golDarah': 'A Rhesus (+)',
    },
    {
      'nama': 'Bpk. Supardi',
      'kategori': 'Lansia',
      'gender': 'L',
      'umur': '65 Tahun',
      'pendamping': 'Ibu Sumiati',
      'dataAwal': 'TD: 125/80 mmHg • GDS: 110 mg/dL',
      'lila': '27.0',
      'alamat': 'RT 03 / RW 02, Kel. Sukamaju',
      'golDarah': 'B Rhesus (+)',
    },
    {
      'nama': 'Aisyah Putri',
      'kategori': 'Balita',
      'gender': 'P',
      'umur': '14 Bulan',
      'pendamping': 'Ibu Dewi',
      'dataAwal': 'BB: 9.1 kg • TB: 78.5 cm',
      'lila': '14.8',
      'alamat': 'RT 01 / RW 02, Kel. Sukamaju',
      'golDarah': 'B Rhesus (+)',
    },
    {
      'nama': 'Ny. Fitri Handayani',
      'kategori': 'Ibu Hamil',
      'gender': 'P',
      'umur': '25 Tahun (Hamil 12 Mgg)',
      'pendamping': 'Bpk. Dedi',
      'dataAwal': 'TD: 120/80 mmHg • BB: 52 kg',
      'lila': '23.8',
      'alamat': 'RT 03 / RW 02, Kel. Sukamaju',
      'golDarah': 'O Rhesus (+)',
    },
    {
      'nama': 'Kenzie Alfarezel',
      'kategori': 'Balita',
      'gender': 'L',
      'umur': '4 Bulan',
      'pendamping': 'Ibu Maya',
      'dataAwal': 'BB: 6.5 kg • TB: 63 cm',
      'lila': '13.5',
      'alamat': 'RT 04 / RW 02, Kel. Sukamaju',
      'golDarah': 'AB Rhesus (+)',
    },
    {
      'nama': 'Ibu Sumarni',
      'kategori': 'Lansia',
      'gender': 'P',
      'umur': '62 Tahun',
      'pendamping': 'Anak (Bpk. Joko)',
      'dataAwal': 'TD: 135/85 mmHg • GDS: 125 mg/dL',
      'lila': '26.0',
      'alamat': 'RT 01 / RW 02, Kel. Sukamaju',
      'golDarah': 'O Rhesus (+)',
    },
  ];

  late Map<String, dynamic> _selectedPatient;

  String _vitA = 'Kapsul Biru (100.000 IU)';
  String _obatCacing = 'Diberikan Hari Ini (Sirup)';
  final List<String> _imunisasiDipilih = ['DPT-HB-Hib Lanjutan'];
  final _lilaBalitaController = TextEditingController(text: '15.2');
  String _kpspStatus = 'Sesuai Usia Perkembangan';
  String _proteinHewani = 'Tercukupi (Telur & Ikan)';
  bool _pmtPemulihanBalita = false;
  final _catatanKaderController = TextEditingController();

  final _ttdController = TextEditingController(text: '30');
  String _efekSampingTTD = 'Tidak Ada Keluhan';
  final _tfuController = TextEditingController(text: '22');
  String _gerakJanin = 'Aktif (≥ 10x per hari)';
  final _djjController = TextEditingController(text: '142');
  final _hbController = TextEditingController(text: '11.8');
  String _proteinUrine = 'Negatif (-)';
  bool _stikerP4k = true;
  final _donorDarahController = TextEditingController(
    text: 'Bpk. Ridwan (Gol. A)',
  );
  bool _pmtBumil = false;

  final _lingkarPerutController = TextEditingController(text: '82');
  final _kolesterolController = TextEditingController(text: '175');
  final _asamUratController = TextEditingController(text: '5.4');
  String _kepatuhanObat = 'Rutin Diminum Tiap Hari';
  String _kemandirianADL = 'Mandiri Penuh (Skor 20)';
  final List<String> _keluhanLansia = ['Nyeri Sendi / Pegal'];
  String _tindakLanjutLansia = 'Konseling Kader Selesai';

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    if (widget.initialNamaPasien != null) {
      _selectedPatient = _registeredPatients.firstWhere(
        (p) => p['nama'] == widget.initialNamaPasien,
        orElse: () => _registeredPatients.first,
      );
    } else {
      _selectedPatient = _registeredPatients.first;
    }
    _loadLocalPatients();
  }

  Future<void> _loadLocalPatients() async {
    try {
      final dbList = await DatabaseHelper.instance.getAllPasien();
      if (dbList.isNotEmpty && mounted) {
        final existingNames = _registeredPatients.map((e) => e['nama']).toSet();
        final List<Map<String, dynamic>> newItems = [];
        for (final row in dbList) {
          final nama = row['nama']?.toString() ?? 'Pasien Baru';
          if (existingNames.contains(nama)) continue;
          newItems.add({
            'id_lokal': row['id'],
            'nama': nama,
            'kategori': row['kategori'] ?? 'Balita',
            'gender': 'L',
            'umur': 'Baru Datang',
            'pendamping': 'Keluarga',
            'dataAwal': '',
            'lila': '',
            'alamat':
                row['alamat']?.toString() ?? 'RT 02 / RW 02, Posyandu Kenanga',
            'golDarah': 'Belum Tahu',
          });
        }
        if (newItems.isNotEmpty) {
          setState(() {
            _registeredPatients.insertAll(0, newItems);
          });
        }
      }
    } catch (e) {
      debugPrint('[CatatScreen] Error loading local SQLite patients: $e');
    }
  }

  @override
  void dispose() {
    _nikBaruController.dispose();
    _namaBaruController.dispose();
    _tglLahirBaruController.dispose();
    _umurBaruController.dispose();
    _pendampingBaruController.dispose();
    _alamatBaruController.dispose();
    _noHpBaruController.dispose();
    _catatanAwalBaruController.dispose();

    _lilaBalitaController.dispose();
    _catatanKaderController.dispose();
    _ttdController.dispose();
    _tfuController.dispose();
    _djjController.dispose();
    _hbController.dispose();
    _donorDarahController.dispose();
    _lingkarPerutController.dispose();
    _kolesterolController.dispose();
    _asamUratController.dispose();
    super.dispose();
  }

  void _tarikDataSatuSehat() async {
    final currentNik = _nikBaruController.text.trim().replaceAll(
          RegExp(r'\D'),
          '',
        );
    if (currentNik.length == 16) {
      final patient = await SatuSehatService.searchByNik(currentNik);
      if (patient != null && mounted) {
        _populateFromSatuSehat(patient);
        return;
      }
    }

    if (!mounted) return;
    SatuSehatSearchSheet.show(
      context,
      onPatientSelected: (patient) {
        _populateFromSatuSehat(patient);
      },
    );
  }

  void _populateFromSatuSehat(SatuSehatPatient p) {
    setState(() {
      _nikBaruController.text = p.nik;
      _namaBaruController.text = p.nama;
      _kategoriBaru = p.kategori;
      _genderBaru = p.gender;
      _umurBaruController.text = p.umur;
      _pendampingBaruController.text = p.namaPendamping;
      _alamatBaruController.text = p.alamatKtp;
      _catatanAwalBaruController.text =
          'Pasien Lintas Wilayah (Asal: ${p.faskesAsal}). ${p.detailMedisTerakhir}';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.verified, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Data ${p.nama} (${p.kategori}) berhasil ditarik via NIK!',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.statusNormal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _pilihPasien(Map<String, dynamic> pasien) {
    setState(() {
      _selectedPatient = pasien;
      _catatanKaderController.clear();
      if (pasien['kategori'] == 'Balita') {
        _lilaBalitaController.text = pasien['lila'] ?? '15.0';
      }
    });
  }

  void _showModalPilihPasien() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        String searchQuery = '';
        String selectedCat = 'Semua';

        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredPatients = _registeredPatients.where((p) {
              if (selectedCat != 'Semua' && p['kategori'] != selectedCat) {
                return false;
              }
              if (searchQuery.trim().isNotEmpty) {
                final q = searchQuery.toLowerCase().trim();
                final nama = (p['nama'] ?? '').toString().toLowerCase();
                final pendamping =
                    (p['pendamping'] ?? '').toString().toLowerCase();
                final kategori = (p['kategori'] ?? '').toString().toLowerCase();
                final alamat = (p['alamat'] ?? '').toString().toLowerCase();
                if (!nama.contains(q) &&
                    !pendamping.contains(q) &&
                    !kategori.contains(q) &&
                    !alamat.contains(q)) {
                  return false;
                }
              }
              return true;
            }).toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                        const Text(
                          'Pilih Pasien Terdaftar',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkSlate,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softPink,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${filteredPatients.length} Pasien',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.softPinkDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pilih warga sasaran Posyandu untuk melengkapi data:',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: TextField(
                        autofocus: false,
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.darkSlate,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Cari nama, NIK, atau keluarga...',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.textSecondary,
                            size: 18,
                          ),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear_rounded,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                  onPressed: () {
                                    setModalState(() {
                                      searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          'Semua',
                          'Balita',
                          'Ibu Hamil',
                          'Lansia',
                        ].map((cat) {
                          final isSel = selectedCat == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: isSel,
                              onSelected: (sel) {
                                if (sel) {
                                  setModalState(() {
                                    selectedCat = cat;
                                  });
                                }
                              },
                              selectedColor: AppColors.softPink,
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                color: isSel
                                    ? AppColors.softPinkDark
                                    : AppColors.textSecondary,
                                fontWeight:
                                    isSel ? FontWeight.bold : FontWeight.w500,
                                fontSize: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isSel
                                      ? AppColors.softPinkBorder
                                      : AppColors.borderSubtle,
                                ),
                              ),
                              showCheckmark: false,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.45,
                      ),
                      child: filteredPatients.isEmpty
                          ? Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.search_off_rounded,
                                      size: 40,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tidak ditemukan sasaran "$searchQuery"',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              itemCount: filteredPatients.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final p = filteredPatients[index];
                                final bool isCurrent =
                                    p['nama'] == _selectedPatient['nama'];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  leading: CircleAvatar(
                                    backgroundColor: p['gender'] == 'L'
                                        ? const Color(0xFFE0F7FA)
                                        : const Color(0xFFE0F2F1),
                                    child: Icon(
                                      p['kategori'] == 'Balita'
                                          ? Icons.child_care
                                          : (p['kategori'] == 'Ibu Hamil'
                                              ? Icons.pregnant_woman
                                              : Icons.elderly),
                                      color: AppThemeColors.darkSlate,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    p['nama']?.toString() ?? '',
                                    style: TextStyle(
                                      fontWeight: isCurrent
                                          ? FontWeight.bold
                                          : FontWeight.w600,
                                      color: isCurrent
                                          ? AppColors.softPinkDark
                                          : AppColors.darkSlate,
                                      fontSize: 13,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${p['kategori']} • ${p['umur']} • ${p['pendamping']}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  trailing: isCurrent
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: AppColors.softPinkDark,
                                          size: 20,
                                        )
                                      : const Icon(
                                          Icons.chevron_right,
                                          size: 18,
                                          color: Colors.grey,
                                        ),
                                  onTap: () {
                                    _pilihPasien(p);
                                    Navigator.pop(context);
                                  },
                                );
                              },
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

  void _simpanPasienBaru() async {
    if (_namaBaruController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mohon masukkan nama lengkap pasien baru!',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.statusBahayaDark,
        ),
      );
      return;
    }

    final dataPasienDb = {
      'nik': _nikBaruController.text.trim(),
      'nama': _namaBaruController.text.trim(),
      'kategori': _kategoriBaru,
      'gender': _genderBaru,
      'umur': _umurBaruController.text.trim().isNotEmpty
          ? _umurBaruController.text.trim()
          : 'Baru Datang',
      'sub': _pendampingBaruController.text.trim().isNotEmpty
          ? _pendampingBaruController.text.trim()
          : 'Keluarga',
      'detail': '',
      'status': 'Menunggu',
      'alamat': _alamatBaruController.text.trim().isNotEmpty
          ? _alamatBaruController.text.trim()
          : 'Sidogede, Kec. Prembun',
      // Jika GPS tidak diklik, otomatis lempar ke titik pusat Sidogede (-7.7180, 109.7905)
      'latitude': _latitudeBaru ?? -7.7180,
      'longitude': _longitudeBaru ?? 109.7905,
      'is_synced': 0,
    };

    final insertedId = await DatabaseHelper.instance.insertPasien(dataPasienDb);

    if (insertedId != 0 && mounted) {
      final newPatient = {
        'id_lokal': insertedId,
        'nama': _namaBaruController.text.trim(),
        'kategori': _kategoriBaru,
        'gender': _genderBaru,
        'umur': _umurBaruController.text.trim().isNotEmpty
            ? _umurBaruController.text.trim()
            : 'Baru Datang',
        'pendamping': _pendampingBaruController.text.trim().isNotEmpty
            ? _pendampingBaruController.text.trim()
            : 'Keluarga',
        'dataAwal': '',
        'lila': '',
        'alamat': _alamatBaruController.text.trim(),
        'golDarah': _golDarahBaru,
      };

      setState(() {
        _registeredPatients.insert(0, newPatient);
        _selectedPatient = newPatient;
      });

      final int syncedCount = await ApiService.syncDataPasien();
      if (!mounted) return;

      final bool isSyncedNow = syncedCount > 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isSyncedNow
                    ? Icons.cloud_done_rounded
                    : Icons.offline_pin_rounded,
                color: AppColors.limeStart,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isSyncedNow
                      ? 'Pasien baru tersimpan & tersinkron ke server.'
                      : 'Tersimpan di HP (Mode Offline). Siap disinkronisasi.',
                  style: const TextStyle(
                    color: AppColors.onPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            contentPadding: const EdgeInsets.all(24),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Pasien Baru Terdaftar!',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '${newPatient['nama']} (${newPatient['kategori']}) berhasil dicatat di Posyandu Kenanga.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.onSurfaceMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceInput,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.outlineSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryRow(
                        'NIK',
                        _nikBaruController.text.isNotEmpty
                            ? _nikBaruController.text
                            : '-',
                      ),
                      _buildSummaryRow(
                          'Kategori', newPatient['kategori'] as String),
                      _buildSummaryRow(
                          'Pendamping', newPatient['pendamping'] as String),
                      _buildSummaryRow(
                          'Alamat', newPatient['alamat'] as String),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _clearFormBaru();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.onSurface,
                          side: const BorderSide(color: AppColors.outline),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Text(
                          'Pasien Lain',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() {
                            _activeTab = 1;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Catat Tambahan',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
  }

  void _clearFormBaru() {
    _nikBaruController.clear();
    _namaBaruController.clear();
    _tglLahirBaruController.clear();
    _umurBaruController.clear();
    _pendampingBaruController.clear();
    _noHpBaruController.clear();
    _catatanAwalBaruController.clear();
    setState(() {
      _kategoriBaru = 'Balita';
      _genderBaru = 'L';
      _golDarahBaru = 'Belum Tahu';
      _latitudeBaru = null;
      _longitudeBaru = null;
    });
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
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
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _simpanDataTambahan() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.statusNormalDark),
              SizedBox(width: 10),
              Text(
                'Data Disimpan!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data tambahan untuk pasien ${_selectedPatient['nama']} (${_selectedPatient['kategori']}) berhasil dicatat ke sistem Posyandu Kenanga.',
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mintLembut.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.sync, color: AppColors.babyMintDark, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Data terintegrasi ke Rekap Posyandu & ILP Siklus Hidup.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.babyMintDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                ApiService.syncDataPemeriksaan();

                if (widget.isSubPage) {
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.pinkUtama,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Selesai'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          _activeTab == 0
              ? 'Registrasi Pasien Baru'
              : 'Pencatatan Data Tambahan',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 17,
            color: AppThemeColors.darkSlate,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: (widget.isSubPage || Navigator.canPop(context))
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 16,
                  color: AppThemeColors.darkSlate,
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSegmentSwitcher(),
              const SizedBox(height: 18),
              if (_activeTab == 0)
                _buildPasienBaruForm()
              else
                _buildDataTambahanForm(),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          widget.isSubPage ? null : const CustomBottomNavBar(selectedIndex: 1),
    );
  }

  Widget _buildSegmentSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceInput,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = 0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _activeTab == 0
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 16,
                      color: _activeTab == 0
                          ? AppColors.onPrimary
                          : AppColors.onSurfaceMuted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Catat Pasien Baru',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: _activeTab == 0
                              ? AppColors.onPrimary
                              : AppColors.onSurfaceMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = 1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _activeTab == 1
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.assignment_turned_in_outlined,
                      size: 16,
                      color: _activeTab == 1
                          ? AppColors.onPrimary
                          : AppColors.onSurfaceMuted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Data Tambahan',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: _activeTab == 1
                              ? AppColors.onPrimary
                              : AppColors.onSurfaceMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasienBaruForm() {
    return Form(
      key: _formKeyBaru,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBannerBaru(),
          const SizedBox(height: 18),
          _buildKategoriSelectorBaru(),
          const SizedBox(height: 18),
          _buildDataIdentitasCardBaru(),
          const SizedBox(height: 16),
          _buildKontakDomisiliCardBaru(),
          const SizedBox(height: 16),
          _buildCatatanAwalCardBaru(),
          const SizedBox(height: 24),
          _buildSubmitBaruButton(),
          const SizedBox(height: 35),
        ],
      ),
    );
  }

  Widget _buildInfoBannerBaru() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.blushPinkSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: AppColors.onBlush,
            size: 20,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Data pasien baru otomatis tersimpan di perangkat dan siap disinkronkan.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.onBlush,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKategoriSelectorBaru() {
    final List<Map<String, dynamic>> categories = [
      {'label': 'Balita', 'icon': Icons.child_care},
      {'label': 'Ibu Hamil', 'icon': Icons.pregnant_woman},
      {'label': 'Lansia', 'icon': Icons.elderly},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kategori Sasaran ILP',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: categories.map((cat) {
            final bool isSel = _kategoriBaru == cat['label'];
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _kategoriBaru = cat['label'] as String;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isSel ? AppColors.blushGradient : null,
                    color: isSel ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSel ? AppColors.blushPinkDeep : AppColors.outlineSubtle,
                      width: isSel ? 1.5 : 1,
                    ),
                    boxShadow: isSel ? null : AppColors.softShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.surface : AppColors.surfaceInput,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          cat['icon'] as IconData,
                          size: 18,
                          color: isSel
                              ? AppColors.onBlush
                              : AppColors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cat['label'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                          color: AppColors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDataIdentitasCardBaru() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.badge_outlined, color: AppColors.onBlush, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Data Identitas Pasien',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.periwinkleEnd,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.periwinkleStart),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.hub_outlined,
                  color: AppColors.onPeriwinkle,
                  size: 20,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pasien Luar Wilayah / Pindahan?',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        'Tarik otomatis data pasien via 16 digit NIK',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _tarikDataSatuSehat,
                  icon: const Icon(Icons.download_rounded, size: 14),
                  label: const Text(
                    'Tarik Data',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildModernTextField(
            label: 'Nomor Induk Kependudukan (NIK)',
            hint: '16 digit NIK KTP / KIA / KK',
            icon: Icons.credit_card,
            controller: _nikBaruController,
            keyboardType: TextInputType.number,
            maxLength: 16,
          ),
          const SizedBox(height: 14),
          _buildModernTextField(
            label: 'Nama Lengkap Pasien *',
            hint: 'Contoh: Muhammad Rayhan',
            icon: Icons.person_outline,
            controller: _namaBaruController,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildModernTextField(
                  label: 'Usia Pasien',
                  hint: _kategoriBaru == 'Balita'
                      ? 'Contoh: 9 Bulan'
                      : 'Contoh: 28 Tahun',
                  icon: Icons.cake_outlined,
                  controller: _umurBaruController,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jenis Kelamin',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 50,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceInput,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _genderBaru = 'L'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _genderBaru == 'L'
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    'Laki-laki',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _genderBaru == 'L'
                                          ? AppColors.onPrimary
                                          : AppColors.onSurfaceMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _genderBaru = 'P'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _genderBaru == 'P'
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    'Perempuan',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _genderBaru == 'P'
                                          ? AppColors.onPrimary
                                          : AppColors.onSurfaceMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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
            ],
          ),
          const SizedBox(height: 14),
          _buildModernTextField(
            label: _kategoriBaru == 'Balita'
                ? 'Nama Orang Tua / Ibu'
                : (_kategoriBaru == 'Ibu Hamil'
                    ? 'Nama Suami'
                    : 'Nama Kontak Keluarga / Pendamping'),
            hint: 'Contoh: Ibu Ningsih / Bpk. Ridwan',
            icon: Icons.family_restroom,
            controller: _pendampingBaruController,
          ),
        ],
      ),
    );
  }

  Widget _buildKontakDomisiliCardBaru() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppColors.onBlush,
                size: 18,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Alamat Domisili & Kontak',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildModernTextField(
            label: 'Alamat / RT / RW',
            hint: 'Contoh: RT 02 / RW 02, Posyandu Kenanga',
            icon: Icons.home_outlined,
            controller: _alamatBaruController,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outlineSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.my_location_rounded,
                        size: 16, color: AppColors.onLime),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        (_latitudeBaru != null && _longitudeBaru != null)
                            ? 'GPS Terkunci: ${_latitudeBaru!.toStringAsFixed(5)}, ${_longitudeBaru!.toStringAsFixed(5)}'
                            : 'Titik GPS rumah belum diambil (Default: Prembun)',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isGettingLocation ? null : _ambilTitikGps,
                    icon: _isGettingLocation
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onSurface,
                            ),
                          )
                        : const Icon(Icons.gps_fixed, size: 15),
                    label: Text(
                      _isGettingLocation
                          ? 'Mengunci Lokasi GPS...'
                          : 'Ambil Lokasi Rumah Saat Ini (GPS)',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.onSurface,
                      elevation: 0,
                      side: const BorderSide(color: AppColors.outline),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildModernTextField(
            label: 'No. WhatsApp / HP (Opsional)',
            hint: '08xxxxxxxxxx',
            icon: Icons.phone_outlined,
            controller: _noHpBaruController,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          const Text(
            'Golongan Darah',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Belum Tahu', 'A', 'B', 'AB', 'O'].map((gol) {
              final bool isSel = _golDarahBaru == gol ||
                  (_golDarahBaru.startsWith(gol) && gol != 'Belum Tahu');
              return ChoiceChip(
                label: Text(
                  gol,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                selected: isSel,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surfaceInput,
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: isSel ? AppColors.onPrimary : AppColors.onSurface,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9999),
                  side: BorderSide(
                    color: isSel ? AppColors.primary : AppColors.outlineSubtle,
                  ),
                ),
                onSelected: (val) {
                  setState(() {
                    _golDarahBaru = gol;
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCatatanAwalCardBaru() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notes, color: AppColors.onBlush, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Catatan Kondisi Awal Pasien',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _catatanAwalBaruController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText:
                  'Contoh: Riwayat alergi, kondisi rujukan dari puskesmas, atau keluhan pertama kali...',
              hintStyle: const TextStyle(color: AppColors.onSurfaceMuted, fontSize: 12),
              filled: true,
              fillColor: AppColors.surfaceInput,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitBaruButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _simpanPasienBaru,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        child: const Text(
          'Daftarkan Pasien Baru',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLength: maxLength,
          style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceInput),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppColors.onSurfaceMuted,
              fontSize: 13,
            ),
            prefixIcon: Icon(icon, color: AppColors.onSurfaceMuted, size: 18),
            filled: true,
            fillColor: AppColors.surfaceInput,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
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
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataTambahanForm() {
    final String kategori = _selectedPatient['kategori'];

    return Form(
      key: _formKeyTambahan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBanner(),
          const SizedBox(height: 18),
          _buildSelectedPatientCard(),
          const SizedBox(height: 22),
          if (kategori == 'Balita') ...[
            _buildSectionTitle(
              '1. Suplementasi & Imunisasi Lanjutan',
              Icons.medication_outlined,
            ),
            const SizedBox(height: 12),
            _buildBalitaSuplementasiCard(),
            const SizedBox(height: 20),
            _buildSectionTitle(
              '2. Pengukuran Lanjutan & KPSP',
              Icons.straighten,
            ),
            const SizedBox(height: 12),
            _buildBalitaPengukuranCard(),
            const SizedBox(height: 20),
            _buildSectionTitle(
              '3. Pola Asuh & Edukasi Kader',
              Icons.favorite_outline,
            ),
            const SizedBox(height: 12),
            _buildBalitaEdukasiCard(),
          ] else if (kategori == 'Ibu Hamil') ...[
            _buildSectionTitle(
              '1. Suplementasi TTD & Pemeriksaan Fisik',
              Icons.pregnant_woman,
            ),
            const SizedBox(height: 12),
            _buildBumilPemeriksaanCard(),
            const SizedBox(height: 20),
            _buildSectionTitle(
              '2. Skrining Laboratorium Tambahan',
              Icons.science_outlined,
            ),
            const SizedBox(height: 12),
            _buildBumilLabCard(),
            const SizedBox(height: 20),
            _buildSectionTitle(
              '3. Konseling Persalinan (P4K) & PMT',
              Icons.family_restroom,
            ),
            const SizedBox(height: 12),
            _buildBumilP4kCard(),
          ] else ...[
            _buildSectionTitle(
              '1. Skrining Faktor Risiko PTM Tambahan',
              Icons.elderly,
            ),
            const SizedBox(height: 12),
            _buildLansiaSkriningCard(),
            const SizedBox(height: 20),
            _buildSectionTitle(
              '2. Kepatuhan Minum Obat & Kemandirian',
              Icons.health_and_safety_outlined,
            ),
            const SizedBox(height: 12),
            _buildLansiaKemandirianCard(),
            const SizedBox(height: 20),
            _buildSectionTitle(
              '3. Keluhan Fisik & Edukasi Kader',
              Icons.support_agent,
            ),
            const SizedBox(height: 12),
            _buildLansiaEdukasiCard(),
          ],
          const SizedBox(height: 25),
          _buildSubmitButton(),
          const SizedBox(height: 35),
        ],
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blushPinkSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.blushPink),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assignment_turned_in,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kelengkapan Data Pasien (ILP Siklus Hidup)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.onSurface,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Lengkapi suplemen Vit A, obat cacing, imunisasi lanjutan, skrining laboratorium, atau konseling PTM.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedPatientCard() {
    final String nama = _selectedPatient['nama'];
    final String kategori = _selectedPatient['kategori'];
    final String umur = _selectedPatient['umur'];
    final String pendamping = _selectedPatient['pendamping'];
    final String dataAwal = _selectedPatient['dataAwal'];
    final String alamat = _selectedPatient['alamat'];

    final bool isBalita = kategori == 'Balita';
    final bool isBumil = kategori == 'Ibu Hamil';

    final Color badgeBg = isBalita
        ? AppColors.blushPinkSoft
        : (isBumil ? AppColors.periwinkleEnd : AppColors.limeEnd);

    final IconData icon = isBalita
        ? Icons.child_care_rounded
        : (isBumil ? Icons.pregnant_woman_rounded : Icons.elderly_rounded);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineSubtle),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: badgeBg,
                child: Icon(icon, color: AppColors.onSurface, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            nama,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            kategori,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$umur • $pendamping',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.outlineSubtle),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 14,
                  color: AppColors.onSurfaceMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dataAwal.trim().isNotEmpty
                        ? 'Pemeriksaan Awal: $dataAwal\nAlamat: $alamat'
                        : 'Alamat: $alamat',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceMuted,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.onBlush),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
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

  Widget _buildBalitaSuplementasiCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdownField(
            label: 'Pemberian Kapsul Vitamin A',
            value: _vitA,
            items: [
              'Kapsul Biru (100.000 IU) - Bayi 6-11 Bln',
              'Kapsul Merah (200.000 IU) - Balita 12-59 Bln',
              'Sudah Diberikan di Puskesmas',
              'Belum Waktunya / Ditunda',
            ],
            onChanged: (val) => setState(() => _vitA = val!),
          ),
          const SizedBox(height: 16),
          _buildDropdownField(
            label: 'Obat Cacing (Albendazole)',
            value: _obatCacing,
            items: [
              'Diberikan Hari Ini (Sirup)',
              'Diberikan Hari Ini (Tablet Kunyah)',
              'Sudah Diberikan 6 Bulan Lalu',
              'Belum Usia 1 Tahun',
            ],
            onChanged: (val) => setState(() => _obatCacing = val!),
          ),
          const SizedBox(height: 16),
          const Text(
            'Imunisasi Lanjutan / Rutin',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Color(0xFF455A64),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'DPT-HB-Hib Lanjutan',
              'Campak-Rubella (MR)',
              'PCV 3',
              'Polio Tetes (bOPV 4)',
              'IPV 2',
            ].map((imun) {
              final bool isSelected = _imunisasiDipilih.contains(imun);
              return FilterChip(
                label: Text(
                  imun,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                selected: isSelected,
                selectedColor: AppThemeColors.pastelCyan,
                backgroundColor: const Color(0xFFF5F5F5),
                checkmarkColor: AppThemeColors.darkTeal,
                labelStyle: TextStyle(
                  color: isSelected ? AppThemeColors.darkTeal : Colors.black87,
                ),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _imunisasiDipilih.add(imun);
                    } else {
                      _imunisasiDipilih.remove(imun);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBalitaPengukuranCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: 'Lingkar Lengan Atas (LiLA)',
                  controller: _lilaBalitaController,
                  suffix: 'cm',
                  hint: '15.2',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDropdownField(
            label: 'Hasil Kuesioner Pra-Skrining Perkembangan (KPSP)',
            value: _kpspStatus,
            items: [
              'Sesuai Usia Perkembangan',
              'Meragukan (Perlu Stimulasi 2 Minggu)',
              'Penyimpangan (Rujuk ke Puskesmas)',
            ],
            onChanged: (val) => setState(() => _kpspStatus = val!),
          ),
        ],
      ),
    );
  }

  Widget _buildBalitaEdukasiCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdownField(
            label: 'Konsumsi Protein Hewani Harian',
            value: _proteinHewani,
            items: [
              'Tercukupi (Telur & Ikan)',
              'Tercukupi (Daging/Ayam)',
              'Kurang / Jarang Konsumsi',
            ],
            onChanged: (val) => setState(() => _proteinHewani = val!),
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Diberikan PMT Pemulihan Posyandu',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Biskuit / Makanan Tambahan Berbahan Pangan Lokal',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            value: _pmtPemulihanBalita,
            activeThumbColor: AppThemeColors.darkTeal,
            onChanged: (val) => setState(() => _pmtPemulihanBalita = val),
          ),
          const Divider(height: 20),
          const Text(
            'Catatan Konseling Kader',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Color(0xFF455A64),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _catatanKaderController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText:
                  'Tulis pesan edukasi ibu, jadwal imunisasi berikutnya...',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBumilPemeriksaanCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: 'Sisa Tablet Tambah Darah (TTD)',
                  controller: _ttdController,
                  suffix: 'Tablet',
                  hint: '30',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  label: 'Tinggi Fundus Uteri (TFU)',
                  controller: _tfuController,
                  suffix: 'cm',
                  hint: '22',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDropdownField(
            label: 'Gerakan Janin',
            value: _gerakJanin,
            items: [
              'Aktif (≥ 10x per hari)',
              'Kurang Aktif (< 10x per hari - Waspada)',
              'Belum Terasa (Usia < 16 Mgg)',
            ],
            onChanged: (val) => setState(() => _gerakJanin = val!),
          ),
          const SizedBox(height: 16),
          _buildDropdownField(
            label: 'Efek Samping Minum TTD',
            value: _efekSampingTTD,
            items: [
              'Tidak Ada Keluhan',
              'Mual Ringan',
              'Konstipasi / Sembelit',
            ],
            onChanged: (val) => setState(() => _efekSampingTTD = val!),
          ),
        ],
      ),
    );
  }

  Widget _buildBumilLabCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: 'Denyut Jantung Janin (DJJ)',
                  controller: _djjController,
                  suffix: 'x/mnt',
                  hint: '142',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  label: 'Kadar Hemoglobin (Hb)',
                  controller: _hbController,
                  suffix: 'g/dL',
                  hint: '11.8',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDropdownField(
            label: 'Hasil Protein Urine',
            value: _proteinUrine,
            items: [
              'Negatif (-)',
              'Positif 1 (+)',
              'Positif 2 (++) - Rujuk Preeklamsia',
              'Belum Diperiksa Lab',
            ],
            onChanged: (val) => setState(() => _proteinUrine = val!),
          ),
        ],
      ),
    );
  }

  Widget _buildBumilP4kCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Stiker P4K Terpasang di Rumah',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Program Perencanaan Persalinan & Pencegahan Komplikasi',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            value: _stikerP4k,
            activeThumbColor: AppThemeColors.darkTeal,
            onChanged: (val) => setState(() => _stikerP4k = val),
          ),
          const SizedBox(height: 12),
          _buildInputField(
            label: 'Calon Donor Darah Siaga',
            controller: _donorDarahController,
            suffix: '',
            hint: 'Nama & Golongan Darah Calon Donor',
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Mendapatkan PMT Ibu Hamil KEK',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Pemberian Makanan Tambahan jika LiLA < 23.5 cm',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            value: _pmtBumil,
            activeThumbColor: AppThemeColors.darkTeal,
            onChanged: (val) => setState(() => _pmtBumil = val),
          ),
        ],
      ),
    );
  }

  Widget _buildLansiaSkriningCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: 'Lingkar Perut',
                  controller: _lingkarPerutController,
                  suffix: 'cm',
                  hint: '82',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  label: 'Kolesterol Total',
                  controller: _kolesterolController,
                  suffix: 'mg/dL',
                  hint: '175',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: 'Asam Urat',
                  controller: _asamUratController,
                  suffix: 'mg/dL',
                  hint: '5.4',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLansiaKemandirianCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdownField(
            label: 'Tingkat Kemandirian (Indeks Barthel / ADL)',
            value: _kemandirianADL,
            items: [
              'Mandiri Penuh (Skor 20)',
              'Ketergantungan Ringan (Skor 12-19)',
              'Ketergantungan Sedang (Skor 9-11)',
              'Ketergantungan Berat/Total (Skor < 8)',
            ],
            onChanged: (val) => setState(() => _kemandirianADL = val!),
          ),
          const SizedBox(height: 16),
          _buildDropdownField(
            label: 'Kepatuhan Minum Obat Rutin PTM',
            value: _kepatuhanObat,
            items: [
              'Rutin Diminum Tiap Hari',
              'Kadang Lupa / Jarang Minum',
              'Obat Habis Belum Kontrol',
              'Tidak Sedang Terapi Obat',
            ],
            onChanged: (val) => setState(() => _kepatuhanObat = val!),
          ),
        ],
      ),
    );
  }

  Widget _buildLansiaEdukasiCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Keluhan Fisik Saat Ini',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Color(0xFF455A64),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Nyeri Sendi / Pegal',
              'Pusing / Tengkuk Berat',
              'Mata Kabur / Katarak',
              'Sering Kencing Malam Hari',
              'Nafsu Makan Turun',
            ].map((kel) {
              final bool isSelected = _keluhanLansia.contains(kel);
              return FilterChip(
                label: Text(
                  kel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                selected: isSelected,
                selectedColor: AppColors.softCyan,
                backgroundColor: const Color(0xFFF5F5F5),
                checkmarkColor: AppColors.darkTeal,
                labelStyle: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.darkTeal : Colors.black87,
                ),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _keluhanLansia.add(kel);
                    } else {
                      _keluhanLansia.remove(kel);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _buildDropdownField(
            label: 'Tindak Lanjut Kader',
            value: _tindakLanjutLansia,
            items: [
              'Konseling Kader Selesai',
              'Rujuk ke Puskesmas (Pemeriksaan Dokter)',
              'Jadwalkan Kunjungan Rumah (Home Care)',
            ],
            onChanged: (val) => setState(() => _tindakLanjutLansia = val!),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String suffix,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceInput),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.onSurfaceMuted, fontSize: 13),
            suffixText: suffix.isNotEmpty ? suffix : null,
            suffixStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceMuted,
              fontSize: 12,
            ),
            filled: true,
            fillColor: AppColors.surfaceInput,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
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
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final String currentValue = items.contains(value) ? value : items.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceInput,
            borderRadius: BorderRadius.circular(16),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: currentValue,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.onSurfaceMuted,
              ),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurface,
              ),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _simpanDataTambahan,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        child: const Text(
          'Simpan Data Tambahan',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }
}
