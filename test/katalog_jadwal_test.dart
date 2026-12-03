import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sikarir/features/training/data/services/training_class_service.dart';

/// Server palsu: /pelatihan berisi 4 program, /jadwal-pelatihan berisi jadwal di dua halaman.
MockClient _server() {
  return MockClient((req) async {
    if (req.url.path.endsWith('/pelatihan')) {
      return http.Response(
        jsonEncode({
          'data': [
            for (final id in [1, 2, 3, 4]) {'id_pelatihan': id, 'nama_pelatihan': 'Program $id', 'kuota': 20},
          ],
        }),
        200,
      );
    }
    if (req.url.path.endsWith('/jadwal-pelatihan')) {
      final page = req.url.queryParameters['page'] ?? '1';
      final data = page == '1'
          ? [
              // Program 1: jadwal terbaru selesai, tapi ada jadwal tersedia → pakai yang tersedia.
              {'id_jadwal': 11, 'id_pelatihan': 1, 'status': 'selesai', 'tanggal_mulai': '2026-10-01'},
              {'id_jadwal': 12, 'id_pelatihan': 1, 'status': 'tersedia', 'tanggal_mulai': '2027-02-01'},
              // Program 2: hanya jadwal berlangsung.
              {'id_jadwal': 21, 'id_pelatihan': 2, 'status': 'berlangsung', 'tanggal_mulai': '2026-11-21'},
            ]
          : [
              // Program 1: tersedia yang lebih dekat mulai, di halaman 2.
              {'id_jadwal': 13, 'id_pelatihan': 1, 'status': 'tersedia', 'tanggal_mulai': '2027-01-05'},
              // Program 3: tersedia.
              {'id_jadwal': 31, 'id_pelatihan': 3, 'status': 'tersedia', 'tanggal_mulai': '2027-01-10'},
            ];
      return http.Response(
        jsonEncode({
          'data': data,
          'meta': {'current_page': int.parse(page), 'last_page': 2},
        }),
        200,
      );
    }
    return http.Response('{}', 404);
  });
}

void main() {
  test('katalog memakai jadwal tersedia terdekat dan menandai program yang tidak bisa didaftar', () async {
    final katalog = await TrainingClassService(client: _server()).getCatalog('token');
    final byId = {for (final k in katalog) k.id: k};

    expect(byId['1']!.jadwalId, '13');
    expect(byId['1']!.startDate, '2027-01-05');
    expect(byId['1']!.pendaftaranDibuka, isTrue);

    expect(byId['2']!.jadwalId, '21');
    expect(byId['2']!.status, 'berlangsung');
    expect(byId['2']!.pendaftaranDibuka, isFalse);
    expect(byId['2']!.alasanTutup, 'Sedang Berlangsung');

    expect(byId['3']!.jadwalId, '31');
    expect(byId['3']!.pendaftaranDibuka, isTrue);

    // Program tanpa jadwal: id jadwal kosong, bukan id pelatihan.
    expect(byId['4']!.jadwalId ?? '', isEmpty);
    expect(byId['4']!.pendaftaranDibuka, isFalse);
    expect(byId['4']!.alasanTutup, 'Belum Ada Jadwal');
  });
}
