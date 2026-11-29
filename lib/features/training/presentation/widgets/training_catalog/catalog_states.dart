import 'package:flutter/material.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/training/presentation/providers/training_class_provider.dart';

/// Kartu gagal memuat katalog, dengan tombol coba lagi.
class CatalogErrorCard extends StatelessWidget {
  final TrainingClassProvider provider;
  final VoidCallback onRetry;

  const CatalogErrorCard({
    super.key,
    required this.provider,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: Colors.red, size: 40),
          const SizedBox(height: 12),
          const Text(
            'Gagal Memuat Data Pelatihan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            provider.catalogError ?? 'Terjadi kesalahan atau koneksi terputus. Silakan coba lagi beberapa saat.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Coba Lagi Beberapa Saat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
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

/// Tampilan saat pencarian/filter katalog tidak menemukan pelatihan.
class CatalogEmptyState extends StatelessWidget {
  final TrainingClassProvider provider;
  final TextEditingController searchController;

  const CatalogEmptyState({
    super.key,
    required this.provider,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 30),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: AppColors.textMuted,
            size: 48,
          ),
          const SizedBox(height: 12),
          const Text(
            'Pelatihan Tidak Ditemukan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tidak ada pelatihan yang cocok dengan filter atau kata kunci pencarian Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              searchController.clear();
              provider.setSearchQuery('');
              provider.setCatalogFilter('Semua');
            },
            child: const Text('Reset Pencarian & Filter'),
          ),
        ],
      ),
    );
  }
}
