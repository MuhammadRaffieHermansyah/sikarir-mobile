import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/core/widgets/blk_header.dart';
import 'package:sikarir/features/auth/presentation/providers/auth_provider.dart';
import 'package:sikarir/features/training/data/models/training_catalog_model.dart';
import 'package:sikarir/features/training/presentation/providers/training_class_provider.dart';
import 'package:sikarir/features/training/presentation/training_detail_screen.dart';
import 'package:sikarir/features/training/presentation/widgets/training_catalog/catalog_quick_actions.dart';
import 'package:sikarir/features/training/presentation/widgets/training_catalog/catalog_states.dart';
import 'package:sikarir/features/training/presentation/widgets/training_catalog/selection_announcement_banner.dart';
import 'package:sikarir/features/training/presentation/widgets/training_catalog/training_catalog_card.dart';

class TrainingCatalogScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const TrainingCatalogScreen({
    super.key,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  State<TrainingCatalogScreen> createState() => _TrainingCatalogScreenState();
}

class _TrainingCatalogScreenState extends State<TrainingCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'Semua',
    'TIK & INFORMATIKA',
    'MANUFAKTUR & LAS',
    'OTOMOTIF MODERN',
    'BISNIS & MANAJEMEN',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final token = context.read<AuthProvider>().user?.token;
    context.read<TrainingClassProvider>().fetchCatalog(token);
    context.read<TrainingClassProvider>().fetchClasses(token);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToDetail(TrainingCatalogModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TrainingDetailScreen(model: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TrainingClassProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            BlkHeader(
              sectionTitle: 'Pelatihan',
              onNotificationTap: widget.onNotificationTap,
              onProfileTap: widget.onProfileTap,
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  final token = context.read<AuthProvider>().user?.token;
                  await Future.wait([
                    provider.fetchCatalog(token),
                    provider.fetchClasses(token),
                  ]);
                },
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Title & Batch Tag
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Katalog Pelatihan Vokasi',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Tersertifikasi BNSP & Disubsidi Penuh Kemnaker RI',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.mintDark,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              const Text(
                                'Batch Aktif',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.mintDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Quick Navigation Buttons: Kelas Saya & Jadwal Pelatihan
                    CatalogQuickActions(provider: provider),
                    const SizedBox(height: 14),

                    // Search Bar
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: TextField(
                              controller: _searchController,
                              style: const TextStyle(fontSize: 13),
                              onChanged: (val) {
                                provider.setSearchQuery(val);
                              },
                              decoration: InputDecoration(
                                hintText: 'Cari kejuruan, kode SKKNI, topik...',
                                hintStyle: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppColors.textSecondary,
                                  size: 20,
                                ),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          provider.setSearchQuery('');
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Category Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final isSelected =
                              provider.catalogCategoryFilter.toLowerCase() ==
                              cat.toLowerCase();
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: isSelected,
                              onSelected: (_) {
                                provider.setCatalogFilter(cat);
                              },
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Official Kemnaker Guarantee sub-banner
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.mintDark,
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Terdaftar Resmi Kemnaker RI',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mintDark,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: const Text(
                            'Tahun Anggaran 2026',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Content State Handling
                    if (provider.isLoadingCatalog &&
                        provider.allCatalog.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    else if (provider.catalogError != null &&
                        provider.allCatalog.isEmpty)
                      CatalogErrorCard(provider: provider, onRetry: _loadData)
                    else if (provider.catalog.isEmpty)
                      CatalogEmptyState(
                        provider: provider,
                        searchController: _searchController,
                      )
                    else
                      ...provider.catalog.map(
                        (item) => TrainingCatalogCard(
                          item: item,
                          onTap: () => _navigateToDetail(item),
                        ),
                      ),

                    const SizedBox(height: 10),

                    // Selection Announcement Box (Gelombang II 2026 Segera Ditutup)
                    const SelectionAnnouncementBanner(),
                    const SizedBox(height: 24),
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
