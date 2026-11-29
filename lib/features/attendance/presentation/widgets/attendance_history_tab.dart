import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/attendance/data/models/attendance_model.dart';
import 'package:sikarir/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:sikarir/features/attendance/presentation/widgets/attendance_cards.dart';
import 'package:sikarir/features/attendance/utils/attendance_formatters.dart';
import 'package:sikarir/features/auth/presentation/providers/auth_provider.dart';

/// Tab "Riwayat Kehadiran": status kelayakan, filter, dan daftar riwayat per bulan.
class AttendanceHistoryTab extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const AttendanceHistoryTab({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && !provider.historyLoaded) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        // Gagal memuat & belum pernah ada data → error + retry,
        // bukan "Belum ada riwayat".
        if (!provider.historyLoaded && provider.errorMessage != null) {
          return _buildHistoryError(provider.errorMessage!);
        }

        return Column(
          children: [
            _buildEligibilityCard(provider),
            _buildFilterChips(provider),
            Expanded(child: _buildHistoryList(context, provider)),
          ],
        );
      },
    );
  }

  Widget _buildHistoryError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEligibilityCard(AttendanceProvider provider) {
    final hasData = provider.hasAttendanceData;
    final pct = provider.attendancePercentage;
    final isMemenuhi = provider.memenuhiSyarat == true;
    final minPct = provider.minimumPercentage.toStringAsFixed(0);

    final title = !hasData
        ? 'Belum Ada Data Kehadiran'
        : (provider.statusKelayakan?.isNotEmpty == true
              ? '${provider.statusKelayakan} (${pct.toStringAsFixed(0)}%)'
              : (isMemenuhi
                    ? 'Memenuhi Syarat Sertifikasi (${pct.toStringAsFixed(0)}%)'
                    : 'Kehadiran Belum Memenuhi (${pct.toStringAsFixed(0)}%)'));
    final desc = !hasData
        ? 'Status kelayakan akan tampil setelah ada catatan presensi. Syarat minimal kehadiran adalah $minPct%.'
        : (isMemenuhi
              ? 'Tingkat kehadiran Anda memenuhi syarat minimal $minPct% untuk kelulusan dan uji kompetensi BNSP.'
              : 'Syarat minimal kehadiran adalah $minPct% untuk dapat mengikuti ujian sertifikasi.');

    const warnBg = Color(0xFFFFF7ED);
    const warnBorder = Color(0xFFFFEDD5);
    const warnIcon = Color(0xFFEA580C);
    const warnTitle = Color(0xFF9A3412);
    const warnDesc = Color(0xFFC2410C);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isMemenuhi ? AppColors.mintBg : warnBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isMemenuhi ? AppColors.mint : warnBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isMemenuhi ? Colors.white : warnBorder,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isMemenuhi
                  ? Icons.verified_user_rounded
                  : Icons.warning_amber_rounded,
              color: isMemenuhi ? AppColors.mintDark : warnIcon,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isMemenuhi ? AppColors.mintDark : warnTitle,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11,
                    color: isMemenuhi
                        ? AppColors.mintDark.withValues(alpha: 0.8)
                        : warnDesc,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(AttendanceProvider provider) {
    const filters = ['Semua', 'hadir', 'izin', 'sakit', 'alpha'];
    const labels = {
      'Semua': 'Semua',
      'hadir': 'Hadir',
      'izin': 'Izin',
      'sakit': 'Sakit',
      'alpha': 'Alpa',
    };

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final isSelected = provider.selectedFilter == f;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => provider.setFilter(f),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFFF0F4F2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    labels[f] ?? f,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// Daftar riwayat dikelompokkan per bulan, dengan muat-lebih-banyak.
  Widget _buildHistoryList(BuildContext context, AttendanceProvider provider) {
    final items = provider.attendanceList;

    // Susun entri: header bulan (String) + item presensi.
    final entries = <Object>[];
    String? lastMonth;
    for (final item in items) {
      final d = tryParseApiDate(item.date);
      if (d != null) {
        final month = formatMonthYear(d);
        if (month != lastMonth) {
          entries.add(month);
          lastMonth = month;
        }
      }
      entries.add(item);
    }
    final showFooter = provider.hasMore || provider.isLoadingMore;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
            provider.loadMore(context.read<AuthProvider>().user?.token);
          }
          return false;
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount:
              (entries.isEmpty ? 1 : entries.length) + (showFooter ? 1 : 0),
          itemBuilder: (_, i) {
            if (entries.isEmpty && i == 0) {
              return const Padding(
                padding: EdgeInsets.only(top: 64),
                child: Center(
                  child: Text(
                    'Belum ada riwayat presensi.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }
            if (i >= entries.length) {
              return _buildLoadMoreFooter(context, provider);
            }

            final e = entries[i];
            if (e is String) {
              return Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 10),
                child: Text(
                  e,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }
            return AttendanceHistoryCard(item: e as AttendanceItem);
          },
        ),
      ),
    );
  }

  Widget _buildLoadMoreFooter(
    BuildContext context,
    AttendanceProvider provider,
  ) {
    if (provider.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    return Center(
      child: TextButton(
        onPressed: () =>
            provider.loadMore(context.read<AuthProvider>().user?.token),
        child: Text(
          provider.loadMoreFailed
              ? 'Gagal memuat. Ketuk untuk coba lagi'
              : 'Muat riwayat lebih lama',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
