import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/job/data/models/job_model.dart';

/// Lembar detail lowongan. Lowongan hanya informasi: tampilkan detail dan
/// kontak perusahaan, tanpa proses lamaran.
///
/// [openUrl] pembuka tautan WhatsApp; bisa diganti saat pengujian.
void showJobDetailSheet(
  BuildContext context,
  JobVacancyModel job, {
  Future<bool> Function(Uri uri)? openUrl,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (ctx, scrollController) => ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(ctx).viewPadding.bottom + 24,
        ),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            job.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            job.companyName,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          _detailRow(Icons.location_on_outlined, 'Lokasi', job.location),
          _detailRow(Icons.work_outline, 'Tipe', job.type),
          _detailRow(Icons.payments_outlined, 'Gaji', job.salary),
          _detailRow(Icons.calendar_month_outlined, 'Batas', job.deadline),
          const SizedBox(height: 12),
          const Text(
            'Kualifikasi',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            job.qualification,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Deskripsi',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            job.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.mintBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Lowongan ini bersifat informasi. Hubungi perusahaan langsung melalui kontak di bawah.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.mintDark,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (job.contactPhone.isNotEmpty)
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () => _contactCompany(context, job, openUrl),
                icon: const Icon(Icons.phone_outlined, size: 18),
                label: Text('Hubungi ${job.contactPhone}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            )
          else
            const Text(
              'Kontak perusahaan belum dicantumkan.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
        ],
      ),
    ),
  );
}

Widget _detailRow(IconData icon, String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        SizedBox(
          width: 56,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Nomor telepon Indonesia → format wa.me (0812… → 62812…).
String _whatsappNumber(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  return digits.startsWith('0') ? '62${digits.substring(1)}' : digits;
}

Future<void> _contactCompany(
  BuildContext context,
  JobVacancyModel job,
  Future<bool> Function(Uri uri)? openUrl,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final uri = Uri.parse('https://wa.me/${_whatsappNumber(job.contactPhone)}');
  var opened = false;
  try {
    opened = await (openUrl ?? _openExternally)(uri);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'WhatsApp tidak dapat dibuka. Hubungi ${job.contactPhone}.',
        ),
      ),
    );
  }
}

Future<bool> _openExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);
