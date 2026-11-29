import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/auth/auth.dart';
import 'package:sikarir/features/home/widgets/home_load_error.dart';
import 'package:sikarir/features/home/widgets/home_active_class_card.dart';
import 'package:sikarir/features/training/training.dart';

/// Section Pelatihan Saya: kelas aktif peserta atau ajakan mendaftar pelatihan.
class HomeMyTrainingSection extends StatelessWidget {
  final Function(int)? onSwitchTab;

  const HomeMyTrainingSection({super.key, this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    final trainingProvider = context.watch<TrainingClassProvider>();
    final classes = trainingProvider.allClasses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
                SizedBox(width: 6),
                Text(
                  'Pelatihan Saya',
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
                  MaterialPageRoute(builder: (_) => const MyClassesScreen()),
                );
              },
              child: Text(
                classes.isNotEmpty
                    ? 'Lihat Semua (${classes.length})'
                    : 'Semua Kelas',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mintDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (trainingProvider.isLoading && classes.isEmpty)
          Container(
            height: 140,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const CircularProgressIndicator(color: AppColors.primary),
          )
        else if (trainingProvider.errorMessage != null && classes.isEmpty)
          HomeLoadError(
            'pelatihan Anda',
            () => context.read<TrainingClassProvider>().fetchClasses(
              context.read<AuthProvider>().user?.token,
            ),
          )
        else if (classes.isNotEmpty)
          HomeActiveClassCard(
            classes.firstWhere(
              (c) => c.status == 'berlangsung',
              orElse: () => classes.first,
            ),
          )
        else
          _EmptyTrainingCard(onSwitchTab: onSwitchTab),
      ],
    );
  }
}

/// Tampilan jika peserta belum terdaftar di kelas manapun.
class _EmptyTrainingCard extends StatelessWidget {
  final Function(int)? onSwitchTab;

  const _EmptyTrainingCard({this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.mintBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.school_outlined,
              color: AppColors.mintDark,
              size: 28,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Belum Ada Pelatihan Aktif',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tingkatkan keahlian kerja bersertifikasi BNSP dengan mendaftar pelatihan kejuruan di BLK Jember.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              onSwitchTab?.call(1); // Pindah ke tab Pelatihan
            },
            icon: const Icon(Icons.search_rounded, size: 15),
            label: const Text(
              'Jelajahi Pelatihan',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
