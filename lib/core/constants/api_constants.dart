import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  static const int port = 8000;

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$port';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.28.111.8:$port';
      }
    } catch (_) {}
    return 'http://localhost:$port';
  }

  static const String health = '/api/health';
  static const String login = '/api/auth/login';
  static const String pasien = '/api/pasien';
  static const String pemeriksaan = '/api/pemeriksaan';
  static const String pemeriksaanSync = '/api/pemeriksaan/sync';
  static const String satuSehatSearch = '/api/satusehat/search';
  static const String rekapToday = '/api/rekap/today';

  static const Duration timeoutDuration = Duration(seconds: 12);
}
