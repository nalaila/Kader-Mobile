import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/database/database_helper.dart';

class SyncResult {
  final bool success;
  final String message;
  final int syncedCount;

  SyncResult({
    required this.success,
    required this.message,
    this.syncedCount = 0,
  });
}

class SyncService {
  static final SyncService instance = SyncService._internal();
  SyncService._internal();

  static const String baseUrl = 'http://10.28.111.4:8000/api';

  final ValueNotifier<bool> isSyncingNotifier = ValueNotifier<bool>(false);

  void startListening() {}

  Future<int> getPendingCount() async {
    final db = DatabaseHelper.instance;
    final unsyncedList = await db.getUnsyncedData('pasien');
    return unsyncedList.length;
  }

  Future<SyncResult> syncNow() async {
    if (isSyncingNotifier.value) {
      return SyncResult(
        success: false,
        message: 'Sinkronisasi sedang berjalan...',
      );
    }

    isSyncingNotifier.value = true;
    try {
      return await syncPasien();
    } finally {
      isSyncingNotifier.value = false;
    }
  }

  static Future<SyncResult> syncPasien() async {
    try {
      final db = DatabaseHelper.instance;
      final unsyncedList = await db.getUnsyncedData('pasien');

      if (unsyncedList.isEmpty) {
        return SyncResult(
          success: true,
          message: 'Semua data sudah tersinkronkan.',
          syncedCount: 0,
        );
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl/sync-pasien'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'data': unsyncedList}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List syncedIds = body['synced_ids'] ?? [];

        for (final id in syncedIds) {
          await db.markAsSynced('pasien', id as int);
        }

        return SyncResult(
          success: true,
          message: body['message'] ??
              '${syncedIds.length} data berhasil disinkronkan!',
          syncedCount: syncedIds.length,
        );
      } else {
        return SyncResult(
          success: false,
          message: 'Server menolak (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      return SyncResult(
        success: false,
        message: 'Gagal terhubung ke server: $e',
      );
    }
  }
}
