import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCat = 'All';

  @override
  void initState() {
    super.initState();
    AqariAppState.instance.addListener(_onStateChanged);
    Future.microtask(() => AqariSupabaseService.instance.loadCatalogAndUserData());
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AqariAppState.instance.removeListener(_onStateChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _goToSearch([String? overrideQuery]) async {
    AqariAppState.instance.setSearchQuery(overrideQuery ?? _searchCtrl.text);
    await Navigator.of(context).pushNamed(AqariRouteNames.searchResults);
    if (mounted) {
      await AqariSupabaseService.instance.loadCatalogAndUserData();
    }
  }

  void _openRegionTarget({
    required String cityEn,
    required String cityAr,
    required String govEn,
    required String titleEn,
    required String titleAr,
    required double price,
    required String img,
    required String unitType,
    required int seedId,
  }) {
    final st = AqariAppState.instance;
    if (st.isInvestor) {
      final matching = st.publishedUnits.where(
        (u) =>
            u.city.toLowerCase().contains(cityEn.toLowerCase()) ||
            u.district.toLowerCase().contains(cityEn.toLowerCase()),
      );
      st.selectedUnit = matching.isNotEmpty
          ? matching.first
          : AqariUnit(
              unitId: seedId,
              sellerId: 1,
              locationId: 1,
              title: titleEn,
              titleAr: titleAr,
              unitType: unitType,
              purpose: 'Sale',
              governorate: govEn,
              city: cityEn,
              district: cityEn,
              areaSqm: 220,
              bedrooms: 3,
              bathrooms: 2,
              finishing: 'Ultra Super Lux',
              listedPrice: price,
              predictedPrice: price * 1.1,
              downPayment: price * 0.15,
              monthlyInstallment: (price * 0.85) / 72,
              durationMonths: 72,
              handoverLabel: 'Ready to Move',
              developerName: 'AQARI Prime Partner',
              projectName: titleEn,
              imageUrl: img,
              status: 'published',
            );
      Navigator.of(context).pushNamed(
        AqariRouteNames.investmentPropertyAnalysis,
      );
      return;
    }
    _goToSearch(AqariAppState.instance.isArabic ? cityAr : cityEn);
  }

  final List<Map<String, dynamic>> _categories = const [
    {'label': 'All', 'icon': Icons.domain},
    {'label': 'Villas', 'icon': Icons.villa_outlined},
    {'label': 'Apartments', 'icon': Icons.apartment},
    {'label': 'Houses', 'icon': Icons.home_work_outlined},
    {'label': 'Commercial', 'icon': Icons.storefront_outlined},
    {'label': 'Offices', 'icon': Icons.corporate_fare},
    {'label': 'Lands', 'icon': Icons.landscape_outlined},
  ];

  void _toggleFav(int unitId) {
    AqariSupabaseService.instance.toggleFavoriteUnit(unitId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final appState = AqariAppState.instance;
    String catLabel(String key) {
      switch (key) {
        case 'Villas':
          return tr('Villas', 'فيلات');
        case 'Apartments':
          return tr('Apartments', 'شقق');
        case 'Houses':
          return tr('Houses', 'منازل');
        case 'Commercial':
          return tr('Commercial', 'تجاري');
        case 'Offices':
          return tr('Offices', 'مكاتب');
        case 'Lands':
          return tr('Lands', 'أراضي');
        default:
          return tr('All', 'الكل');
      }
    }

    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: Column(
        children: [
          // Top Sticky App Bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
            color: AqariColors.surface.withValues(alpha: 0.94),
            child: SafeArea(
              bottom: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                tr('AQARI', 'عقاري'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.headlineMd.copyWith(
                                  color: AqariColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tr('EGYPT', 'مصر'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 13,
                              color: AqariColors.secondary,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                tr(
                                  'New Cairo, Egypt',
                                  'القاهرة الجديدة، مصر',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.expand_more,
                              size: 13,
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Stack(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AqariRouteNames.notificationsCenter),
                            icon: const Icon(
                              Icons.notifications_none,
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 11,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AqariColors.error,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const AqariProfileAvatar(radius: 17),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  AqariSupabaseService.instance.loadCatalogAndUserData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AqariColors.secondaryContainer
                                          .withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      tr('PREMIER EDITION', 'الإصدار المميز'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSecondaryFixed,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      tr('• Q3 Portfolio', '• محفظة الربع الثالث'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.secondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 24,
                                height: 24,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${appState.greetingWithName(appState.firstName)} 👋',
                          style: AqariTypography.headlineLg.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                        Text(
                          tr(
                            'Find your signature luxury property in Egypt',
                            'اعثر على عقارك الفاخر المميز في مصر',
                          ),
                          style: AqariTypography.bodyMd.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search + Filter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => _goToSearch(),
                                  child: const Icon(
                                    Icons.search,
                                    size: 18,
                                    color: AqariColors.primaryContainer,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: TextField(
                                    controller: _searchCtrl,
                                    onChanged: (_) => setState(() {}),
                                    onSubmitted: (_) => _goToSearch(),
                                    textInputAction: TextInputAction.search,
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      hintText: tr(
                                        'Search properties, locations...',
                                        'ابحث عن عقار أو منطقة...',
                                      ),
                                      hintStyle: AqariTypography.bodySm
                                          .copyWith(color: AqariColors.outline),
                                    ),
                                  ),
                                ),
                                if (_searchCtrl.text.isNotEmpty)
                                  GestureDetector(
                                    onTap: () {
                                      _searchCtrl.clear();
                                      setState(() {});
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 2),
                                      child: Icon(
                                        Icons.close,
                                        size: 15,
                                        color: AqariColors.outline,
                                      ),
                                    ),
                                  ),
                                GestureDetector(
                                  onTap: () => _goToSearch(),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AqariColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Text(
                                      tr('Search', 'بحث'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.advancedFilters),
                          child: Container(
                            width: 44,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AqariColors.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.tune,
                              color: AqariColors.secondaryFixed,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.aiPricePrediction),
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: AqariColors.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 15,
                                  color: AqariColors.secondaryFixed,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  tr('AI Prediction', 'توقع السعر'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Category Pill Scroller
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final cat = _categories[i];
                        final String label = cat['label'] as String;
                        final bool active = label == _selectedCat;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCat = label),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.primaryContainer
                                  : AqariColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  cat['icon'] as IconData,
                                  size: 16,
                                  color: active
                                      ? Colors.white
                                      : AqariColors.secondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  catLabel(label),
                                  style: AqariTypography.labelMd.copyWith(
                                    color: active
                                        ? Colors.white
                                        : AqariColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Unified Property Owner Studio (shown for Buyer & Owner) or Investor shortcut
                  if (AqariAppState.instance.lockedRole == 'investor')
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AqariColors.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 18,
                              backgroundColor: AqariColors.secondary,
                              child: Icon(
                                Icons.dashboard_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(
                                      'Investor Analytics Hub',
                                      'لوحة تحكم المستثمر',
                                    ),
                                    style: AqariTypography.labelLg.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    tr(
                                      'View portfolio yield, AI deal sourcing & KPIs',
                                      'استعرض عوائد المحفظة والفرص الاستثمارية الذكية',
                                    ),
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onPrimaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AqariColors.secondary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => Navigator.of(context)
                                  .pushReplacementNamed(
                                    AqariRouteNames.investorDashboard,
                                  ),
                              child: Text(tr('Dashboard', 'لوحة المستثمر')),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                  // Unified Property Owner Studio (same unified Buyer & Owner account)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AqariColors.secondary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.vpn_key_outlined,
                                      size: 18,
                                      color: AqariColors.secondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        tr(
                                          'Property Owner Studio',
                                          'أدوات مالك العقار',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AqariTypography.labelLg.copyWith(
                                          color: AqariColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AqariColors.secondaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr('Unified Account', 'حساب موحد'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSecondaryContainer,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AqariColors.primaryContainer,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () async {
                                    await Navigator.of(context)
                                        .pushNamed(AqariRouteNames.listYourProperty);
                                    if (mounted) {
                                      await AqariSupabaseService.instance
                                          .loadCatalogAndUserData();
                                    }
                                  },
                                  icon: const Icon(Icons.add_home_work_outlined, size: 16),
                                  label: Text(
                                    tr('Add Property', 'إضافة عقار'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AqariColors.primary,
                                    side: const BorderSide(
                                      color: AqariColors.outlineVariant,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () async {
                                    await Navigator.of(context)
                                        .pushNamed(AqariRouteNames.myProperties);
                                    if (mounted) {
                                      await AqariSupabaseService.instance
                                          .loadCatalogAndUserData();
                                    }
                                  },
                                  icon: const Icon(Icons.apartment_outlined, size: 16),
                                  label: Text(
                                    tr('My Properties', 'عقاراتي'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(AqariRouteNames.myViewingRequests),
                                  icon: const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 14,
                                    color: AqariColors.secondary,
                                  ),
                                  label: Text(
                                    tr('Viewing Requests', 'طلبات المعاينة'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: () => Navigator.of(context).pushNamed(
                                    AqariRouteNames.sellerTransactionsEarnings,
                                  ),
                                  icon: const Icon(
                                    Icons.account_balance_wallet_outlined,
                                    size: 14,
                                    color: AqariColors.secondary,
                                  ),
                                  label: Text(
                                    tr('Deals & Earnings', 'الصفقات والأرباح'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Featured Properties Carousel
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: AqariColors.secondary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  tr('Featured Properties', 'عقارات مميزة'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AqariTypography.headlineSm.copyWith(
                                    color: AqariColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _goToSearch(),
                          child: Text(
                            tr(
                              'See all (${appState.publishedUnits.length}) →',
                              'عرض الكل (${appState.publishedUnits.length}) ←',
                            ),
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 344,
                    child: Builder(
                      builder: (context) {
                        final q = _searchCtrl.text.trim().toLowerCase();
                        String formatNum(double v) {
                          final s = v.round().toString();
                          final b = StringBuffer();
                          for (var i = 0; i < s.length; i++) {
                            if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
                            b.write(s[i]);
                          }
                          return b.toString();
                        }

                        String mapCategory(String unitType) {
                          final t = unitType.toLowerCase();
                          if (t.contains('villa') ||
                              t.contains('twin') ||
                              t.contains('town')) {
                            return 'Villas';
                          }
                          if (t.contains('land')) return 'Lands';
                          if (t.contains('duplex') || t.contains('house')) {
                            return 'Houses';
                          }
                          if (t.contains('commercial')) return 'Commercial';
                          if (t.contains('office')) return 'Offices';
                          return 'Apartments';
                        }

                        final matchedUnits = (q.isNotEmpty
                                ? appState.filterUnits(queryOverride: q)
                                : appState.publishedUnits)
                            .where((u) =>
                                _selectedCat == 'All' ||
                                mapCategory(u.unitType) == _selectedCat ||
                                (_selectedCat == 'Apartments' &&
                                    !u.unitType.toLowerCase().contains('land') &&
                                    !u.unitType.toLowerCase().contains('villa')))
                            .take(25)
                            .toList();

                        final items = [
                          for (final AqariUnit u in matchedUnits)
                            (
                              cat: mapCategory(u.unitType),
                              card: _FeaturedCarouselCard(
                                badge: tr('VERIFIED', 'معتمد'),
                                subBadge: u.handoverLabel,
                                priceLabel: tr('Asking Price', 'السعر المطلوب'),
                                price: formatNum(u.listedPrice),
                                rightPill: u.monthlyInstallment > 0
                                    ? tr('Installments', 'تقسيط')
                                    : tr('Cash Only', 'كاش فقط'),
                                title: u.localizedTitle,
                                location: u.locationLabel,
                                specs: tr(
                                  '${u.bedrooms} Beds • ${u.bathrooms} Baths • ${u.areaSqm.round()} m²',
                                  '${u.bedrooms} غرف • ${u.bathrooms} حمامات • ${u.areaSqm.round()} م²',
                                ),
                                aiNote: '${u.finishing} • ${AqariUnit.translateLocationAr(u.governorate)}',
                                isFav: appState.isFavorite(u.unitId),
                                onFavTap: () => _toggleFav(u.unitId),
                                unitId: u.unitId,
                                unitType: u.unitType,
                                imageUrl: u.imageUrl,
                                unit: u,
                              ),
                            ),
                        ];

                        if (items.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  tr(
                                    'No quick preview match. Tap Search to browse all units.',
                                    'لا توجد معاينة مطابقة هنا. اضغط بحث لاستكشاف كل العقارات.',
                                  ),
                                  style: AqariTypography.bodySm,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AqariColors.primaryContainer,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () => _goToSearch(),
                                  child: Text(tr('Search All Units', 'بحث في كل العقارات')),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (_, i) => items[i].card,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // AQARI Intelligence Banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AqariColors.primaryContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome,
                                      color: AqariColors.secondaryFixed,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        tr('AQARI INTELLIGENCE™', 'ذكاء عقاري™'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AqariTypography.labelSm.copyWith(
                                          color: AqariColors.secondaryFixed,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr('Live Index', 'مؤشر مباشر'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.secondaryFixed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            tr(
                              'New Administrative Capital prime residential prices surged +18.4% YoY. Exceptional demand noted for branded hotel apartments.',
                              'ارتفعت أسعار العقارات السكنية الفاخرة في العاصمة الإدارية الجديدة بنسبة +18.4% سنوياً مع طلب استثنائي على الشقق الفندقية.',
                            ),
                            style: AqariTypography.bodyMd.copyWith(
                              color: Colors.white.withValues(alpha: 0.94),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AqariColors.secondary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () => Navigator.of(
                                    context,
                                  ).pushNamed(AqariRouteNames.aqariAiChatbot),
                                  child: Text(
                                    tr('Ask AQARI AI →', 'اسأل مساعد عقاري ←'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  tr('Updated 2h ago', 'محدّث منذ ساعتين'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Curated For You (live from Supabase catalog)
                  if (appState.publishedUnits.isNotEmpty)
                    Builder(
                      builder: (context) {
                        final curated = appState.publishedUnits.firstWhere(
                          (u) => u.unitType.toLowerCase() == 'apartment',
                          orElse: () => appState.publishedUnits.first,
                        );
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      tr('Curated For You', 'مختارات لك'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AqariTypography.headlineSm.copyWith(
                                        color: AqariColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AqariColors.secondaryContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      tr('Investor Pick', 'اختيار المستثمرين'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSecondaryFixed,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  color: AqariColors.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Stack(
                                      children: [
                                        AqariPropertyImage(
                                          unit: curated,
                                          unitId: curated.unitId,
                                          unitType: curated.unitType,
                                          title: curated.title,
                                          imageUrl: curated.imageUrl,
                                          width: double.infinity,
                                          height: 160,
                                          fit: BoxFit.cover,
                                        ),
                                        Positioned(
                                          top: 12,
                                          left: 12,
                                          child: Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AqariColors
                                                      .secondaryContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  curated.handoverLabel
                                                      .toUpperCase(),
                                                  style: AqariTypography.labelSm
                                                      .copyWith(
                                                        color: AqariColors
                                                            .onSecondaryFixed,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              if (curated.monthlyInstallment >
                                                  0)
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AqariColors
                                                        .primaryContainer,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    tr(
                                                      'Flexible Installments',
                                                      'تقسيط مرن',
                                                    ),
                                                    style: AqariTypography
                                                        .labelSm
                                                        .copyWith(
                                                          color: Colors.white,
                                                        ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 12,
                                          left: 12,
                                          right: 12,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${curated.formattedPriceEgp} ${tr('EGP', 'ج.م')}',
                                                style: AqariTypography
                                                    .headlineSm
                                                    .copyWith(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              if (curated.monthlyInstallment >
                                                  0)
                                                Text(
                                                  tr(
                                                    '~${curated.monthlyInstallment.round()} EGP/mo',
                                                    '~${curated.monthlyInstallment.round()} ج.م/شهرياً',
                                                  ),
                                                  style: AqariTypography.labelSm
                                                      .copyWith(
                                                        color: Colors.white,
                                                      ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            curated.localizedTitle,
                                            style: AqariTypography.headlineSm
                                                .copyWith(
                                                  color: AqariColors.primary,
                                                ),
                                          ),
                                          Text(
                                            curated.locationLabel,
                                            style: AqariTypography.bodySm
                                                .copyWith(
                                                  color: AqariColors
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                          const SizedBox(height: 10),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AqariColors
                                                  .surfaceContainerLow,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceAround,
                                              children: [
                                                Expanded(
                                                  child: _SpecCol(
                                                    label: tr(
                                                      'Bedrooms',
                                                      'غرف النوم',
                                                    ),
                                                    val: tr(
                                                      '${curated.bedrooms} Beds',
                                                      '${curated.bedrooms} غرف',
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: _SpecCol(
                                                    label: tr(
                                                      'Bathrooms',
                                                      'الحمامات',
                                                    ),
                                                    val: tr(
                                                      '${curated.bathrooms} Baths',
                                                      '${curated.bathrooms} حمامات',
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: _SpecCol(
                                                    label: tr(
                                                      'Total Area',
                                                      'المساحة',
                                                    ),
                                                    val: tr(
                                                      '${curated.areaSqm.round()} m²',
                                                      '${curated.areaSqm.round()} م²',
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  curated.finishing,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: AqariTypography.labelSm
                                                      .copyWith(
                                                        color: AqariColors
                                                            .secondary,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Flexible(
                                                child: ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: AqariColors
                                                        .primaryContainer,
                                                    foregroundColor: Colors.white,
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 8,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                    ),
                                                  ),
                                                  onPressed: () {
                                                    AqariAppState.instance
                                                        .selectUnit(
                                                          curated.unitId,
                                                        );
                                                    Navigator.of(
                                                      context,
                                                    ).pushNamed(
                                                      AqariRouteNames
                                                          .propertyDetails,
                                                    );
                                                  },
                                                  child: Text(
                                                    tr(
                                                      'Inquire Details',
                                                      'استفسر عن التفاصيل',
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 18),

                  // Investment Hotspots
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                tr('Investment Hotspots', 'بؤر الاستثمار'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              tr('Commercial & Prime', 'تجاري ومميز'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _HotspotCard(
                                badge: tr('11.5% ROI', 'عائد 11.5%'),
                                title: tr(
                                  'Zayed Commercial Plaza',
                                  'زايد كوميرشال بلازا',
                                ),
                                loc: tr('Sheikh Zayed Strip', 'محور الشيخ زايد'),
                                price: tr('8.4M EGP', '8.4م ج.م'),
                                cat: tr('Retail', 'تجاري'),
                                onTap: () {
                                  AqariAppState.instance.selectedUnit =
                                      const AqariUnit(
                                    unitId: 9901,
                                    sellerId: 1,
                                    locationId: 1,
                                    title: 'Zayed Commercial Plaza',
                                    titleAr: 'زايد كوميرشال بلازا',
                                    unitType: 'Retail',
                                    purpose: 'Sale',
                                    governorate: 'Giza',
                                    city: 'Sheikh Zayed',
                                    district: 'Sheikh Zayed Strip',
                                    areaSqm: 210,
                                    bedrooms: 0,
                                    bathrooms: 2,
                                    finishing: 'Ultra Super Lux',
                                    listedPrice: 8400000,
                                    predictedPrice: 9200000,
                                    downPayment: 840000,
                                    monthlyInstallment: 84000,
                                    durationMonths: 60,
                                    handoverLabel: 'Ready to Move',
                                    developerName: 'SODIC Commercial',
                                    projectName: 'Zayed Commercial Plaza',
                                    imageUrl: 'assets/images/prop_capital_duplex.jpg',
                                    status: 'published',
                                  );
                                  Navigator.of(context).pushNamed(
                                    AqariAppState.instance.isInvestor
                                        ? AqariRouteNames.investmentPropertyAnalysis
                                        : AqariRouteNames.propertyDetails,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _HotspotCard(
                                badge: tr('High Rental', 'إيجار مرتفع'),
                                title: tr(
                                  'Lagoon View Chalet',
                                  'شاليه مطل على البحيرة',
                                ),
                                loc: tr('El Gouna, Red Sea', 'الجونة، البحر الأحمر'),
                                price: tr('11.2M EGP', '11.2م ج.م'),
                                cat: tr('Tourism', 'سياحي'),
                                onTap: () {
                                  AqariAppState.instance.selectedUnit =
                                      const AqariUnit(
                                    unitId: 9902,
                                    sellerId: 1,
                                    locationId: 2,
                                    title: 'Lagoon View Chalet',
                                    titleAr: 'شاليه مطل على البحيرة',
                                    unitType: 'Chalet',
                                    purpose: 'Sale',
                                    governorate: 'Red Sea',
                                    city: 'Gouna',
                                    district: 'El Gouna Lagoon',
                                    areaSqm: 165,
                                    bedrooms: 3,
                                    bathrooms: 2,
                                    finishing: 'Fully Finished',
                                    listedPrice: 11200000,
                                    predictedPrice: 12100000,
                                    downPayment: 1120000,
                                    monthlyInstallment: 95000,
                                    durationMonths: 72,
                                    handoverLabel: 'Ready to Move',
                                    developerName: 'Orascom Development',
                                    projectName: 'El Gouna',
                                    imageUrl: 'assets/images/prop_marina_chalet.jpg',
                                    status: 'published',
                                  );
                                  Navigator.of(context).pushNamed(
                                    AqariAppState.instance.isInvestor
                                        ? AqariRouteNames.investmentPropertyAnalysis
                                        : AqariRouteNames.propertyDetails,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Explore Prestigious Regions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            tr(
                              'Explore Prestigious Regions',
                              'استكشف أرقى المناطق',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AqariTypography.headlineSm.copyWith(
                              color: AqariColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tr('Egypt Prime', 'أفضل مناطق مصر'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 122,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      children: [
                        _RegionTile(
                          name: tr('New Cairo', 'القاهرة الجديدة'),
                          count: tr('1,420+ units', '+1,420 وحدة'),
                          onTap: () => _openRegionTarget(
                            cityEn: 'New Cairo',
                            cityAr: 'القاهرة الجديدة',
                            govEn: 'Cairo',
                            titleEn: 'New Cairo Prime Residence',
                            titleAr: 'وحدة استثمارية في القاهرة الجديدة',
                            price: 9500000,
                            img: 'assets/images/prop_apartment.jpg',
                            unitType: 'Apartment',
                            seedId: 9911,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _RegionTile(
                          name: tr('Sheikh Zayed', 'الشيخ زايد'),
                          count: tr('980+ units', '+980 وحدة'),
                          onTap: () => _openRegionTarget(
                            cityEn: 'Sheikh Zayed',
                            cityAr: 'الشيخ زايد',
                            govEn: 'Giza',
                            titleEn: 'Sheikh Zayed Signature Villa',
                            titleAr: 'فيلا استثمارية بالشيخ زايد',
                            price: 16500000,
                            img: 'assets/images/prop_villa_pool.jpg',
                            unitType: 'Villa',
                            seedId: 9912,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _RegionTile(
                          name: tr('New Capital', 'العاصمة الجديدة'),
                          count: tr('810+ units', '+810 وحدة'),
                          onTap: () => _openRegionTarget(
                            cityEn: 'New Capital City',
                            cityAr: 'العاصمة الإدارية الجديدة',
                            govEn: 'Cairo',
                            titleEn: 'New Capital Investment Duplex',
                            titleAr: 'دوبلكس استثماري بالعاصمة الإدارية',
                            price: 11800000,
                            img: 'assets/images/prop_capital_duplex.jpg',
                            unitType: 'Duplex',
                            seedId: 9913,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _RegionTile(
                          name: tr('North Coast', 'الساحل الشمالي'),
                          count: tr('640+ units', '+640 وحدة'),
                          onTap: () => _openRegionTarget(
                            cityEn: 'North Coast',
                            cityAr: 'الساحل الشمالي',
                            govEn: 'Matruh',
                            titleEn: 'North Coast Marina Chalet',
                            titleAr: 'شاليه استثماري بالساحل الشمالي',
                            price: 12400000,
                            img: 'assets/images/prop_marina_chalet.jpg',
                            unitType: 'Chalet',
                            seedId: 9914,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _RegionTile(
                          name: tr('Zamalek / Maadi', 'الزمالك / المعادي'),
                          count: tr('320+ units', '+320 وحدة'),
                          onTap: () => _openRegionTarget(
                            cityEn: 'Maadi',
                            cityAr: 'الزمالك / المعادي',
                            govEn: 'Cairo',
                            titleEn: 'Zamalek & Maadi Heritage Suite',
                            titleAr: 'جناح استثماري بالزمالك والمعادي',
                            price: 10600000,
                            img: 'assets/images/prop_penthouse.jpg',
                            unitType: 'Penthouse',
                            seedId: 9915,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // VIP Property Advisory Banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AqariColors.secondary.withValues(
                              alpha: 0.16,
                            ),
                            child: const Icon(
                              Icons.support_agent,
                              color: AqariColors.secondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr(
                                    'VIP Property Advisory',
                                    'استشارات عقارية VIP',
                                  ),
                                  style: AqariTypography.labelLg.copyWith(
                                    color: AqariColors.primary,
                                  ),
                                ),
                                Text(
                                  tr(
                                    'Private viewings & developer negotiations',
                                    'معاينات خاصة وتفاوض مع المطورين',
                                  ),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AqariColors.primaryContainer,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pushNamed(
                              AqariRouteNames.schedulePropertyViewing,
                            ),
                            child: Text(tr('Book Tour', 'احجز معاينة')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),

          // Unified Bottom Tab Bar (Home active = 0)
          const AqariBottomNav(currentIndex: 0),
        ],
      ),
    );
  }
}

class _FeaturedCarouselCard extends StatelessWidget {
  final int unitId;
  final String badge;
  final String subBadge;
  final String priceLabel;
  final String price;
  final String rightPill;
  final String title;
  final String location;
  final String specs;
  final String aiNote;
  final bool isFav;
  final VoidCallback onFavTap;
  final String unitType;
  final String? imageUrl;
  final AqariUnit? unit;

  const _FeaturedCarouselCard({
    this.unitId = 1,
    required this.badge,
    required this.subBadge,
    required this.priceLabel,
    required this.price,
    required this.rightPill,
    required this.title,
    required this.location,
    required this.specs,
    required this.aiNote,
    required this.isFav,
    required this.onFavTap,
    this.unitType = 'Villa',
    this.imageUrl,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final u = unit;
        if (u != null) {
          AqariAppState.instance.selectedUnit = u;
        } else {
          AqariAppState.instance.selectUnit(unitId);
        }
        Navigator.of(context).pushNamed(AqariRouteNames.propertyDetails);
      },
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AqariPropertyImage(
                unit: unit,
                unitId: unitId,
                unitType: unitType,
                title: title,
                imageUrl: imageUrl,
                width: 300,
                height: 158,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AqariColors.primaryContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badge,
                        style: AqariTypography.labelSm.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceBright.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        subBadge,
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: onFavTap,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: AqariColors.surfaceBright.withValues(
                      alpha: 0.9,
                    ),
                    child: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: isFav ? AqariColors.error : AqariColors.primary,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 12,
                right: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            priceLabel,
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondaryFixed,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '$price ${tr('EGP', 'ج.م')}',
                            style: AqariTypography.headlineSm.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLowest.withValues(
                          alpha: 0.85,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        rightPill,
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  location,
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    specs,
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.primary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer.withValues(
                      alpha: 0.45,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    aiNote,
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.onSecondaryFixed,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class _SpecCol extends StatelessWidget {
  final String label;
  final String val;
  const _SpecCol({required this.label, required this.val});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AqariTypography.labelSm.copyWith(
            color: AqariColors.onSurfaceVariant,
          ),
        ),
        Text(
          val,
          style: AqariTypography.labelLg.copyWith(color: AqariColors.primary),
        ),
      ],
    );
  }
}

class _HotspotCard extends StatelessWidget {
  final String badge;
  final String title;
  final String loc;
  final String price;
  final String cat;
  final VoidCallback onTap;

  const _HotspotCard({
    required this.badge,
    required this.title,
    required this.loc,
    required this.price,
    required this.cat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AqariColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AqariPropertyImage(
                  unitId: title.hashCode,
                  unitType: title.toLowerCase().contains('chalet') ||
                          title.contains('شاليه')
                      ? 'Chalet'
                      : 'Capital',
                  title: title,
                  width: double.infinity,
                  height: 82,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: AqariTypography.labelSm.copyWith(
                      color: Colors.white,
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            loc,
            style: AqariTypography.labelSm.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Divider(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                cat,
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
        ),
      ),
    );
  }
}

class _RegionTile extends StatelessWidget {
  final String name;
  final String count;
  final VoidCallback onTap;
  const _RegionTile({
    required this.name,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AqariColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 118,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
          ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AqariPropertyImage(
              unitId: name.hashCode,
              unitType: (name.contains('North Coast') || name.contains('الساحل'))
                  ? 'Chalet'
                  : (name.contains('Capital') || name.contains('العاصمة'))
                      ? 'Duplex'
                      : (name.contains('Zayed') || name.contains('زايد'))
                          ? 'Villa'
                          : 'Apartment',
              title: name,
              width: double.infinity,
              height: 54,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            name,
            style: AqariTypography.labelSm.copyWith(color: AqariColors.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            count,
            style: AqariTypography.labelSm.copyWith(
              color: AqariColors.onSurfaceVariant,
              fontSize: 9,
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}
