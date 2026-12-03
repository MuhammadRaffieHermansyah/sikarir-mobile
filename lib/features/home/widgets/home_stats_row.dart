import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/attendance/attendance.dart';
import 'package:sikarir/features/certificate/certificate.dart';
import 'package:sikarir/features/job/job.dart';
import 'package:sikarir/features/training/training.dart';

/// 4 statistik ringkas dengan angka aktual dari provider.
class HomeStatsRow extends StatelessWidget {
  final Function(int)? onSwitchTab;

  const HomeStatsRow({super.key, this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    final trainingClassProvider = context.watch<TrainingClassProvider>();
    final attendanceProvider = context.watch<AttendanceProvider>();
    final certificateProvider = context.watch<CertificateProvider>();
    final jobProvider = context.watch<JobProvider>();

    final myClassesCount = trainingClassProvider.allClasses.length;
    final certCount = certificateProvider.certificates.length;
    final jobsCount = jobProvider.allJobs.length;

    // Presensi persentase dihitung dari data aktual summary
    final attendancePct = attendanceProvider.allAttendanceList.isNotEmpty
        ? '${attendanceProvider.summary.attendancePercentage.toStringAsFixed(0)}%'
        : '0%';

    final stats = [
      {
        'val': myClassesCount.toString().padLeft(2, '0'),
        'label': 'Pelatihan\nDiikuti',
        'color': AppColors.primary,
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MyClassesScreen()),
        ),
      },
      {
        'val': attendancePct,
        'label': 'Presensi\nKelas',
        'color': AppColors.mintDark,
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AttendanceScreen()),
        ),
      },
      {
        'val': certCount.toString().padLeft(2, '0'),
        'label': 'Sertifikat\nResmi',
        'color': AppColors.primary,
        'onTap': () => onSwitchTab?.call(4), // Tab Sertifikat
      },
      {
        'val': jobsCount.toString().padLeft(2, '0'),
        'label': 'Peluang\nKerja',
        'color': AppColors.orange,
        'onTap': () => onSwitchTab?.call(3), // Tab Lowongan
      },
    ];

    return Row(
      children: stats.map((s) {
        return Expanded(
          child: InkWell(
            onTap: s['onTap'] as VoidCallback?,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                children: [
                  Text(
                    s['val'] as String,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: s['color'] as Color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s['label'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
