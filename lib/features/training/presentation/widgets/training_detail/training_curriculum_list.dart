import 'package:flutter/material.dart';
import 'package:sikarir/core/constants/app_theme.dart';

/// Daftar modul kurikulum yang bisa dibuka-tutup.
class TrainingCurriculumList extends StatefulWidget {
  const TrainingCurriculumList({super.key});

  @override
  State<TrainingCurriculumList> createState() => _TrainingCurriculumListState();
}

class _TrainingCurriculumListState extends State<TrainingCurriculumList> {
  final List<bool> _expandedModules = [false, false, false, false, false];

  final List<Map<String, String>> _curriculums = [
    {
      'num': '01',
      'title': 'Prinsip Tata Letak & Grid System',
      'subtitle': '✓ Terbuka • Pengantar Standar SKKNI',
    },
    {
      'num': '02',
      'title': 'Adobe Illustrator & Vektor Branding',
      'subtitle': 'Praktik Laboratorium Terpandu',
    },
    {
      'num': '03',
      'title': 'UI/UX Wireframing & Design System',
      'subtitle': 'Figma & Prototyping Interaktif',
    },
    {
      'num': '04',
      'title': 'Portofolio Proyek Industri Nyata',
      'subtitle': 'Brief Langsung dari UMKM & Startup Mitra',
    },
    {
      'num': '05',
      'title': 'Uji Kompetensi Asesor BNSP',
      'subtitle': 'Sertifikasi Akhir Kelulusan Resmi',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _curriculums.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final isExpanded = _expandedModules[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: isExpanded,
              onExpansionChanged: (val) {
                setState(() {
                  _expandedModules[index] = val;
                });
              },
              leading: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isExpanded ? AppColors.mintDark : AppColors.mintBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    item['num']!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isExpanded ? Colors.white : AppColors.mintDark,
                    ),
                  ),
                ),
              ),
              title: Text(
                item['title']!,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                item['subtitle']!,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Text(
                    'Materi ini mencakup standar kompetensi kerja nasional, sesi praktikum laboratorium terarah, serta evaluasi berbasis asesmen instruktur industri.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
