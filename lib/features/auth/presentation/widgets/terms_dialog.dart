import 'package:flutter/material.dart';
import 'package:sikarir/core/constants/app_theme.dart';

/// Dialog syarat & ketentuan pendaftaran.
void showTermsDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.verified_user_outlined, color: AppColors.primary),
            SizedBox(width: 8),
            Text(
              'Syarat & Ketentuan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Text(
            'Dengan mendaftar di SIKARIR (BLK Connect), Anda menyetujui data yang Anda berikan akan digunakan untuk keperluan pendaftaran pelatihan vokasi, sertifikasi kompetensi BNSP, serta rekomendasi lowongan pekerjaan yang relevan sesuai kebijakan privasi Kementerian Ketenagakerjaan.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Tutup',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    },
  );
}
