import 'package:flutter_test/flutter_test.dart';
import 'package:sikarir/features/training/data/models/training_class_model.dart';

Map<String, dynamic> kelas(String? status, String? statusJadwal) => {
      'id_kelas': 1,
      'id_jadwal': 1,
      'status': status,
      'jadwal': {
        'id_jadwal': 1,
        'status': statusJadwal,
        'pelatihan': {'nama_pelatihan': 'Desain Grafis'},
      },
    };

void main() {
  group('Status kelas mengikuti jadwal', () {
    test('pendaftaran baru di jadwal tersedia tampil Akan Datang', () {
      expect(TrainingClassModel.fromMap(kelas('terdaftar', 'tersedia')).status, 'akan_datang');
    });

    test('kelas di jadwal berlangsung tampil Berlangsung (bisa presensi)', () {
      expect(TrainingClassModel.fromMap(kelas('terdaftar', 'berlangsung')).status, 'berlangsung');
      expect(TrainingClassModel.fromMap(kelas('aktif', 'berlangsung')).status, 'berlangsung');
    });

    test('jadwal selesai atau peserta lulus tampil Selesai', () {
      expect(TrainingClassModel.fromMap(kelas('aktif', 'selesai')).status, 'selesai');
      expect(TrainingClassModel.fromMap(kelas('lulus', 'berlangsung')).status, 'selesai');
      expect(TrainingClassModel.fromMap(kelas('tidak lulus', 'berlangsung')).status, 'selesai');
    });

    test('tanpa status jadwal memakai status pendaftaran', () {
      expect(TrainingClassModel.fromMap(kelas('terdaftar', null)).status, 'akan_datang');
      expect(TrainingClassModel.fromMap(kelas('aktif', null)).status, 'berlangsung');
      expect(TrainingClassModel.fromMap(kelas('berlangsung', null)).status, 'berlangsung');
    });
  });

  test('progres kelas memakai sesi_selesai dari API', () {
    final item = TrainingClassModel.fromMap({...kelas('aktif', 'berlangsung'), 'sesi_selesai': 4});
    expect(item.completedSessions, 4);
    expect(item.totalSessions, 16);
    expect(item.progress, closeTo(0.25, 0.0001));
  });

  test('tanggal ISO dari API ditampilkan sebagai tanggal saja', () {
    final map = kelas('aktif', 'berlangsung');
    (map['jadwal'] as Map<String, dynamic>)
      ..['tanggal_mulai'] = '2026-09-30T00:00:00.000000Z'
      ..['tanggal_selesai'] = '2026-11-14';
    final item = TrainingClassModel.fromMap(map);
    expect(item.startDate, '2026-09-30');
    expect(item.endDate, '2026-11-14');
  });
}
