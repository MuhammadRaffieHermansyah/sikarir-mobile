import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/auth/auth.dart';
import 'package:sikarir/features/home/widgets/home_load_error.dart';
import 'package:sikarir/features/training/training.dart';

/// Section jadwal pelatihan terdekat dari TrainingScheduleProvider.
class HomeScheduleSection extends StatelessWidget {
  const HomeScheduleSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = context.watch<TrainingScheduleProvider>();
    final schedules = scheduleProvider.allSchedules;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.textPrimary,
                ),
                SizedBox(width: 6),
                Text(
                  'Jadwal Pelatihan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrainingScheduleScreen(),
                  ),
                );
              },
              child: const Text(
                'Semua Jadwal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mintDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (scheduleProvider.errorMessage != null && schedules.isEmpty)
          HomeLoadError(
            'jadwal pelatihan',
            () => context.read<TrainingScheduleProvider>().fetchSchedules(
              context.read<AuthProvider>().user?.token,
            ),
          )
        else if (schedules.isNotEmpty)
          _ScheduleItemCard(schedules.first)
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.event_available_outlined,
                  color: AppColors.textSecondary,
                  size: 24,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tidak ada sesi pelatihan dalam waktu dekat.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Kartu jadwal sesi pelatihan dengan format tanggal & jam yang dinamis.
class _ScheduleItemCard extends StatelessWidget {
  final TrainingScheduleModel schedule;

  const _ScheduleItemCard(this.schedule);

  @override
  Widget build(BuildContext context) {
    final dateParts = _parseDateParts(schedule.date);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TrainingScheduleScreen()),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            // Date badge
            Container(
              width: 50,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.peachBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.orange.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dateParts['day'] ?? '01',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.peachText,
                    ),
                  ),
                  Text(
                    dateParts['month'] ?? 'SESI',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppColors.peachText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.peachBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 10,
                          color: AppColors.peachText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${schedule.startTime} - ${schedule.endTime} WIB',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.peachText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    schedule.className.isNotEmpty
                        ? schedule.className
                        : schedule.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${schedule.room} • ${schedule.instructor}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper untuk memparsing tanggal dinamis menjadi day dan month singkat
Map<String, String> _parseDateParts(String dateStr) {
  try {
    final parsed = DateTime.tryParse(dateStr);
    if (parsed != null) {
      const months = [
        'JAN',
        'FEB',
        'MAR',
        'APR',
        'MEI',
        'JUN',
        'JUL',
        'AGU',
        'SEP',
        'OKT',
        'NOV',
        'DES',
      ];
      final day = parsed.day.toString().padLeft(2, '0');
      final month = months[parsed.month - 1];
      return {'day': day, 'month': month};
    }
  } catch (_) {}

  final parts = dateStr.trim().split(RegExp(r'[\s\-/]+'));
  if (parts.length >= 2) {
    String day = parts[0];
    String month = parts[1].toUpperCase();
    if (int.tryParse(parts[0]) != null && parts[0].length == 4) {
      day = parts.length >= 3 ? parts[2] : '01';
      final mIdx = int.tryParse(parts[1]);
      if (mIdx != null && mIdx >= 1 && mIdx <= 12) {
        const months = [
          'JAN',
          'FEB',
          'MAR',
          'APR',
          'MEI',
          'JUN',
          'JUL',
          'AGU',
          'SEP',
          'OKT',
          'NOV',
          'DES',
        ];
        month = months[mIdx - 1];
      }
    } else if (month.length > 3) {
      month = month.substring(0, 3);
    }
    return {'day': day.padLeft(2, '0'), 'month': month};
  }

  final now = DateTime.now();
  const months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MEI',
    'JUN',
    'JUL',
    'AGU',
    'SEP',
    'OKT',
    'NOV',
    'DES',
  ];
  return {
    'day': now.day.toString().padLeft(2, '0'),
    'month': months[now.month - 1],
  };
}
