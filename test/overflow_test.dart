import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kader_plus_mobile/presentations/auth/pages/login_page.dart';
import 'package:kader_plus_mobile/presentations/auth/pages/lupa_password_screen.dart';
import 'package:kader_plus_mobile/presentations/home/pages/rekap_screen.dart';
import 'package:kader_plus_mobile/presentations/patients/pages/catat_pasien_baru_screen.dart';
import 'package:kader_plus_mobile/presentations/patients/pages/data_anak_screen.dart';
import 'package:kader_plus_mobile/presentations/patients/pages/pasien_screen.dart';
import 'package:kader_plus_mobile/presentations/profile/pages/profil_screen.dart';

void main() {
  final testSizes = [
    const Size(320, 640), // Compact / iPhone SE / low-end Android
    const Size(360, 800), // Standard Android
    const Size(390, 844), // iPhone 12/13/14
  ];

  for (final size in testSizes) {
    group('Screen Overflow Tests at ${size.width}x${size.height}', () {
      testWidgets('PasienScreen no overflow', (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const MaterialApp(home: PasienScreen()));
        await tester.pumpAndSettle();
      });

      testWidgets('RekapScreen no overflow', (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const MaterialApp(home: RekapScreen()));
        await tester.pumpAndSettle();
      });

      testWidgets('DataAnakScreen no overflow (with long name and UUID)', (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MaterialApp(
            home: DataAnakScreen(
              isDariScan: true,
              nama: 'Pasien Terverifikasi (2145cf38-9fd8-4f13-b0ae-7562cabc4623)',
              kategori: 'Balita',
              nik: '2145cf38-9fd8-4f13-b0ae-7562cabc4623',
              alamat: 'Posyandu Kenanga, RW 02, Desa Prembun',
              gender: 'L',
              umur: '9 Bulan',
              namaIbu: 'Ibu Sasaran Ibu Sasaran Panjang Banget',
            ),
          ),
        );
        await tester.pumpAndSettle();
      });

      testWidgets('CatatScreen no overflow', (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const MaterialApp(home: CatatScreen()));
        await tester.pumpAndSettle();
      });

      testWidgets('ProfilScreen no overflow', (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const MaterialApp(home: ProfilScreen()));
        await tester.pumpAndSettle();
      });

      testWidgets('LoginPage no overflow', (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const MaterialApp(home: LoginPage()));
        await tester.pumpAndSettle();
      });

      testWidgets('LupaPasswordScreen no overflow', (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MaterialApp(home: LupaPasswordScreen()),
        );
        await tester.pumpAndSettle();
      });
    });
  }
}
