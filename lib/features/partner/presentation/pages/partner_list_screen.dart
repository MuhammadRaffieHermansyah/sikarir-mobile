import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/auth/presentation/providers/auth_provider.dart';
import 'package:sikarir/features/partner/data/models/partner_model.dart';
import 'package:sikarir/features/partner/presentation/providers/partner_provider.dart';
import 'package:sikarir/features/partner/presentation/widgets/partner_card.dart';
import 'package:sikarir/features/partner/presentation/widgets/partner_detail_sheet.dart';
import 'package:sikarir/features/partner/presentation/widgets/partner_header_info_card.dart';
import 'package:sikarir/features/partner/presentation/widgets/partner_search_filter.dart';
import 'package:sikarir/features/partner/presentation/widgets/partner_states.dart';

class PartnerListScreen extends StatefulWidget {
  const PartnerListScreen({super.key});

  @override
  State<PartnerListScreen> createState() => _PartnerListScreenState();
}

class _PartnerListScreenState extends State<PartnerListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Semua';

  final List<String> _filters = [
    'Semua',
    'Ada Lowongan',
    'Magang OJT',
    'Penyalur Kerja',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().user?.token;
      context.read<PartnerProvider>().fetchPartners(token);
    });

    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PartnerModel> _getFilteredPartners(List<PartnerModel> partners) {
    final query = _searchController.text.trim().toLowerCase();

    return partners.where((partner) {
      final matchesQuery =
          query.isEmpty ||
          partner.name.toLowerCase().contains(query) ||
          partner.industry.toLowerCase().contains(query) ||
          partner.location.toLowerCase().contains(query) ||
          partner.partnershipType.toLowerCase().contains(query);

      if (!matchesQuery) return false;

      if (_selectedFilter == 'Ada Lowongan') {
        return partner.activeVacancies > 0;
      } else if (_selectedFilter == 'Magang OJT') {
        return partner.partnershipType.toLowerCase().contains('ojt') ||
            partner.partnershipType.toLowerCase().contains('magang');
      } else if (_selectedFilter == 'Penyalur Kerja') {
        return partner.partnershipType.toLowerCase().contains('penyalur') ||
            partner.partnershipType.toLowerCase().contains('rekrutmen');
      }

      return true;
    }).toList();
  }

  void _resetFilter() {
    setState(() {
      _searchController.clear();
      _selectedFilter = 'Semua';
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PartnerProvider>();
    final allPartners = provider.partners;
    final filteredPartners = _getFilteredPartners(allPartners);
    final totalVacancies = allPartners.fold<int>(
      0,
      (sum, p) => sum + p.activeVacancies,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Mitra Industri & Perusahaan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Segarkan Data',
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.textPrimary,
            ),
            onPressed: () {
              final token = context.read<AuthProvider>().user?.token;
              provider.fetchPartners(token);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          final token = context.read<AuthProvider>().user?.token;
          await provider.fetchPartners(token);
        },
        child: provider.isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 14),
                    Text(
                      'Memuat data mitra industri...',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            : provider.errorMessage != null && allPartners.isEmpty
            ? PartnerErrorState(provider: provider)
            : ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                children: [
                  // Hero Info Card
                  PartnerHeaderInfoCard(
                    totalPartners: allPartners.length,
                    totalVacancies: totalVacancies,
                  ),
                  const SizedBox(height: 16),

                  // Search Bar
                  PartnerSearchBar(controller: _searchController),
                  const SizedBox(height: 12),

                  // Filter Chips
                  PartnerFilterChips(
                    filters: _filters,
                    selected: _selectedFilter,
                    onSelected: (f) => setState(() => _selectedFilter = f),
                  ),
                  const SizedBox(height: 16),

                  // Section Header with Count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daftar Mitra Aktif (${filteredPartners.length})',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (_searchController.text.isNotEmpty ||
                          _selectedFilter != 'Semua')
                        GestureDetector(
                          onTap: _resetFilter,
                          child: const Text(
                            'Reset Filter',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Partners List or Empty State
                  if (filteredPartners.isEmpty)
                    PartnerEmptySearchState(onReset: _resetFilter)
                  else
                    ...filteredPartners.map(
                      (partner) => PartnerCard(
                        partner: partner,
                        onTap: () => showPartnerDetailSheet(context, partner),
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
      ),
    );
  }
}
