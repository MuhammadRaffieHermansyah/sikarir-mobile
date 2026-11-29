import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_form_widgets.dart';

/// Bagian "Pas Foto Resmi": pratinjau foto dan tombol unggah/ganti.
class ProfilePasFotoSection extends StatelessWidget {
  final File? pasFotoFile;
  final String? pasFotoUrl;
  final VoidCallback onPickFoto;

  const ProfilePasFotoSection({
    super.key,
    required this.pasFotoFile,
    required this.pasFotoUrl,
    required this.onPickFoto,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Pas Foto Resmi',
      icon: Icons.photo_camera_rounded,
      children: [
        const Text(
          'Unggah pas foto resmi berlatar belakang merah atau biru (format JPG/PNG, maks. 2MB).',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: GestureDetector(
            onTap: onPickFoto,
            child: Container(
              width: 140,
              height: 175,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FBF9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color:
                      (pasFotoFile != null ||
                          (pasFotoUrl != null && pasFotoUrl!.isNotEmpty))
                      ? AppColors.primary
                      : Colors.grey.shade300,
                  width:
                      (pasFotoFile != null ||
                          (pasFotoUrl != null && pasFotoUrl!.isNotEmpty))
                      ? 2
                      : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: pasFotoFile != null
                  ? Image.file(pasFotoFile!, fit: BoxFit.cover)
                  : (pasFotoUrl != null && pasFotoUrl!.isNotEmpty)
                  ? Image.network(
                      pasFotoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, e, st) => const _FotoPlaceholder(),
                    )
                  : const _FotoPlaceholder(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton.icon(
            onPressed: onPickFoto,
            icon: const Icon(Icons.upload_rounded, size: 16),
            label: Text(
              (pasFotoFile != null ||
                      (pasFotoUrl != null && pasFotoUrl!.isNotEmpty))
                  ? 'Ganti Foto'
                  : 'Unggah Foto',
              style: const TextStyle(fontSize: 13),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
          ),
        ),
      ],
    );
  }
}

class _FotoPlaceholder extends StatelessWidget {
  const _FotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.person_rounded, size: 52, color: Colors.grey.shade300),
        const SizedBox(height: 8),
        Text(
          'Pas Foto\n3×4',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade400,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Lembar pilihan sumber pas foto (kamera / galeri).
void showPasFotoSourceSheet(
  BuildContext context, {
  required ValueChanged<ImageSource> onPick,
}) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Pilih Pas Foto',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.mintBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: AppColors.primary,
                ),
              ),
              title: const Text(
                'Ambil dari Kamera',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(ctx);
                onPick(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.mintBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.photo_library_rounded,
                  color: AppColors.primary,
                ),
              ),
              title: const Text(
                'Pilih dari Galeri',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(ctx);
                onPick(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    ),
  );
}
