import 'package:flutter_test/flutter_test.dart';
import 'package:kader_plus_mobile/data/services/api_service.dart';

void main() {
  test('ApiService can connect to mock REST API server or fallback gracefully', () async {
    final isOnline = await ApiService.isServerOnline();
    expect(isOnline, isA<bool>());

    // Test SATU SEHAT search endpoint (supported both online and local fallback)
    final patient = await ApiService.searchSatuSehat('3302011203230005');
    expect(patient, isNotNull);
    expect(patient!.nik, equals('3302011203230005'));
    expect(patient.nama, equals('Danendra Arya Sena'));
    expect(patient.isLintasWilayah, isTrue);

    if (isOnline) {
      // Test batch sync endpoint when server is reachable
      final syncResult = await ApiService.syncOfflineData([
        {'id_pasien': 'p-001', 'berat_badan': 10.2, 'tinggi_badan': 82.0},
      ]);
      expect(syncResult['success'], isTrue);
      expect(syncResult['syncedCount'], equals(1));
    }
  });
}
