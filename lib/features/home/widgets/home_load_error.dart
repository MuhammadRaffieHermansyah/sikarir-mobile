import 'package:flutter/material.dart';
import 'package:sikarir/core/constants/app_theme.dart';

/// Kartu "gagal memuat" untuk satu bagian beranda, agar kegagalan server tidak
/// tampil sebagai "belum ada data".
class HomeLoadError extends StatelessWidget {
  final String bagian;
  final VoidCallback onRetry;

  const HomeLoadError(this.bagian, this.onRetry, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: Colors.red.shade400, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Gagal memuat $bagian. Periksa koneksi ke server.',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: const Text(
              'Coba lagi',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
