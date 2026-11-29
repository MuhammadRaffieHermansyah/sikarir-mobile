import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/core/widgets/blk_header.dart';
import 'package:sikarir/features/attendance/attendance.dart';
import 'package:sikarir/features/auth/auth.dart';
import 'package:sikarir/features/certificate/certificate.dart';
import 'package:sikarir/features/home/widgets/home_greeting.dart';
import 'package:sikarir/features/home/widgets/home_job_section.dart';
import 'package:sikarir/features/home/widgets/home_my_training_section.dart';
import 'package:sikarir/features/home/widgets/home_recommended_section.dart';
import 'package:sikarir/features/home/widgets/home_schedule_section.dart';
import 'package:sikarir/features/home/widgets/home_stats_row.dart';
import 'package:sikarir/features/home/widgets/profile_completion_banner.dart';
import 'package:sikarir/features/job/job.dart';
import 'package:sikarir/features/profile/presentation/providers/peserta_provider.dart';
import 'package:sikarir/features/training/training.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final Function(int)? onSwitchTab;

  const HomePage({
    super.key,
    this.onNotificationTap,
    this.onProfileTap,
    this.onSwitchTab,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAllData();
    });
  }

  /// Memuat seluruh data beranda dari API secara paralel
  Future<void> _refreshAllData() async {
    final token = context.read<AuthProvider>().user?.token;
    await Future.wait([
      context.read<PesertaProvider>().fetchProfile(token),
      context.read<AttendanceProvider>().fetchAttendanceData(token),
      context.read<TrainingClassProvider>().fetchClasses(token),
      context.read<TrainingClassProvider>().fetchCatalog(token),
      context.read<TrainingScheduleProvider>().fetchSchedules(token),
      context.read<JobProvider>().fetchJobs(token),
      context.read<CertificateProvider>().fetchCertificates(token),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            BlkHeader(
              sectionTitle: 'Beranda',
              onNotificationTap: widget.onNotificationTap,
              onProfileTap: widget.onProfileTap,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshAllData,
                color: AppColors.primary,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 4),

                    // Greeting Section (Dibersihkan dari duplikasi ikon lonceng notifikasi)
                    const HomeGreeting(),
                    const SizedBox(height: 12),

                    // Banner Lengkapi Data Diri (tampil jika data diri belum lengkap)
                    const ProfileCompletionBanner(),

                    // Ringkasan Statistik Cepat (4 metrik live dari API)
                    HomeStatsRow(onSwitchTab: widget.onSwitchTab),
                    const SizedBox(height: 20),

                    // Section: Pelatihan Saya (Data live kelas aktif atau ajakan mendaftar)
                    HomeMyTrainingSection(onSwitchTab: widget.onSwitchTab),
                    const SizedBox(height: 20),

                    // Section: Jadwal Pelatihan Terdekat
                    const HomeScheduleSection(),
                    const SizedBox(height: 20),

                    // Section: Rekomendasi Pelatihan (Katalog dari API)
                    HomeRecommendedSection(onSwitchTab: widget.onSwitchTab),
                    const SizedBox(height: 20),

                    // Section: Peluang Kerja Untukmu (Lowongan dari API)
                    HomeJobSection(onSwitchTab: widget.onSwitchTab),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
