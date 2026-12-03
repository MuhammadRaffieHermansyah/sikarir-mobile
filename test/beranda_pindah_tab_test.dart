import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:sikarir/features/certificate/presentation/providers/certificate_provider.dart';
import 'package:sikarir/features/home/widgets/home_job_section.dart';
import 'package:sikarir/features/home/widgets/home_stats_row.dart';
import 'package:sikarir/features/job/presentation/providers/job_provider.dart';
import 'package:sikarir/features/training/presentation/providers/training_class_provider.dart';

/// Indeks tab di MainNavigationScreen (main.dart):
/// 0 Beranda, 1 Pelatihan, 2 Presensi, 3 Lowongan, 4 Sertifikat, 5 Profil.
const _tabLowongan = 3;
const _tabSertifikat = 4;

Widget _bungkus(Widget child) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TrainingClassProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => CertificateProvider()),
        ChangeNotifierProvider(create: (_) => JobProvider()),
      ],
      child: MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

void main() {
  group('Beranda pindah ke tab yang benar', () {
    testWidgets('kartu Sertifikat membuka tab Sertifikat', (tester) async {
      int? tab;
      await tester.pumpWidget(_bungkus(HomeStatsRow(onSwitchTab: (i) => tab = i)));

      await tester.tap(find.text('Sertifikat\nResmi'));
      expect(tab, _tabSertifikat);
    });

    testWidgets('kartu Peluang Kerja membuka tab Lowongan', (tester) async {
      int? tab;
      await tester.pumpWidget(_bungkus(HomeStatsRow(onSwitchTab: (i) => tab = i)));

      await tester.tap(find.text('Peluang\nKerja'));
      expect(tab, _tabLowongan);
    });

    testWidgets('"Pusat Karir" di bagian lowongan membuka tab Lowongan', (tester) async {
      int? tab;
      await tester.pumpWidget(_bungkus(HomeJobSection(onSwitchTab: (i) => tab = i)));

      await tester.tap(find.text('Pusat Karir'));
      expect(tab, _tabLowongan);
    });
  });
}
