import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/training/data/models/training_catalog_model.dart';
import 'package:sikarir/features/training/presentation/pages/my_classes_screen.dart';
import 'package:sikarir/features/training/presentation/providers/training_class_provider.dart';

/// Bar bawah: biaya kursus dan tombol daftar / lihat kelas.
class TrainingBottomActionBar extends StatelessWidget {
  final TrainingCatalogModel? model;
  final String pelatihanId;
  final String jadwalId;
  final VoidCallback onDaftar;

  const TrainingBottomActionBar({
    super.key,
    this.model,
    required this.pelatihanId,
    required this.jadwalId,
    required this.onDaftar,
  });

  @override
  Widget build(BuildContext context) {
    final trainingProvider = context.watch<TrainingClassProvider>();
    final isEnrolled =
        model?.isEnrolled ??
        trainingProvider.isUserEnrolled(pelatihanId, jadwalId);
    final isFull = (model != null && model!.remainingQuota <= 0);
    final isClosed = model != null && !model!.pendaftaranDibuka;
    final isDisabled = isFull || isClosed;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BIAYA KURSUS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '100% GRATIS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.mintDark,
                ),
              ),
              Text(
                'Disubsidi APBN',
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: isEnrolled
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyClassesScreen(),
                          ),
                        );
                      }
                    : (isDisabled ? null : onDaftar),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isEnrolled
                      ? AppColors.mintDark
                      : (isDisabled ? Colors.grey.shade400 : AppColors.primary),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isEnrolled
                          ? Icons.check_circle_rounded
                          : (isDisabled
                                ? Icons.block_rounded
                                : Icons.app_registration_rounded),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEnrolled
                          ? 'Sudah Terdaftar (Lihat Kelas)'
                          : (isClosed
                                ? model!.alasanTutup
                                : (isFull ? 'Kuota Penuh' : 'Daftar Sekarang')),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
