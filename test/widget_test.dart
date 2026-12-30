import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kader_plus_mobile/main.dart';
import 'package:kader_plus_mobile/presentations/auth/pages/login_page.dart';
import 'package:kader_plus_mobile/presentations/home/pages/beranda_screen.dart';
import 'package:kader_plus_mobile/presentations/patients/pages/data_anak_screen.dart';
import 'package:kader_plus_mobile/presentations/profile/pages/profil_screen.dart';
import 'package:kader_plus_mobile/presentations/patients/pages/catat_pasien_baru_screen.dart';
import 'package:kader_plus_mobile/presentations/patients/pages/pasien_screen.dart';
import 'package:kader_plus_mobile/presentations/qr/pages/scan_qr_screen.dart';
import 'package:kader_plus_mobile/presentations/widgets/satu_sehat_search_sheet.dart';
import 'package:kader_plus_mobile/presentations/home/pages/rekap_screen.dart';

void main() {
  testWidgets('App smoke test loads LoginPage', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('BerandaScreen renders without overflow on 360px width screen',
      (WidgetTester tester) async {
    // Set typical compact Android screen size (360 x 780)
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: BerandaScreen(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify critical elements are rendered
    expect(find.text('Posyandu Kenanga'), findsOneWidget);
    expect(find.textContaining('Kader Maya'), findsOneWidget);
    expect(find.text('Ringkasan Hari Ini'), findsOneWidget);
    expect(find.text('Hadir Hari Ini'), findsOneWidget);
    expect(find.text('Indikasi Risiko'), findsOneWidget);
    expect(find.text('Sasaran ILP'), findsOneWidget);
    expect(find.text('Pemeriksaan Terbaru'), findsOneWidget);
    expect(find.text('Aksi Kilat Kader'), findsNothing);
  });

  testWidgets(
      'BerandaScreen renders without overflow on ultra-compact 320px screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: BerandaScreen(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Posyandu Kenanga'), findsOneWidget);
    expect(find.textContaining('Kader Maya'), findsOneWidget);
  });

  testWidgets('PasienScreen renders and switches categories cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PasienScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Data Sasaran'), findsOneWidget);
    expect(find.byIcon(Icons.file_download_outlined), findsOneWidget);
    expect(find.textContaining('Hari Ini'), findsWidgets);
  });

  testWidgets('CatatScreen renders both Pasien Baru and Data Tambahan tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CatatScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Registrasi Pasien Baru'), findsOneWidget);
    expect(find.text('Catat Pasien Baru'), findsOneWidget);
    expect(find.text('Data Tambahan'), findsOneWidget);
  });

  testWidgets('ScanQRScreen renders camera reticle and manual search button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ScanQRScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Scan QR Code'), findsOneWidget);
    expect(find.text('Input Manual / Cari Nama Pasien'), findsOneWidget);
  });

  test(
      'QrValidator blocks QRIS, URLs, retail barcodes, and accepts valid Posyandu UUIDs',
      () {
    // QRIS standard payloads
    const qrisSample1 =
        '00020101021126590014ID.LINKAJA.WWW0118936009110021006596';
    const qrisSample2 =
        '00020101021226670016ID.CO.QRIS.WWW0215ID10200210065960303UMI';
    expect(QrValidator.isNonPosyanduPayload(qrisSample1), isTrue);
    expect(QrValidator.isNonPosyanduPayload(qrisSample2), isTrue);
    expect(QrValidator.isQrisOrPaymentCode(qrisSample1), isTrue);

    // Web URLs
    expect(QrValidator.isNonPosyanduPayload('https://posyandu.kemkes.go.id'),
        isTrue);
    expect(QrValidator.isNonPosyanduPayload('http://example.com'), isTrue);

    // Retail barcodes (EAN-13, EAN-8)
    expect(QrValidator.isNonPosyanduPayload('8999999123456'), isTrue);
    expect(QrValidator.isNonPosyanduPayload('12345678'), isTrue);

    // WiFi & Contacts
    expect(QrValidator.isNonPosyanduPayload('WIFI:S:PosyanduWiFi;P:12345678;;'),
        isTrue);
    expect(
        QrValidator.isNonPosyanduPayload('BEGIN:VCARD\nFN:John Doe\nEND:VCARD'),
        isTrue);

    // Valid Posyandu UUIDs (Seto Rawon's UUID)
    const validUuid = '2145cf38-9fd8-4f13-b0ae-7562cabc4623';
    expect(QrValidator.isNonPosyanduPayload(validUuid), isFalse);
    expect(QrValidator.isValidPosyanduFormat(validUuid), isTrue);

    // Valid 16-digit NIK
    const validNik = '3305012345678901';
    expect(QrValidator.isNonPosyanduPayload(validNik), isFalse);
    expect(QrValidator.isValidPosyanduFormat(validNik), isTrue);
  });

  testWidgets('ProfilScreen renders profile card and menu items',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ProfilScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profil'), findsWidgets);
    expect(find.text('Maya'), findsOneWidget);
    expect(find.text('Detail Akun'), findsOneWidget);
  });

  testWidgets('DataAnakScreen renders growth chart and ILP examination buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DataAnakScreen(
          isDariScan: false,
          nama: 'Arka Pratama',
          kategori: 'Balita',
          umur: '9 Bulan',
          gender: 'L',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arka Pratama'), findsOneWidget);
    expect(find.text('Grafik Pertumbuhan KMS'), findsOneWidget);
    expect(find.text('Simpan Data Pemeriksaan'), findsOneWidget);
  });

  testWidgets(
      'DataAnakScreen shows empty states for new patient without prior visits',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DataAnakScreen(
          isDariScan: false,
          nama: 'Pasien Baru Balita',
          kategori: 'Balita',
          umur: 'Baru Datang',
          gender: 'L',
          isPasienBaru: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grafik Belum Tersedia (Pasien Baru)'), findsOneWidget);
    expect(find.text('Belum Ada Riwayat Kunjungan'), findsOneWidget);
    expect(find.text('0 Kunjungan (Pasien Baru)'), findsOneWidget);
    expect(find.text('Pemeriksaan Perdana'), findsOneWidget);
  });

  testWidgets(
      'DataAnakScreen renders SATU SEHAT lintas wilayah banner and origin faskes',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DataAnakScreen(
          isDariScan: false,
          nama: 'Danendra Arya Sena',
          kategori: 'Balita',
          umur: '18 Bulan',
          gender: 'L',
          namaIbu: 'Ibu Retno Lestari',
          alamat: 'RT 03 / RW 04, Purwokerto Timur',
          nik: '3302011203230005',
          faskesAsal:
              'Posyandu Mawar 3, Puskesmas Purwokerto Timur, Kab. Banyumas',
          isLintasWilayah: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Danendra Arya Sena'), findsOneWidget);
    expect(find.text('PASIEN LINTAS WILAYAH'), findsOneWidget);
    expect(find.textContaining('Banyumas'), findsWidgets);
    expect(find.textContaining('3302011203230005'), findsWidgets);
  });

  testWidgets('SatuSehatSearchSheet searches cross-facility patient by NIK',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SatuSehatSearchSheet(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PENCARIAN NIK'), findsOneWidget);
    expect(find.text('Cari NIK'), findsOneWidget);

    // Enter 16-digit NIK of Banyumas patient
    await tester.enterText(find.byType(TextField), '3302011203230005');
    await tester.tap(find.text('Cari NIK'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Danendra Arya Sena'), findsOneWidget);
    expect(find.text('TERVERIFIKASI'), findsOneWidget);
    expect(find.text('LINTAS WILAYAH'), findsOneWidget);
    expect(find.text('Tambahkan Catatan Pemeriksaan di Sini'), findsOneWidget);
  });

  testWidgets('RekapScreen renders Sasaran and Indikasi Risiko modal sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RekapScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify new Stitch RekapScreen layout and Indikasi Risiko modal sheet
    expect(find.text('Rekap Posyandu'), findsOneWidget);
    expect(find.text('Target Kehadiran'), findsOneWidget);
    expect(find.text('Indikasi Risiko'), findsOneWidget);
    expect(find.textContaining('Sasaran'), findsWidgets);

    // Tap Indikasi Risiko pill to open bottom sheet
    await tester.tap(find.text('Indikasi Risiko'));
    await tester.pumpAndSettle();

    // Verify bottom sheet content
    expect(find.text('Sasaran Terindikasi Risiko'), findsOneWidget);
    expect(find.text('Rafi Pratama'), findsWidgets);
    expect(find.text('Ny. Fitri Handayani'), findsWidgets);
    expect(find.text('Bpk. Harun Al-Rasyid'), findsWidgets);
    expect(find.text('BB Tidak Naik (2T)'), findsWidgets);
    expect(find.text('Bumil KEK'), findsWidgets);
    expect(find.text('Hipertensi & GDS Tinggi'), findsWidgets);

    // Filter category chips inside risk modal (Balita sendiri, Bumil sendiri, Lansia sendiri)
    expect(find.text('Balita (1)'), findsOneWidget);
    expect(find.text('Ibu Hamil (1)'), findsOneWidget);
    expect(find.text('Lansia (1)'), findsOneWidget);

    await tester.tap(find.text('Balita (1)'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Rafi Pratama'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Bpk. Harun Al-Rasyid'),
      ),
      findsNothing,
    );

    await tester.ensureVisible(find.text('Lansia (1)'));
    await tester.tap(find.text('Lansia (1)'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Bpk. Harun Al-Rasyid'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Rafi Pratama'),
      ),
      findsNothing,
    );
  });

  testWidgets('PasienScreen renders sort bar and opens sort modal sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PasienScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify sort bar is rendered
    expect(find.textContaining('Menampilkan'), findsOneWidget);
    expect(find.text('Terbaru'), findsOneWidget);

    // Tap sort button
    await tester.tap(find.text('Terbaru'));
    await tester.pumpAndSettle();

    // Verify sort modal options are visible
    expect(find.text('Urutkan Data Sasaran'), findsOneWidget);
    expect(find.text('Terbaru ke Terlama'), findsOneWidget);
    expect(find.text('Terlama ke Terbaru'), findsOneWidget);
    expect(find.text('Nama Sasaran (A - Z)'), findsOneWidget);
    expect(find.text('Nama Sasaran (Z - A)'), findsOneWidget);
    expect(find.text('Prioritas Menunggu'), findsOneWidget);

    // Tap Nama Sasaran (A - Z)
    await tester.tap(find.text('Nama Sasaran (A - Z)'));
    await tester.pumpAndSettle();

    // Sort button now shows Nama (A-Z)
    expect(find.text('Nama (A-Z)'), findsOneWidget);
  });

  testWidgets('DataAnakScreen share button opens WhatsApp share modal',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DataAnakScreen(
          isDariScan: false,
          nama: 'Arka Pratama',
          umur: '9 Bulan',
          gender: 'L',
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Find and tap share icon in AppBar
    final shareFinder = find.byIcon(Icons.share_outlined);
    expect(shareFinder, findsOneWidget);
    await tester.tap(shareFinder);
    await tester.pumpAndSettle();

    // Verify share bottom sheet modal contents
    expect(find.text('Bagikan Hasil Pemeriksaan'), findsOneWidget);
    expect(find.text('Pratinjau Pesan WhatsApp:'), findsOneWidget);
    expect(find.textContaining('HASIL PEMERIKSAAN POSYANDU KENANGA'),
        findsOneWidget);
    expect(find.text('Salin Teks'), findsOneWidget);
    expect(find.text('Kirim ke WA'), findsOneWidget);
  });

  testWidgets('BerandaScreen notification bell opens notification modal sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: BerandaScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final bellFinder = find.byIcon(Icons.notifications_none_rounded);
    expect(bellFinder, findsOneWidget);
    await tester.tap(bellFinder);
    await tester.pumpAndSettle();

    expect(find.text('Pemberitahuan & Pengingat'), findsOneWidget);
    expect(find.textContaining('Alert Risiko: Rafi Pratama'), findsOneWidget);
  });

  testWidgets('PasienScreen export icon opens export modal and selects Balita',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PasienScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final exportFinder = find.byIcon(Icons.file_download_outlined);
    expect(exportFinder, findsOneWidget);
    await tester.tap(exportFinder);
    await tester.pumpAndSettle();

    expect(find.text('Ekspor Laporan Posyandu'), findsOneWidget);
    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.textContaining('Balita (')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.textContaining('Ibu Hamil (')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.textContaining('Lansia (')), findsOneWidget);
    expect(find.text('Format PDF (.pdf)'), findsOneWidget);
    expect(find.text('Excel / CSV (.csv)'), findsOneWidget);
    expect(find.text('Unduh Dokumen Sekarang'), findsOneWidget);

    // Tap Balita filter option
    await tester.tap(find.descendant(of: sheet, matching: find.textContaining('Balita (')));
    await tester.pumpAndSettle();

    expect(find.textContaining('data Balita'), findsOneWidget);
  });

  testWidgets('BerandaScreen patient card tap navigates to DataAnakScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: BerandaScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final arkaFinder = find.text('Arka Pratama');
    expect(arkaFinder, findsOneWidget);

    await tester.scrollUntilVisible(
      arkaFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(arkaFinder);
    await tester.pumpAndSettle();

    expect(find.byType(DataAnakScreen), findsOneWidget);
  });

  testWidgets(
      'BerandaScreen notification bell item tap navigates to RekapScreen risk sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: BerandaScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final bellFinder = find.byIcon(Icons.notifications_none_rounded);
    await tester.tap(bellFinder);
    await tester.pumpAndSettle();

    final alertFinder = find.textContaining('Alert Risiko: Rafi Pratama');
    expect(alertFinder, findsOneWidget);

    await tester.tap(alertFinder);
    await tester.pumpAndSettle();

    expect(find.byType(RekapScreen), findsOneWidget);
  });

  testWidgets('DataAnakScreen bottom action button scrolls to input form',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: DataAnakScreen(isDariScan: false),
      ),
    );
    await tester.pumpAndSettle();

    final buttonFinder = find.text('Entri Penimbangan Baru (Kader)');
    await tester.scrollUntilVisible(
      buttonFinder,
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(buttonFinder, findsOneWidget);
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();

    expect(find.textContaining('Formulir entri pemeriksaan aktif'),
        findsOneWidget);
  });

  testWidgets('DataAnakScreen allows editing patient name and switching gender',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: DataAnakScreen(
            isDariScan: false, nama: 'Arka Pratama', gender: 'L'),
      ),
    );
    await tester.pumpAndSettle();

    final editBtn = find.text('Ubah Data / Gender Pasien');
    expect(editBtn, findsOneWidget);
    await tester.tap(editBtn);
    await tester.pumpAndSettle();

    expect(find.text('Ubah Data Pasien'), findsOneWidget);
    expect(find.text('Perempuan (P)'), findsOneWidget);

    // Switch gender to Perempuan
    await tester.tap(find.text('Perempuan (P)'));
    await tester.pumpAndSettle();

    // Save changes
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    // Verify tag updated to Perempuan
    expect(find.textContaining('Perempuan'), findsOneWidget);
  });

  testWidgets('PasienScreen card shows Ubah button and opens edit modal', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: PasienScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final ubahBtn = find.text('Ubah').first;
    expect(ubahBtn, findsOneWidget);
    await tester.tap(ubahBtn);
    await tester.pumpAndSettle();

    expect(find.text('Ubah Data Pasien'), findsOneWidget);
    expect(find.text('Jenis Kelamin (Gender) *'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsOneWidget);
  });
}
