import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  bool _isMapView = false;
  String _selectedCategory = 'All';
  int _selectedPinIndex = 0;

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
    super.dispose();
  }

  final List<String> _categories = const [
    'All',
    'Villas',
    'Penthouses',
    'Branded Residences',
    'Townhouses',
    'Commercial',
    'Administrative',
  ];

  String _catLabel(String key) {
    switch (key) {
      case 'Villas':
        return tr('Villas', 'فيلات');
      case 'Penthouses':
        return tr('Penthouses', 'بنتهاوس');
      case 'Branded Residences':
        return tr('Branded Residences', 'وحدات فاخرة بعلامات تجارية');
      case 'Townhouses':
        return tr('Townhouses', 'تاون هاوس');
      case 'Commercial':
        return tr('Commercial', 'تجاري');
      case 'Administrative':
        return tr('Administrative', 'إداري');
      default:
        return tr('All', 'الكل');
    }
  }

  List<Map<String, String>> get _mapPins => [
    {
      'price': tr('28.5M EGP', '28.5 مليون ج.م'),
      'title': tr('Mivida Exclusive Park Villa', 'فيلا ميفيدا بارك الحصرية'),
      'loc': tr('New Cairo • 5th Settlement', 'القاهرة الجديدة • التجمع الخامس'),
      'specs': tr('5 Beds • 580 m²', '5 غرف • 580 م²'),
    },
    {
      'price': tr('32.0M EGP', '32.0 مليون ج.م'),
      'title': tr('Marassi Marina Residences', 'مراسي مارينا ريزيدنس'),
      'loc': tr('Sidi Abdel Rahman • North Coast', 'سيدي عبد الرحمن • الساحل الشمالي'),
      'specs': tr('4 Beds • 390 m²', '4 غرف • 390 م²'),
    },
    {
      'price': tr('16.2M EGP', '16.2 مليون ج.م'),
      'title': tr('Verona Heights Sky Duplex', 'دوبلكس فيرونا هايتس العلوي'),
      'loc': tr('New Capital • R7 District', 'العاصمة الإدارية • الحي السابع'),
      'specs': tr('3 Beds • 245 m²', '3 غرف • 245 م²'),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: AqariAppState.instance.lockedRole == 'investor'
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                color: AqariColors.primary,
                onPressed: () => aqariNavigateBack(context),
              ),
        titleSpacing:
            AqariAppState.instance.lockedRole == 'investor' ? 20 : 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('AQARI LUXURY', 'عقاري الفاخرة'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 1.0,
              ),
            ),
            Text(
              tr('Explore', 'استكشاف'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: AqariProfileAvatar(radius: 15),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header + Map/List Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('CURATED PORTFOLIO', 'محفظة عقارية مختارة'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                              letterSpacing: 0.9,
                            ),
                          ),
                          Text(
                            tr('Explore Properties', 'استكشف العقارات'),
                            style: AqariTypography.headlineMd.copyWith(
                              color: AqariColors.primary,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () =>
                            setState(() => _isMapView = !_isMapView),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primaryContainer,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(
                          _isMapView
                              ? Icons.view_list_rounded
                              : Icons.map_outlined,
                          size: 18,
                        ),
                        label: Text(
                          _isMapView
                              ? tr('List View', 'عرض القائمة')
                              : tr('Map View', 'عرض الخريطة'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Search + Filter with Badge 2
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AqariColors.primaryContainer.withValues(
                                  alpha: 0.04,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search,
                                color: AqariColors.outline,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  onSubmitted: (val) {
                                    AqariAppState.instance.setSearchQuery(val);
                                    Navigator.of(context)
                                        .pushNamed(AqariRouteNames.searchResults);
                                  },
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: tr(
                                      'Search compound, area, or developer...',
                                      'ابحث عن كمبوند أو منطقة أو مطور...',
                                    ),
                                    hintStyle: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.outline,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(AqariRouteNames.advancedFilters),
                            child: Container(
                              width: 48,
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
                          Positioned(
                            top: -4,
                            right: -4,
                            child: Container(
                              width: 18,
                              height: 18,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AqariColors.secondary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '2',
                                style: AqariTypography.labelSm.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.aiPricePrediction),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: AqariColors.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 16,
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
                  const SizedBox(height: 12),

                  // Category Pills
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final cat = _categories[idx];
                        final active = cat == _selectedCategory;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.primaryContainer
                                  : AqariColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _catLabel(cat),
                              style: AqariTypography.labelMd.copyWith(
                                color: active
                                    ? Colors.white
                                    : AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_isMapView) ...[
                    _buildInteractiveMapCanvas(),
                  ] else ...[
                    _buildDefaultListBody(),
                  ],
                ],
              ),
            ),
          ),

          // Unified Bottom Nav
          AqariBottomNav(
            currentIndex:
                AqariAppState.instance.lockedRole == 'investor' ? -1 : 1,
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveMapCanvas() {
    final pin = _mapPins[_selectedPinIndex];
    return Column(
      children: [
        Container(
          height: 300,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AqariColors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: 0.16,
                  child: AqariPropertyImage(
                    unitId: _selectedPinIndex + 10,
                    unitType: 'Apartment',
                    title: pin['title'] ?? 'Egypt Map',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr(
                      'New Cairo • Sheikh Zayed • North Coast',
                      'القاهرة الجديدة • الشيخ زايد • الساحل الشمالي',
                    ),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 84,
                left: 34,
                child: _MapPricePin(
                  price: tr('28.5M EGP', '28.5 مليون ج.م'),
                  selected: _selectedPinIndex == 0,
                  onTap: () => setState(() => _selectedPinIndex = 0),
                ),
              ),
              Positioned(
                top: 132,
                right: 28,
                child: _MapPricePin(
                  price: tr('32.0M EGP', '32.0 مليون ج.م'),
                  selected: _selectedPinIndex == 1,
                  onTap: () => setState(() => _selectedPinIndex = 1),
                ),
              ),
              Positioned(
                bottom: 58,
                left: 96,
                child: _MapPricePin(
                  price: tr('16.2M EGP', '16.2 مليون ج.م'),
                  selected: _selectedPinIndex == 2,
                  onTap: () => setState(() => _selectedPinIndex = 2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AqariPropertyImage(
                  unitId: _selectedPinIndex + 1,
                  unitType: 'Villa',
                  title: pin['title'] ?? 'Egypt Property',
                  width: 78,
                  height: 78,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pin['price']!,
                      style: AqariTypography.labelLg.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                    Text(
                      pin['title']!,
                      style: AqariTypography.labelLg.copyWith(
                        color: AqariColors.primary,
                      ),
                    ),
                    Text(
                      pin['loc']!,
                      style: AqariTypography.bodySm.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      pin['specs']!,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultListBody() {
    final destinations = [
      {'name': tr('New Cairo', 'القاهرة الجديدة'), 'count': tr('412 Listings', '412 عقارًا')},
      {'name': tr('Sheikh Zayed', 'الشيخ زايد'), 'count': tr('286 Listings', '286 عقارًا')},
      {'name': tr('New Capital', 'العاصمة الإدارية'), 'count': tr('340 Listings', '340 عقارًا')},
      {'name': tr('North Coast', 'الساحل الشمالي'), 'count': tr('195 Listings', '195 عقارًا')},
      {'name': tr('El Gouna', 'الجونة'), 'count': tr('94 Listings', '94 عقارًا')},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Prime Destinations', 'وجهات مميزة'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 128,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: destinations.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final d = destinations[i];
              return Container(
                width: 132,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AqariPropertyImage(
                        unitId: d['name']!.hashCode,
                        unitType: d['name']!.contains('North Coast') ||
                                d['name']!.contains('الساحل')
                            ? 'Chalet'
                            : 'Apartment',
                        title: d['name']!,
                        width: double.infinity,
                        height: 54,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      d['name']!,
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      d['count']!,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        Text(
          tr('Featured Compounds', 'مجمعات سكنية مميزة'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
          ),
        ),
        const SizedBox(height: 10),
        for (final unit in AqariAppState.instance.publishedUnits.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                AqariAppState.instance.selectUnit(unit.unitId);
                Navigator.of(context)
                    .pushNamed(AqariRouteNames.propertyDetails);
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AqariPropertyImage(
                        unit: unit,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AqariColors.secondaryContainer.withValues(
                                alpha: 0.6,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              unit.handoverLabel,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSecondaryFixed,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            unit.localizedTitle,
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            unit.locationLabel,
                            style: AqariTypography.bodySm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${unit.formattedPriceEgp} ${tr('EGP', 'ج.م')}',
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),

        Text(
          tr('Recommended for You', 'موصى به لك'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
          ),
        ),
        const SizedBox(height: 10),
        for (final unit in AqariAppState.instance.publishedUnits.take(6)) ...[
          GestureDetector(
            onTap: () {
              AqariAppState.instance.selectUnit(unit.unitId);
              Navigator.of(context).pushNamed(AqariRouteNames.propertyDetails);
            },
            child: _RecommendedExploreCard(
              id: 'unit_${unit.unitId}',
              unit: unit,
              title: unit.localizedTitle,
              location: unit.locationLabel,
              price: '${unit.formattedPriceEgp} ${tr('EGP', 'ج.م')}',
              specs: tr(
                '${unit.bedrooms} Beds • ${unit.bathrooms} Baths • ${unit.areaSqm.round()} m²',
                '${unit.bedrooms} غرف • ${unit.bathrooms} حمامات • ${unit.areaSqm.round()} م²',
              ),
              isFavorite: AqariAppState.instance.isFavorite(unit.unitId),
              onToggleFavorite: () {
                AqariSupabaseService.instance.toggleFavoriteUnit(unit.unitId);
                setState(() {});
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _MapPricePin extends StatelessWidget {
  final String price;
  final bool selected;
  final VoidCallback onTap;

  const _MapPricePin({
    required this.price,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AqariColors.secondary
              : AqariColors.primaryContainer,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          price,
          style: AqariTypography.labelSm.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

class _RecommendedExploreCard extends StatelessWidget {
  final String id;
  final AqariUnit? unit;
  final String title;
  final String location;
  final String price;
  final String specs;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const _RecommendedExploreCard({
    required this.id,
    this.unit,
    required this.title,
    required this.location,
    required this.price,
    required this.specs,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                unitId: unit?.unitId ?? id.hashCode,
                unitType: unit?.unitType ?? 'Apartment',
                title: title,
                imageUrl: unit?.imageUrl,
                width: double.infinity,
                height: 150,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: onToggleFavorite,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: AqariColors.surfaceBright.withValues(
                      alpha: 0.9,
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: isFavorite
                          ? AqariColors.error
                          : AqariColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  price,
                  style: AqariTypography.headlineSm.copyWith(
                    color: AqariColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  location,
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  specs,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
