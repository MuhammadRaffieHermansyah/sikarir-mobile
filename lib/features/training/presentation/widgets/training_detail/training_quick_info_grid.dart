import 'package:flutter/material.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/training/data/models/training_catalog_model.dart';

/// Grid 2x2 info cepat: durasi, kuota, lokasi, sertifikasi.
class TrainingQuickInfoGrid extends StatelessWidget {
  final TrainingCatalogModel? model;
  final String duration;
  final String quota;
  final String location;
  final String certification;

  const TrainingQuickInfoGrid({
    super.key,
    this.model,
    required this.duration,
    required this.quota,
    required this.location,
    required this.certification,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = model?.remainingQuota ?? 4;
    final total = model?.quota ?? 20;
    final filled = model?.enrolledCount ?? 16;
    final progress = total > 0 ? (filled / total).clamp(0.0, 1.0) : 0.8;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _InfoBox(
                icon: Icons.timer_outlined,
                iconColor: AppColors.mintDark,
                iconBg: AppColors.mintBg,
                label: 'DURASI KURSUS',
                value: duration,
                subvalue: 'Intensif Standar SKKNI',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _InfoBox(
                icon: Icons.groups_outlined,
                iconColor: AppColors.orangeText,
                iconBg: AppColors.orangeLight,
                label: 'KUOTA TERISI',
                tag: 'Sisa $remaining',
                value: quota,
                progress: progress,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _InfoBox(
                icon: Icons.location_on_outlined,
                iconColor: AppColors.primary,
                iconBg: AppColors.mintBg,
                label: 'LOKASI BENGKEL',
                value: location.split(',').first,
                subvalue: location.contains(',')
                    ? location.split(',').last.trim()
                    : 'BLK Resmi',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _InfoBox(
                icon: Icons.military_tech_outlined,
                iconColor: AppColors.mintDark,
                iconBg: AppColors.mintBg,
                label: 'SERTIFIKASI',
                value: certification,
                subvalue: 'Standar Industri',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String? subvalue;
  final String? tag;
  final double? progress;

  const _InfoBox({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    this.subvalue,
    this.tag,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              if (tag != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tag!,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mintDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subvalue != null) ...[
            const SizedBox(height: 2),
            Text(
              subvalue!,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (progress != null) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress!,
                backgroundColor: AppColors.cardBorder,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primary,
                ),
                minHeight: 4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
