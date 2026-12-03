import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/auth/presentation/providers/auth_provider.dart';
import 'package:sikarir/features/profile/presentation/providers/peserta_provider.dart';
import 'package:sikarir/features/training/data/models/training_catalog_model.dart';
import 'package:sikarir/features/training/presentation/pages/my_classes_screen.dart';
import 'package:sikarir/features/training/presentation/providers/training_class_provider.dart';
import 'package:sikarir/features/training/presentation/widgets/training_detail/enrollment_sheets.dart';
import 'package:sikarir/features/training/presentation/widgets/training_detail/training_bottom_action_bar.dart';
import 'package:sikarir/features/training/presentation/widgets/training_detail/training_curriculum_list.dart';
import 'package:sikarir/features/training/presentation/widgets/training_detail/training_detail_cards.dart';
import 'package:sikarir/features/training/presentation/widgets/training_detail/training_detail_hero.dart';
import 'package:sikarir/features/training/presentation/widgets/training_detail/training_quick_info_grid.dart';

class TrainingDetailScreen extends StatefulWidget {
  final TrainingCatalogModel? model;
  final String? id;
  final String? jadwalId;
  final String title;
  final String skkniCode;
  final String duration;
  final String quota;
  final String location;
  final String certification;
  final String imageUrl;

  const TrainingDetailScreen({
    super.key,
    this.model,
    this.id,
    this.jadwalId,
    this.title = 'Desain Grafis & Visual Communication',
    this.skkniCode = 'SKKNI No. M.74100.001.02 • Lisensi BNSP Level 3',
    this.duration = '40 JP',
    this.quota = '16/20 Peserta',
    this.location = 'Lab Multimedia',
    this.certification = 'BNSP Desainer',
    this.imageUrl = 'https://images.unsplash.com/photo-1531482615713-2afd69097998?w=800&auto=format&fit=crop&q=80',
  });

  @override
  State<TrainingDetailScreen> createState() => _TrainingDetailScreenState();
}

class _TrainingDetailScreenState extends State<TrainingDetailScreen> {
  String get title => widget.model?.title ?? widget.title;
  String get skkniCode => widget.model?.skkniCode ?? widget.skkniCode;
  String get duration => widget.model?.duration ?? widget.duration;
  String get quota => widget.model != null
      ? '${widget.model!.enrolledCount}/${widget.model!.quota} Peserta'
      : widget.quota;
  String get location => widget.model?.location ?? widget.location;
  String get certification => widget.model?.badge ?? widget.certification;
  String get imageUrl => widget.model?.imageUrl ?? widget.imageUrl;
  String get instructor => widget.model?.instructor ?? 'Dimas Wicaksono, M.Ds.';
  String get description =>
      widget.model?.description ??
      'Pelatihan berbasis kompetensi industri berstandar SKKNI & BNSP.';
  String get startDate => widget.model?.startDate ?? '01 September 2026';
  String get endDate => widget.model?.endDate ?? '30 Oktober 2026';
  String get targetJadwalId =>
      (widget.model?.jadwalId != null && widget.model!.jadwalId!.isNotEmpty)
      ? widget.model!.jadwalId!
      : (widget.jadwalId ?? '');
  String get targetPelatihanId => widget.model?.id ?? widget.id ?? '1';

  Future<void> _handleDaftarPelatihan() async {
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan login terlebih dahulu untuk mendaftar pelatihan.',
          ),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    // Tanpa jadwal berstatus tersedia, backend pasti menolak; jangan kirim id lain sebagai id jadwal.
    if (targetJadwalId.isEmpty || (widget.model != null && !widget.model!.pendaftaranDibuka)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pendaftaran program ini belum dibuka. Silakan cek kembali nanti.'),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    final trainingProvider = context.read<TrainingClassProvider>();
    final isEnrolled =
        widget.model?.isEnrolled ??
        trainingProvider.isUserEnrolled(targetPelatihanId, targetJadwalId);
    if (isEnrolled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Anda sudah terdaftar di pelatihan ini.'),
          backgroundColor: AppColors.primary,
          action: SnackBarAction(
            label: 'Buka Kelas',
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyClassesScreen()),
              );
            },
          ),
        ),
      );
      return;
    }

    final berjalan = trainingProvider.kelasBerjalan;
    if (berjalan != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Anda masih mengikuti pelatihan "${berjalan.title}". '
            'Pendaftaran pelatihan baru bisa dilakukan setelah pelatihan tersebut selesai.',
          ),
          backgroundColor: AppColors.orange,
          action: SnackBarAction(
            label: 'Buka Kelas',
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyClassesScreen()),
              );
            },
          ),
        ),
      );
      return;
    }

    if (widget.model != null && widget.model!.remainingQuota <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maaf, kuota pelatihan ini sudah penuh.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final pesertaProvider = context.read<PesertaProvider>();
    final token = authProvider.user?.token;

    if (pesertaProvider.profile == null) {
      await pesertaProvider.fetchProfile(token);
      if (!mounted) return;
    }

    if (!pesertaProvider.isProfileComplete) {
      showIncompleteProfileSheet(
        context,
        title: title,
        onCompleted: () {
          // Setelah profil dilengkapi, lanjutkan alur pendaftaran.
          if (mounted) _handleDaftarPelatihan();
        },
      );
      return;
    }

    showConfirmEnrollmentSheet(
      context,
      title: title,
      duration: duration,
      quota: quota,
      location: location,
      jadwalId: targetJadwalId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Detail Pelatihan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.primary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Tautan informasi $title siap dibagikan.'),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: TrainingBottomActionBar(
        model: widget.model,
        pelatihanId: targetPelatihanId,
        jadwalId: targetJadwalId,
        onDaftar: _handleDaftarPelatihan,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Image with Overlays
            TrainingDetailHero(imageUrl: imageUrl),
            const SizedBox(height: 18),

            // Title & Accreditation
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  color: AppColors.mintDark,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    skkniCode,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mintDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Description
            Text(
              description,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),

            // 2x2 Quick Info Grid
            TrainingQuickInfoGrid(
              model: widget.model,
              duration: duration,
              quota: quota,
              location: location,
              certification: certification,
            ),
            const SizedBox(height: 16),

            // Schedule Card
            TrainingScheduleCard(startDate: startDate, endDate: endDate),
            const SizedBox(height: 20),

            // Instructor Section
            const Text(
              'INSTRUKTUR UTAMA',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            TrainingInstructorCard(instructor: instructor),
            const SizedBox(height: 22),

            // Curriculum Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'KURIKULUM PELATIHAN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  '5 Modul Berjenjang',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mintDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const TrainingCurriculumList(),
            const SizedBox(height: 22),

            // Facilities Section
            const Text(
              'FASILITAS PESERTA (GRATIS)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            const TrainingFacilitiesCard(),
          ],
        ),
      ),
    );
  }
}
