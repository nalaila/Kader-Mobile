import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class ApiResponse<T> {
  final bool isSuccess;
  final int statusCode;
  final T? data;
  final String? message;
  final bool isOfflineFallback;

  const ApiResponse({
    required this.isSuccess,
    required this.statusCode,
    this.data,
    this.message,
    this.isOfflineFallback = false,
  });
}

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final urlString = '${ApiConstants.baseUrl}$cleanEndpoint';
    final uri = Uri.parse(urlString);

    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  Map<String, String> _defaultHeaders([Map<String, String>? customHeaders]) {
    final headers = {
      HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
      HttpHeaders.acceptHeader: 'application/json',
    };
    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }
    return headers;
  }

  /// Eksekusi HTTP GET
  Future<ApiResponse<dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(endpoint, queryParams);
    try {
      if (kDebugMode) {
        debugPrint('[HTTP GET] $uri');
      }

      final response = await _client
          .get(uri, headers: _defaultHeaders(headers))
          .timeout(ApiConstants.timeoutDuration);

      final decoded = _tryDecodeJson(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse(
          isSuccess: true,
          statusCode: response.statusCode,
          data: decoded,
        );
      } else {
        final msg = decoded is Map && decoded['message'] != null
            ? decoded['message'].toString()
            : 'Request gagal dengan status code ${response.statusCode}';
        return ApiResponse(
          isSuccess: false,
          statusCode: response.statusCode,
          message: msg,
          data: decoded,
        );
      }
    } on TimeoutException {
      return const ApiResponse(
        isSuccess: false,
        statusCode: 408,
        message: 'Koneksi ke server timeout (Mode Offline)',
        isOfflineFallback: true,
      );
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        statusCode: 503,
        message: 'Server backend tidak dapat dihubungi (${e.toString()})',
        isOfflineFallback: true,
      );
    }
  }

  /// Eksekusi HTTP POST
  Future<ApiResponse<dynamic>> post(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(endpoint);
    try {
      if (kDebugMode) {
        debugPrint('[HTTP POST] $uri');
      }

      final payload = body != null ? jsonEncode(body) : null;
      final response = await _client
          .post(uri, headers: _defaultHeaders(headers), body: payload)
          .timeout(ApiConstants.timeoutDuration);

      final decoded = _tryDecodeJson(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse(
          isSuccess: true,
          statusCode: response.statusCode,
          data: decoded,
        );
      } else {
        final msg = decoded is Map && decoded['message'] != null
            ? decoded['message'].toString()
            : 'Request gagal dengan status code ${response.statusCode}';
        return ApiResponse(
          isSuccess: false,
          statusCode: response.statusCode,
          message: msg,
          data: decoded,
        );
      }
    } on TimeoutException {
      return const ApiResponse(
        isSuccess: false,
        statusCode: 408,
        message: 'Koneksi ke server timeout (Tersimpan Lokal)',
        isOfflineFallback: true,
      );
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        statusCode: 503,
        message: 'Server backend tidak dapat dihubungi (${e.toString()})',
        isOfflineFallback: true,
      );
    }
  }

  dynamic _tryDecodeJson(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }
}
