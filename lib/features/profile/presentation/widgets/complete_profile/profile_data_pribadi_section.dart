import 'package:flutter/material.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_form_widgets.dart';

/// Bagian "Data Pribadi": nama, jenis kelamin, WA, KK, tempat/tanggal lahir, alamat.
class ProfileDataPribadiSection extends StatelessWidget {
  final TextEditingController namaController;
  final TextEditingController nomorWaController;
  final TextEditingController nomorKkController;
  final TextEditingController tempatLahirController;
  final TextEditingController alamatController;
  final String jenisKelamin;
  final ValueChanged<String> onJenisKelaminChanged;
  final DateTime? tanggalLahir;
  final VoidCallback onSelectDate;

  const ProfileDataPribadiSection({
    super.key,
    required this.namaController,
    required this.nomorWaController,
    required this.nomorKkController,
    required this.tempatLahirController,
    required this.alamatController,
    required this.jenisKelamin,
    required this.onJenisKelaminChanged,
    required this.tanggalLahir,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Data Pribadi',
      icon: Icons.person_rounded,
      children: [
        // Nama Lengkap
        ProfileFieldLabel('Nama Lengkap *'),
        TextFormField(
          controller: namaController,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          decoration: profileInputDecoration(
            hint: 'Masukkan nama lengkap sesuai KTP',
            prefixIcon: Icons.person_outline_rounded,
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Nama lengkap wajib diisi';
            }
            if (v.trim().length < 3) {
              return 'Nama minimal 3 karakter';
            }
            if (v.trim().length > 150) {
              return 'Nama maksimal 150 karakter';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Jenis Kelamin
        ProfileFieldLabel('Jenis Kelamin *'),
        Row(
          children: [
            Expanded(
              child: _GenderChoice(
                jenisKelamin,
                onJenisKelaminChanged,
                'Laki-laki',
                Icons.male_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GenderChoice(
                jenisKelamin,
                onJenisKelaminChanged,
                'Perempuan',
                Icons.female_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Nomor WhatsApp
        ProfileFieldLabel('Nomor WhatsApp / HP Aktif *'),
        TextFormField(
          controller: nomorWaController,
          keyboardType: TextInputType.phone,
          decoration: profileInputDecoration(
            hint: 'Contoh: 081234567890',
            prefixIcon: Icons.phone_android_rounded,
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Nomor WhatsApp wajib diisi';
            }
            if (v.trim().length < 9) {
              return 'Nomor telepon tidak valid';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Nomor KK / NIK
        ProfileFieldLabel('Nomor Kartu Keluarga (KK) / NIK *'),
        TextFormField(
          controller: nomorKkController,
          keyboardType: TextInputType.number,
          decoration: profileInputDecoration(
            hint: '16 Digit No. KK atau KTP',
            prefixIcon: Icons.credit_card_rounded,
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Nomor KK/NIK wajib diisi';
            }
            if (v.trim().length < 10) {
              return 'Nomor KK/NIK minimal 10 digit';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Tempat & Tanggal Lahir
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileFieldLabel('Tempat Lahir *'),
                  TextFormField(
                    controller: tempatLahirController,
                    decoration: profileInputDecoration(
                      hint: 'Kota kelahiran',
                      prefixIcon: Icons.location_city_rounded,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileFieldLabel('Tanggal Lahir *'),
                  GestureDetector(
                    onTap: onSelectDate,
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FBF9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tanggalLahir == null
                                  ? 'Pilih Tgl'
                                  : '${tanggalLahir!.day}/${tanggalLahir!.month}/${tanggalLahir!.year}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: tanggalLahir == null
                                    ? Colors.grey.shade400
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Alamat Lengkap
        ProfileFieldLabel('Alamat Lengkap Domisili *'),
        TextFormField(
          controller: alamatController,
          maxLines: 3,
          decoration: profileInputDecoration(
            hint: 'Masukkan alamat lengkap beserta RT/RW, Kelurahan, Kecamatan, Kota.',
            prefixIcon: Icons.home_rounded,
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Alamat domisili wajib diisi';
            }
            if (v.trim().length < 8) {
              return 'Mohon tulis alamat lebih lengkap';
            }
            return null;
          },
        ),
      ],
    );
  }
}

class _GenderChoice extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final String value;
  final IconData icon;

  const _GenderChoice(this.selected, this.onChanged, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.mintBg : const Color(0xFFF9FBF9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
