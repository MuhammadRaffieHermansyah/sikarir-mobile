import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sikarir/core/constants/api_constants.dart';
import 'package:sikarir/features/job/data/models/job_model.dart';

/// Exception khusus saat API tidak dapat dijangkau (fallback ke data lokal)
class JobApiException implements Exception {
  final String message;
  const JobApiException(this.message);
  @override
  String toString() => message;
}

class JobService {
  final http.Client client;

  JobService({http.Client? client}) : client = client ?? http.Client();

  Map<String, String> _headers([String? token]) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Mengambil daftar lowongan dari API.
  /// - Jika API berhasil (200) dan mengembalikan data → return list dari API.
  /// - Jika API gagal / timeout / response kosong → throw [JobApiException]
  ///   sehingga caller (repository/provider) bisa handle (misal tampilkan error
  ///   atau pakai fallback lokal sesuai kebutuhan).
  Future<List<JobVacancyModel>> getJobs([String? token]) async {
    try {
      final response = await client
          .get(
            Uri.parse(ApiConstants.lowongan),
            headers: _headers(token),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List list = decoded is List
            ? decoded
            : (decoded['data'] is List
                ? decoded['data']
                : (decoded['lowongan'] is List ? decoded['lowongan'] : []));

        if (list.isNotEmpty) {
          if (kDebugMode) {
            debugPrint('JobService: Berhasil ambil ${list.length} lowongan dari API.');
          }
          return list
              .map((e) => JobVacancyModel.fromMap(e as Map<String, dynamic>))
              .toList();
        }

        // Response 200 tapi data kosong → kembalikan list kosong (bukan fallback)
        return [];
      }

      // Status code bukan 200
      throw JobApiException(
        'Gagal memuat lowongan (HTTP ${response.statusCode}). Silakan coba lagi.',
      );
    } on JobApiException {
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('JobService.getJobs error: $e');
      }
      throw const JobApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    }
  }
}
