import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../core/database/database_helper.dart';
import '../../core/network/api_client.dart';
import '../models/pasien_model.dart';
import '../models/pemeriksaan_model.dart';
import 'satu_sehat_service.dart';
import '../../../data/services/sync_service.dart';

class ApiService {
  static const String baseUrl = 'http://10.28.111.4:8000/api';
  static final ApiClient _client = ApiClient();

  static Future<int> syncDataPasien() async {
    int syncedCount = 0;
    try {
      final unsyncedPasien =
          await DatabaseHelper.instance.getUnsyncedData('pasien');
      if (unsyncedPasien.isEmpty) return 0;

      for (final row in unsyncedPasien) {
        final id = row['id'] as int?;
        if (id == null) continue;

        final bodyData = {
          'nik': row['nik'] ?? 'NIK-${DateTime.now().millisecondsSinceEpoch}',
          'nama': row['nama'],
          'kategori': row['kategori'],
          'alamat': row['alamat'] ?? 'Wilayah Kenanga RW 02',
          'jeniskelamin': row['gender'] ?? 'L',
          'nama_ibu': row['sub'],
        };

        try {
          final response = await http
              .post(
                Uri.parse('$baseUrl/pasien'),
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
                body: jsonEncode(bodyData),
              )
              .timeout(const Duration(seconds: 5));

          if (response.statusCode == 200 || response.statusCode == 201) {
            await DatabaseHelper.instance.markAsSynced('pasien', id);
            syncedCount++;
          } else {
            debugPrint('Sync pasien #$id failed: ${response.statusCode}');
          }
        } on SocketException catch (e) {
          debugPrint('Sync connection error: $e');
          break;
        } on http.ClientException catch (e) {
          debugPrint('Sync client error: $e');
          break;
        } catch (e) {
          debugPrint('Sync error: $e');
          break;
        }
      }
    } catch (e) {
      debugPrint('Database access error: $e');
    }
    return syncedCount;
  }

  static Future<int> syncDataPemeriksaan() async {
    int syncedCount = 0;
    try {
      final unsyncedPemeriksaan =
          await DatabaseHelper.instance.getUnsyncedData('pemeriksaan');
      if (unsyncedPemeriksaan.isEmpty) return 0;

      for (final row in unsyncedPemeriksaan) {
        final id = row['id'] as int?;
        if (id == null) continue;

        final bodyData = {
          'pasien_id': row['pasien_id'],
          'berat_badan': row['berat_badan'],
          'tinggi_badan': row['tinggi_badan'],
          'tanggal': row['tanggal'],
        };

        try {
          final response = await http
              .post(
                Uri.parse('$baseUrl/pemeriksaan'),
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
                body: jsonEncode(bodyData),
              )
              .timeout(const Duration(seconds: 5));

          if (response.statusCode == 200 || response.statusCode == 201) {
            await DatabaseHelper.instance.markAsSynced('pemeriksaan', id);
            syncedCount++;
          } else {
            debugPrint('Sync pemeriksaan #$id failed: ${response.statusCode}');
          }
        } on SocketException catch (e) {
          debugPrint('Sync connection error: $e');
          break;
        } on http.ClientException catch (e) {
          debugPrint('Sync client error: $e');
          break;
        } catch (e) {
          debugPrint('Sync error: $e');
          break;
        }
      }
    } catch (e) {
      debugPrint('Database access error: $e');
    }
    return syncedCount;
  }

  static Future<void> syncAll() async {
    await syncDataPasien();
    await syncDataPemeriksaan();
  }

  static Future<bool> isServerOnline() async {
    final response = await _client.get(ApiConstants.health);
    return response.isSuccess;
  }

  static Future<Map<String, dynamic>> login(String nik, String password) async {
    final response = await _client.post(
      ApiConstants.login,
      body: {'nik': nik, 'password': password},
    );

    if (response.isSuccess && response.data is Map) {
      return {
        'success': true,
        'token': response.data['token'] ?? '',
        'user': response.data['user'] ?? {},
        'isOffline': false,
      };
    }

    if (response.isOfflineFallback) {
      return {
        'success': true,
        'token': 'offline-local-token-3305',
        'user': {
          'id': 'kader-01',
          'nik': nik,
          'nama': 'Kader Maya (Offline Mode)',
          'posyandu': 'Posyandu Kenanga (RW 02)',
          'role': 'kader',
        },
        'isOffline': true,
      };
    }

    return {
      'success': false,
      'message': response.message ?? 'Gagal melakukan login',
      'isOffline': false,
    };
  }

  static Future<List<PasienModel>> getPasienList({
    String? kategori,
    String? search,
  }) async {
    final queryParams = <String, String>{};
    if (kategori != null && kategori.isNotEmpty && kategori != 'Semua') {
      queryParams['kategori'] = kategori;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final response = await _client.get(
      ApiConstants.pasien,
      queryParams: queryParams,
    );

    if (response.isSuccess &&
        response.data is Map &&
        response.data['data'] is List) {
      final list = (response.data['data'] as List)
          .map(
            (item) =>
                PasienModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
      return list;
    }

    return _getLocalFallbackPasien();
  }

  static Future<bool> tambahPasien(PasienModel pasien) async {
    final response = await _client.post(
      ApiConstants.pasien,
      body: pasien.toJson(),
    );

    if (response.isSuccess) {
      return true;
    }

    if (response.isOfflineFallback) {
      return true;
    }

    return false;
  }

  static Future<bool> catatPemeriksaan(PemeriksaanModel pemeriksaan) async {
    final response = await _client.post(
      ApiConstants.pemeriksaan,
      body: pemeriksaan.toJson(),
    );

    if (response.isSuccess) {
      return true;
    }

    if (response.isOfflineFallback) {
      pemeriksaan.isSynced = false;
      return true;
    }

    return false;
  }

  static Future<Map<String, dynamic>> syncOfflineData(
    List<Map<String, dynamic>> items,
  ) async {
    await syncAll();

    final response = await _client.post(
      ApiConstants.pemeriksaanSync,
      body: {'items': items},
    );

    if (response.isSuccess && response.data is Map) {
      return {
        'success': true,
        'message': response.data['message'] ?? 'Sinkronisasi berhasil',
        'syncedCount': response.data['syncedCount'] ?? items.length,
        'isOffline': false,
      };
    }

    return {
      'success': false,
      'message': response.message ?? 'Server belum terjangkau',
      'isOffline': true,
    };
  }

  static Future<SatuSehatPatient?> searchSatuSehat(String nik) async {
    final cleanNik = nik.trim().replaceAll(RegExp(r'\D'), '');
    if (cleanNik.length < 16) return null;

    final response = await _client.get(
      ApiConstants.satuSehatSearch,
      queryParams: {'nik': cleanNik},
    );

    if (response.isSuccess &&
        response.data is Map &&
        response.data['data'] is Map) {
      final map = Map<String, dynamic>.from(response.data['data'] as Map);
      return SatuSehatPatient(
        nik: map['nik']?.toString() ?? cleanNik,
        ihsNumber: map['ihsNumber']?.toString() ??
            'IHS-ID-P-${cleanNik.substring(10)}',
        nama: map['nama']?.toString() ?? 'Pasien Terdaftar',
        kategori: map['kategori']?.toString() ?? 'Balita',
        gender: map['gender']?.toString() ?? 'L',
        umur: map['umur']?.toString() ?? '-',
        namaPendamping: map['namaPendamping']?.toString() ?? '-',
        faskesAsal: map['faskesAsal']?.toString() ?? 'Faskes Terdaftar',
        alamatKtp: map['alamatKtp']?.toString() ?? '-',
        detailMedisTerakhir: map['detailMedisTerakhir']?.toString() ??
            'Data riwayat tersinkronisasi',
        isLintasWilayah: map['isLintasWilayah'] == true,
      );
    }

    return SatuSehatService.searchByNikLocal(cleanNik);
  }

  static List<PasienModel> _getLocalFallbackPasien() {
    return [
      PasienModel(
        id: 'p-001',
        nik: '3305123456789012',
        nama: 'Arka Pratama',
        jenisKelamin: 'L',
        usiaBulan: 9,
        namaIbu: 'Ibu Ningsih',
        tanggalLahir: DateTime(2025, 10, 15),
      ),
      PasienModel(
        id: 'p-002',
        nik: '3305124409220001',
        nama: 'Ny. Siti Rahma',
        jenisKelamin: 'P',
        usiaBulan: 336,
        namaIbu: 'Suami: Bpk. Ridwan',
        tanggalLahir: DateTime(1998, 5, 12),
      ),
      PasienModel(
        id: 'p-003',
        nik: '3305121102580004',
        nama: 'Bpk. Supardi',
        jenisKelamin: 'L',
        usiaBulan: 780,
        namaIbu: 'Keluarga: Bpk. Joko',
        tanggalLahir: DateTime(1961, 2, 11),
      ),
    ];
  }
}
