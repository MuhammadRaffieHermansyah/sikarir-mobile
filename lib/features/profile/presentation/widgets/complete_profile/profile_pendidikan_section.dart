import 'package:flutter/material.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_form_widgets.dart';

/// Bagian "Pendidikan": pendidikan terakhir, status saat ini, jurusan.
class ProfilePendidikanSection extends StatelessWidget {
  final List<String> listPendidikan;
  final String pendidikanTerakhir;
  final ValueChanged<String> onPendidikanChanged;
  final String? statusPendidikan;
  final ValueChanged<String> onStatusChanged;
  final TextEditingController jurusanController;

  const ProfilePendidikanSection({
    super.key,
    required this.listPendidikan,
    required this.pendidikanTerakhir,
    required this.onPendidikanChanged,
    required this.statusPendidikan,
    required this.onStatusChanged,
    required this.jurusanController,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Pendidikan',
      icon: Icons.school_rounded,
      children: [
        // Pendidikan Terakhir
        ProfileFieldLabel('Pendidikan Terakhir *'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FBF9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: pendidikanTerakhir,
              isExpanded: true,
              items: listPendidikan.map((p) {
                return DropdownMenuItem(
                  value: p,
                  child: Text(
                    p,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  onPendidikanChanged(val);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Status Pendidikan Saat Ini
        ProfileFieldLabel('Status Pendidikan Saat Ini *'),
        Row(
          children: [
            Expanded(
              child: _StatusChoice(
                selected: statusPendidikan,
                onChanged: onStatusChanged,

                value: 'sudah_lulus',
                label: 'Sudah Lulus',
                icon: Icons.check_circle_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatusChoice(
                selected: statusPendidikan,
                onChanged: onStatusChanged,

                value: 'masih_menempuh',
                label: 'Masih Menempuh',
                icon: Icons.menu_book_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Jurusan (opsional)
        ProfileFieldLabel('Jurusan / Peminatan (opsional)'),
        TextFormField(
          controller: jurusanController,
          decoration: profileInputDecoration(
            hint: 'Contoh: Rekayasa Perangkat Lunak, IPA, dll.',
            prefixIcon: Icons.school_rounded,
          ),
        ),
      ],
    );
  }
}

class _StatusChoice extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onChanged;
  final String value;
  final String label;
  final IconData icon;

  const _StatusChoice({
    required this.selected,
    required this.onChanged,
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.mintBg : const Color(0xFFF9FBF9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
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
