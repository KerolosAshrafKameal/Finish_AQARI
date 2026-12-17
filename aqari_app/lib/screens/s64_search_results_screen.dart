import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final TextEditingController _searchCtrl;
  final String _uxState = 'results';
  late List<String> _chips;

  @override
  void initState() {
    super.initState();
    final st = AqariAppState.instance;
    st.addListener(_onStateChanged);
    _searchCtrl = TextEditingController(text: st.searchQuery);
    _chips = _buildInitialChips();
    Future.microtask(() => AqariSupabaseService.instance.loadCatalogAndUserData());
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  List<String> _buildInitialChips() {
    final st = AqariAppState.instance;
    if (!st.filtersApplied) {
      return const [];
    }
    return [
      tr(
        '${st.minPriceM.round()}M – ${st.maxPriceM.round()}M EGP',
        '${st.minPriceM.round()} – ${st.maxPriceM.round()} مليون ج.م',
      ),
      if (st.filterTypes.isNotEmpty) st.filterTypes.join(', '),
      if (st.filterBeds != 'Any')
        tr('${st.filterBeds} Beds', '${st.filterBeds} غرف'),
    ];
  }

  List<_ResultCardData> get _filteredCards {
    final st = AqariAppState.instance;
    final matchingUnits = st.filterUnits(queryOverride: _searchCtrl.text);
    return matchingUnits.map((AqariUnit u) {
      final rateK = (u.pricePerSqm / 1000.0).toStringAsFixed(1);
      return _ResultCardData(
        unitId: u.unitId,
        unit: u,
        type: u.unitType,
        priceM: u.listedPriceMillions,
        areaSqm: u.areaSqm,
        locationPill: u.locationLabel,
        aiPill: u.predictedPrice != null
            ? tr('AI Fair Market Estimate', 'تقدير الذكاء الاصطناعي عادل')
            : tr('Verified Listing', 'عقار موثق'),
        statusPill: u.handoverLabel.toUpperCase(),
        developer: u.developerName.toUpperCase(),
        title: u.localizedTitle,
        price: u.formattedPriceEgp,
        subPrice: u.downPayment > 0
            ? tr(
                '${(u.downPayment / 1000000).toStringAsFixed(2)}M Down Payment',
                '${(u.downPayment / 1000000).toStringAsFixed(2)} مليون ج.م مقدم',
              )
            : tr('Full Cash / Direct Plan', 'كاش أو خطة سداد مباشرة'),
        beds: '${u.bedrooms}',
        baths: '${u.bathrooms}',
        area: tr('${u.areaSqm.round()} m²', '${u.areaSqm.round()} م²'),
        rate: tr('${rateK}K', '$rateK ألف'),
        cta: tr('Book Viewing Request', 'احجز طلب معاينة'),
        ctaIcon: Icons.calendar_month,
      );
    }).toList();
  }

  @override
  void dispose() {
    AqariAppState.instance.removeListener(_onStateChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCards;
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.onSurface),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          tr('Search Results', 'نتائج البحث'),
          style:
              AqariTypography.headlineSm.copyWith(color: AqariColors.onSurface),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 108),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AqariColors.primaryContainer
                            .withValues(alpha: 0.04),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search,
                          size: 20, color: AqariColors.outline),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) {
                            AqariAppState.instance.setSearchQuery(v);
                            setState(() {});
                          },
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: tr(
                              'Search compounds, regions...',
                              'ابحث عن الكمبوندات والمناطق...',
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close,
                            size: 18, color: AqariColors.outline),
                        onPressed: () {
                          _searchCtrl.clear();
                          AqariAppState.instance.setSearchQuery('');
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Breadcrumb & Count
                Text(
                  tr(
                    'EGYPT • LIVE SUPABASE CATALOG',
                    'مصر • دليل العقارات المباشر',
                  ),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr(
                        '${filtered.length} Properties Found',
                        '${filtered.length} عقاراً متاحاً',
                      ),
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Control Bar
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.advancedFilters),
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AqariColors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.tune,
                                size: 16, color: AqariColors.onPrimary),
                            const SizedBox(width: 5),
                            Text(tr('Filters', 'تصفية'),
                                style: AqariTypography.labelMd
                                    .copyWith(color: AqariColors.onPrimary)),
                            const SizedBox(width: 5),
                            CircleAvatar(
                              radius: 9,
                              backgroundColor: AqariColors.secondaryFixed,
                              child: Text(
                                '${_chips.length}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AqariColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tr('Recommended', 'موصى به'),
                                style: AqariTypography.labelMd
                                    .copyWith(color: AqariColors.onSurface),
                                overflow: TextOverflow.ellipsis),
                            const Icon(Icons.expand_more, size: 17),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                const SizedBox(height: 10),

                // Filter Chips Carousel
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ..._chips.map((c) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Chip(
                              label: Text(
                                c,
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSecondaryContainer),
                              ),
                              backgroundColor: AqariColors.secondaryContainer
                                  .withValues(alpha: 0.45),
                              deleteIcon: const Icon(Icons.close, size: 14),
                              onDeleted: () =>
                                  setState(() => _chips.remove(c)),
                            ),
                          )),
                      TextButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          AqariAppState.instance.resetFilters();
                          setState(() {
                            _chips
                              ..clear()
                              ..addAll(_buildInitialChips());
                          });
                        },
                        child: Text(tr('Reset All', 'إعادة ضبط الكل'),
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.secondary)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (_uxState == 'loading')
                  _buildLoadingState()
                else if (_uxState == 'noResults' || filtered.isEmpty)
                  _buildEmptyState()
                else if (_uxState == 'error')
                  _buildErrorState()
                else ...[
                  ...List.generate(
                      filtered.length, (i) => _buildResultCard(i, filtered[i])),
                  // Featured Compound Advisory Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('FEATURED COMPOUND', 'كمبوند مميز'),
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.secondaryFixed),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                tr(
                                  'Need bespoke advisory?',
                                  'هل تحتاج إلى استشارة خاصة؟',
                                ),
                                style: AqariTypography.headlineSm.copyWith(
                                    color: AqariColors.onPrimary),
                              ),
                              Text(
                                tr(
                                  'Our Cairo private portfolio directors can curate unlisted estates.',
                                  'يمكن لمديري المحافظ الخاصة لدينا في القاهرة ترشيح عقارات حصرية غير معلنة.',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                    color: AqariColors.onPrimaryContainer),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Image.asset('assets/images/logo.png', height: 42),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(int i, _ResultCardData c) {
    final fav = AqariAppState.instance.isFavorite(c.unitId);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AqariColors.primaryContainer.withValues(alpha: 0.05),
            blurRadius: 12,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AqariPropertyImage(
                  unit: c.unit,
                  unitId: c.unitId,
                  unitType: c.type,
                  title: c.title,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: AqariColors.primaryContainer
                              .withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(c.locationPill,
                            style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onPrimary, fontSize: 10)),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest
                              .withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(c.aiPill,
                            style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.emeraldText, fontSize: 10)),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: InkWell(
                    onTap: () {
                      AqariSupabaseService.instance.toggleFavoriteUnit(c.unitId);
                      setState(() {});
                    },
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: AqariColors.surfaceContainerLowest
                          .withValues(alpha: 0.9),
                      child: Icon(
                        fav ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: fav ? AqariColors.error : AqariColors.onSurface,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryFixed,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(c.statusPill,
                        style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.primary, fontSize: 10)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.developer,
                    style: AqariTypography.labelSm
                        .copyWith(color: AqariColors.outline)),
                Text(c.title,
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.onSurface)),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(c.price,
                        style: AqariTypography.headlineMd
                            .copyWith(color: AqariColors.primary)),
                    const SizedBox(width: 4),
                    Text(tr('EGP', 'ج.م'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.secondary)),
                    const Spacer(),
                    Text(c.subPrice,
                        style: AqariTypography.bodySm
                            .copyWith(color: AqariColors.outline)),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _cell(tr('Beds', 'غرف'), c.beds),
                      _cell(tr('Baths', 'حمامات'), c.baths),
                      _cell(tr('Built-Up', 'المباني'), c.area),
                      _cell(tr('Rate/m²', 'السعر/م²'), c.rate),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.primary,
                            foregroundColor: AqariColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            AqariAppState.instance.selectUnit(c.unitId);
                            Navigator.of(
                              context,
                            ).pushNamed(AqariRouteNames.propertyDetails);
                          },
                          icon: Icon(c.ctaIcon, size: 17),
                          label: Text(c.cta),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        AqariAppState.instance.selectUnit(c.unitId);
                        Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.propertyInquiry);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.chat_bubble_outline,
                            size: 19, color: AqariColors.emeraldText),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(String k, String v) {
    return Column(
      children: [
        Text(k,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.outline, fontSize: 10)),
        Text(v,
            style: AqariTypography.labelMd
                .copyWith(color: AqariColors.onSurface)),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: List.generate(
        2,
        (_) => Container(
          height: 220,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 36,
            backgroundColor: AqariColors.surfaceContainerHigh,
            child: Icon(Icons.travel_explore,
                size: 36, color: AqariColors.secondary),
          ),
          const SizedBox(height: 14),
          Text(
            tr('No Properties Found', 'لم يتم العثور على عقارات'),
            style: AqariTypography.headlineMd
                .copyWith(color: AqariColors.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'No properties matched your criteria. Try adjusting filters or broadening your search radius.',
              'لا توجد عقارات مطابقة لمعاييرك. جرّب تعديل عوامل التصفية أو توسيع نطاق البحث.',
            ),
            textAlign: TextAlign.center,
            style:
                AqariTypography.bodyMd.copyWith(color: AqariColors.outline),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AqariColors.primary,
              foregroundColor: AqariColors.onPrimary,
            ),
            onPressed: () {
              _searchCtrl.clear();
              AqariAppState.instance.setSearchQuery('');
              AqariAppState.instance.resetFilters();
              setState(() => _chips.clear());
            },
            child: Text(tr('Clear All Filters', 'مسح جميع الفلاتر')),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 36,
            backgroundColor: AqariColors.errorContainer,
            child: Icon(Icons.wifi_off, size: 36, color: AqariColors.error),
          ),
          const SizedBox(height: 14),
          Text(
            tr('Connection Interrupted', 'انقطع الاتصال'),
            style: AqariTypography.headlineMd
                .copyWith(color: AqariColors.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Unable to reach server. Please check your network connection and reload your search query.',
              'تعذر الاتصال بالخادم. يرجى التحقق من اتصال الشبكة وإعادة تحميل البحث.',
            ),
            textAlign: TextAlign.center,
            style:
                AqariTypography.bodyMd.copyWith(color: AqariColors.outline),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AqariColors.primary,
              foregroundColor: AqariColors.onPrimary,
            ),
            onPressed: () {
              AqariSupabaseService.instance.loadCatalogAndUserData();
              setState(() {});
            },
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(tr('Retry Search', 'إعادة البحث')),
          ),
        ],
      ),
    );
  }
}

class _ResultCardData {
  final int unitId;
  final AqariUnit? unit;
  final String type;
  final double priceM;
  final double areaSqm;
  final String locationPill;
  final String aiPill;
  final String statusPill;
  final String developer;
  final String title;
  final String price;
  final String subPrice;
  final String beds;
  final String baths;
  final String area;
  final String rate;
  final String cta;
  final IconData ctaIcon;

  const _ResultCardData({
    required this.unitId,
    this.unit,
    required this.type,
    required this.priceM,
    required this.areaSqm,
    required this.locationPill,
    required this.aiPill,
    required this.statusPill,
    required this.developer,
    required this.title,
    required this.price,
    required this.subPrice,
    required this.beds,
    required this.baths,
    required this.area,
    required this.rate,
    required this.cta,
    required this.ctaIcon,
  });
}
