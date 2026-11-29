import 'package:flutter/material.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_form_widgets.dart';

/// Bagian "Aksesibilitas & Disabilitas".
class ProfileDisabilitasSection extends StatelessWidget {
  final bool isDisabilitas;
  final ValueChanged<bool> onChanged;
  final TextEditingController jenisDisabilitasController;

  const ProfileDisabilitasSection({
    super.key,
    required this.isDisabilitas,
    required this.onChanged,
    required this.jenisDisabilitasController,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Aksesibilitas & Disabilitas',
      icon: Icons.accessibility_new_rounded,
      children: [
        ProfileFieldLabel('Apakah Anda Penyandang Disabilitas? *'),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(false),
                child: _YesNoTile(
                  label: 'Tidak',
                  icon: Icons.check_circle_outline_rounded,
                  isSelected: !isDisabilitas,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(true),
                child: _YesNoTile(
                  label: 'Ya',
                  icon: Icons.accessible_rounded,
                  isSelected: isDisabilitas,
                ),
              ),
            ),
          ],
        ),
        // Jika ya, tampilkan field jenis disabilitas
        if (isDisabilitas) ...[
          const SizedBox(height: 12),
          ProfileFieldLabel('Jenis Disabilitas (opsional)'),
          TextFormField(
            controller: jenisDisabilitasController,
            decoration: profileInputDecoration(
              hint: 'Contoh: Tuna Rungu, Tuna Daksa, dll.',
              prefixIcon: Icons.info_outline_rounded,
            ),
          ),
        ],
      ],
    );
  }
}

class _YesNoTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;

  const _YesNoTile({
    required this.label,
    required this.icon,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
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
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
