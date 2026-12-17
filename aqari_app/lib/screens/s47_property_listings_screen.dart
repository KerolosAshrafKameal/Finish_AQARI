import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PropertyListingsScreen extends StatefulWidget {
  const PropertyListingsScreen({super.key});

  @override
  State<PropertyListingsScreen> createState() => _PropertyListingsScreenState();
}

class _PropertyListingsScreenState extends State<PropertyListingsScreen> {
  final List<String> _activeFilters = [
    'New Cairo, Egypt',
    'Villas & Penthouses',
    '15M - 45M EGP',
  ];
  String _sortBy = 'Recommended';
  int _viewMode = 1; // 0 grid, 1 list, 2 map
  final Set<int> _favorites = {0};
  final Set<int> _compareIds = {};

  String _filterLabel(String key) {
    switch (key) {
      case 'New Cairo, Egypt':
        return tr('New Cairo, Egypt', 'القاهرة الجديدة، مصر');
      case 'Villas & Penthouses':
        return tr('Villas & Penthouses', 'فيلات وبنتهاوس');
      case '15M - 45M EGP':
        return tr('15M - 45M EGP', '15 - 45 مليون ج.م');
      default:
        return key;
    }
  }

  String _sortLabel(String key) {
    switch (key) {
      case 'Newest First':
        return tr('Newest First', 'الأحدث أولًا');
      case 'Lowest Price':
        return tr('Lowest Price', 'الأقل سعرًا');
      case 'Highest Price':
        return tr('Highest Price', 'الأعلى سعرًا');
      case 'Largest Area':
        return tr('Largest Area', 'الأكبر مساحة');
      case 'Best Value (AI Score)':
        return tr('Best Value (AI Score)', 'أفضل قيمة (تقييم ذكي)');
      default:
        return tr('Recommended', 'موصى به');
    }
  }

  List<_ListingItem> get _listings => [
    _ListingItem(
      type: tr('STANDALONE VILLA', 'فيلا مستقلة'),
      title: tr('The Palm Sanctuary Signature Villa', 'فيلا ملاذ النخيل المميزة'),
      location: tr('Emaar Misr • Mivida, Golden Square, New Cairo', 'إعمار مصر • ميفيدا، المربع الذهبي، القاهرة الجديدة'),
      price: '34,500,000',
      listedAgo: tr('Listed 2d ago', 'منذ يومين'),
      topBadges: [
        ('Verified', tr('✓ VERIFIED', '✓ موثق')),
        ('Direct Developer', tr('Direct Developer', 'مباشرة من المطور')),
        ('Featured', tr('Featured', 'مميز')),
      ],
      beds: '5',
      baths: '6',
      area: '620',
      pricePerSqm: tr('55.6k', '55.6 ألف'),
      subMetaLabel: tr('Down Payment (15%):', 'المقدم (15%):'),
      subMetaVal: tr('5,750,000 EGP', '5,750,000 ج.م'),
      confidence: tr('98.4% Confidence', 'ثقة 98.4%'),
      askShort: tr('34.50M EGP', '34.50 مليون ج.م'),
      aiShort: tr('36.20M EGP', '36.20 مليون ج.م'),
      aiDelta: tr('4.7% Below Estimated Market Price', 'أقل بنسبة 4.7% من السعر السوقي التقديري'),
      aiInProgress: false,
    ),
    _ListingItem(
      type: tr('LUXURY PENTHOUSE', 'بنتهاوس فاخر'),
      title: tr('Skyline Golf Duplex Penthouse', 'بنتهاوس دوبلكس سكاي لاين جولف'),
      location: tr('Allegria, SODIC West, Sheikh Zayed', 'أليجريا، سوديك ويست، الشيخ زايد'),
      price: '22,800,000',
      listedAgo: tr('18% Cash Discount', 'خصم نقدي 18%'),
      topBadges: [
        ('Verified', tr('✓ VERIFIED', '✓ موثق')),
        ('Direct Owner Listing', tr('Direct Owner Listing', 'عرض مباشر من المالك')),
      ],
      beds: '4',
      baths: '4',
      area: '410',
      pricePerSqm: tr('55.6k', '55.6 ألف'),
      subMetaLabel: tr('Listed:', 'تاريخ الطرح:'),
      subMetaVal: tr('5 days ago', 'منذ 5 أيام'),
      confidence: tr('96.8% Confidence', 'ثقة 96.8%'),
      askShort: tr('22.80M EGP', '22.80 مليون ج.م'),
      aiShort: tr('23.95M EGP', '23.95 مليون ج.م'),
      aiDelta: tr('Below Estimated Market Price', 'أقل من السعر السوقي التقديري'),
      aiInProgress: false,
    ),
    _ListingItem(
      type: tr('WATERFRONT STANDALONE VILLA', 'فيلا مستقلة على الواجهة المائية'),
      title: tr('Waterfront Lagoon Luxury Villa', 'فيلا لاجون الفاخرة على المياه'),
      location: tr('Fanadir Bay, El Gouna, Red Sea', 'خليج فنادير، الجونة، البحر الأحمر'),
      price: '42,000,000',
      listedAgo: tr('Listed 1w ago', 'منذ أسبوع'),
      topBadges: [
        ('Verified', tr('✓ VERIFIED', '✓ موثق')),
        ('Rare Trophy Asset', tr('Rare Trophy Asset', 'أصل عقاري نادر')),
      ],
      beds: '5',
      baths: '6',
      area: '540',
      pricePerSqm: tr('77.7k', '77.7 ألف'),
      subMetaLabel: '',
      subMetaVal: '',
      confidence: tr('95.2% Confidence', 'ثقة 95.2%'),
      askShort: tr('42.00M EGP', '42.00 مليون ج.م'),
      aiShort: tr('42.00M EGP', '42.00 مليون ج.م'),
      aiDelta: tr('Fair Market Valuation', 'تقييم سوقي عادل'),
      aiInProgress: false,
    ),
    _ListingItem(
      type: tr('MODERN TOWNHOUSE', 'تاون هاوس حديث'),
      title: tr('Contemporary Limestone Townhouse', 'تاون هاوس لايمستون المعاصر'),
      location: tr('Swan Lake Residences, First Settlement, New Cairo', 'سوان ليك ريزيدنس، التجمع الأول، القاهرة الجديدة'),
      price: '18,500,000',
      listedAgo: tr('Just today', 'اليوم'),
      topBadges: [
        ('Direct Owner', tr('Direct Owner', 'من المالك مباشرة')),
        ('Ready to Move', tr('Ready to Move', 'جاهز للسكن')),
      ],
      beds: '3',
      baths: '4',
      area: '285',
      pricePerSqm: tr('64.9k', '64.9 ألف'),
      subMetaLabel: tr('Payment Structure:', 'نظام السداد:'),
      subMetaVal: tr('Flexible 4-Yr Resale Terms', 'شروط إعادة بيع مرنة لمدة 4 سنوات'),
      confidence: '',
      askShort: '',
      aiShort: '',
      aiDelta: '',
      aiInProgress: true,
    ),
  ];

  void _openSortSheet() {
    final options = [
      'Recommended',
      'Newest First',
      'Lowest Price',
      'Highest Price',
      'Largest Area',
      'Best Value (AI Score)',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: AqariColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((opt) {
            final selected = _sortBy == opt;
            return ListTile(
              title: Text(
                _sortLabel(opt),
                style: AqariTypography.labelLg.copyWith(
                  color: selected ? AqariColors.primary : AqariColors.onSurface,
                ),
              ),
              trailing: selected
                  ? const Icon(Icons.check, color: AqariColors.secondary)
                  : null,
              onTap: () {
                setState(() => _sortBy = opt);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.primary),
          onPressed: () => Navigator.maybePop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              tr('AQARI', 'عقاري'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 2.0,
                fontSize: 9,
              ),
            ),
            Text(
              tr('Listings Catalog', 'دليل العقارات'),
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.primary, fontSize: 16),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 21, color: AqariColors.primary),
            onPressed: () =>
                Navigator.of(context).pushNamed(AqariRouteNames.searchResults),
          ),
          Stack(
            children: [
              IconButton(
                icon:
                    const Icon(Icons.tune, size: 21, color: AqariColors.primary),
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AqariRouteNames.advancedFilters),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: const BoxDecoration(
                    color: AqariColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${_activeFilters.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AqariProfileAvatar(radius: 15),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AqariColors.secondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tr('EXCLUSIVE PORTFOLIO', 'محفظة عقارية حصرية'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                    Image.asset('assets/images/logo.png', height: 22),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tr('Discover Properties', 'اكتشف العقارات'),
                  style: AqariTypography.headlineLg
                      .copyWith(color: AqariColors.primary),
                ),
                const SizedBox(height: 2),
                Text(
                  tr(
                    '142 Prime Residences Available • New Cairo & Sheikh Zayed',
                    '142 وحدة متميزة متاحة • القاهرة الجديدة والشيخ زايد',
                  ),
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                const SizedBox(height: 12),

                // Active Filter Chips Carousel
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ..._activeFilters.map((f) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Chip(
                            label: Text(
                              _filterLabel(f),
                              style: AqariTypography.labelMd
                                  .copyWith(color: AqariColors.onSurface),
                            ),
                            backgroundColor: AqariColors.surfaceContainerHigh,
                            deleteIcon: const Icon(Icons.close, size: 15),
                            onDeleted: () =>
                                setState(() => _activeFilters.remove(f)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                              side: BorderSide.none,
                            ),
                          ),
                        );
                      }),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _activeFilters
                              ..clear()
                              ..addAll([
                                'New Cairo, Egypt',
                                'Villas & Penthouses',
                                '15M - 45M EGP',
                              ]);
                          });
                        },
                        child: Text(
                          tr('Reset', 'إعادة ضبط'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Controls Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: _openSortSheet,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AqariColors.primaryContainer
                                  .withValues(alpha: 0.04),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.swap_vert,
                                size: 18, color: AqariColors.secondary),
                            const SizedBox(width: 6),
                            Text(
                              tr('Sort: ', 'الترتيب: '),
                              style: AqariTypography.labelMd.copyWith(
                                  color: AqariColors.onSurfaceVariant),
                            ),
                            Text(
                              _sortLabel(_sortBy),
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.expand_more,
                                size: 16, color: AqariColors.outline),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _viewModeBtn(0, Icons.grid_view),
                          _viewModeBtn(1, Icons.view_list),
                          _viewModeBtn(2, Icons.map_outlined),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Property Cards Stream
                ...List.generate(_listings.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _buildListingCard(i, _listings[i]),
                  );
                }),

                // Pagination Footer
                Center(
                  child: Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AqariColors.secondary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr('Showing 4 of 142 residences', 'عرض 4 من أصل 142 وحدة'),
                        style: AqariTypography.bodySm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: 260,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.surfaceContainerHigh,
                            foregroundColor: AqariColors.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  tr(
                                    'Loading next luxury residences...',
                                    'جارٍ تحميل المزيد من العقارات الفاخرة...',
                                  ),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.expand_circle_down_outlined,
                              size: 18),
                          label: Text(tr('Load More Properties', 'تحميل المزيد من العقارات')),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Floating Comparison Dock
          if (_compareIds.isNotEmpty)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AqariColors.primaryContainer,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color:
                          AqariColors.primaryContainer.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AqariColors.onPrimary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.balance,
                          size: 20, color: AqariColors.secondaryFixed),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tr(
                              '${_compareIds.length} ${_compareIds.length == 1 ? 'Property' : 'Properties'} Selected • Max 3',
                              'تم تحديد ${_compareIds.length} ${_compareIds.length == 1 ? 'عقار' : 'عقارات'} • الحد الأقصى 3',
                            ),
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.secondaryFixed,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _compareIds
                                .map((idx) => _listings[idx].title)
                                .join('، '),
                            style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.surfaceContainerHighest),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _compareIds.clear()),
                      icon: const Icon(Icons.close,
                          size: 18, color: AqariColors.onPrimaryContainer),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.secondary,
                        foregroundColor: AqariColors.onSecondary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.propertyComparison),
                      child: Text(tr('Compare', 'مقارنة')),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _viewModeBtn(int idx, IconData icon) {
    final active = _viewMode == idx;
    return InkWell(
      onTap: () => setState(() => _viewMode = idx),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 32,
        decoration: BoxDecoration(
          color: active
              ? AqariColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: active ? AqariColors.primary : AqariColors.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildListingCard(int index, _ListingItem item) {
    final fav = _favorites.contains(index);
    final comparing = _compareIds.contains(index);

    return Container(
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AqariColors.primaryContainer.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Image Frame
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AqariPropertyImage(
                  unitId: index + 1,
                  unitType: item.title,
                  title: item.title,
                  fit: BoxFit.cover,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.3),
                        Colors.transparent,
                        AqariColors.primary.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  right: 54,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: item.topBadges.map((b) {
                      final key = b.$1;
                      final label = b.$2;
                      final isGold =
                          key == 'Featured' || key == 'Ready to Move' || key == 'Rare Trophy Asset';
                      final isVerified = key == 'Verified';
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: isGold
                              ? AqariColors.secondaryContainer
                              : isVerified
                                  ? AqariColors.surfaceContainerLowest
                                      .withValues(alpha: 0.92)
                                  : AqariColors.primary.withValues(alpha: 0.84),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          label,
                          style: AqariTypography.labelSm.copyWith(
                            color: isGold
                                ? AqariColors.onSecondaryContainer
                                : isVerified
                                    ? AqariColors.primary
                                    : AqariColors.onPrimary,
                            fontSize: 10,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (fav) {
                          _favorites.remove(index);
                        } else {
                          _favorites.add(index);
                        }
                      });
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLowest
                            .withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        fav ? Icons.favorite : Icons.favorite_border,
                        size: 20,
                        color: fav
                            ? AqariColors.error
                            : AqariColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('ASKING PRICE', 'السعر المطلوب'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onPrimary.withValues(alpha: 0.8),
                              fontSize: 9,
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                item.price,
                                style: AqariTypography.headlineMd.copyWith(
                                    color: AqariColors.surfaceContainerLowest),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                tr('EGP', 'ج.م'),
                                style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.secondaryFixed),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.listedAgo,
                          style: AqariTypography.labelSm.copyWith(
                              color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Card Body
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.type,
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.secondary),
                ),
                const SizedBox(height: 2),
                Text(
                  item.title,
                  style: AqariTypography.headlineSm
                      .copyWith(color: AqariColors.primary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 15, color: AqariColors.secondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.location,
                        style: AqariTypography.bodySm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Spec Grid
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _specMini(Icons.bed_outlined, item.beds, tr('Beds', 'الغرف')),
                      _specMini(Icons.shower_outlined, item.baths, tr('Baths', 'الحمامات')),
                      _specMini(Icons.square_foot, item.area, tr('m²', 'م²')),
                      _specMini(
                          Icons.payments_outlined, item.pricePerSqm, tr('EGP/m²', 'ج.م/م²')),
                    ],
                  ),
                ),

                if (item.subMetaLabel.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.subMetaLabel,
                        style: AqariTypography.bodySm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                      Text(
                        item.subMetaVal,
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),

                // AI Price Insight Box
                if (item.aiInProgress)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.model_training,
                            size: 18, color: AqariColors.secondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('AI Valuation in progress', 'التقييم الذكي قيد التنفيذ'),
                                style: AqariTypography.labelMd
                                    .copyWith(color: AqariColors.primary),
                              ),
                              Text(
                                tr('Syncing recent Swan Lake deed registries', 'جارٍ مزامنة سجلات عقود سوان ليك الحديثة'),
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.hourglass_empty,
                            size: 18, color: AqariColors.outline),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.auto_awesome,
                                    size: 15, color: AqariColors.secondary),
                                const SizedBox(width: 5),
                                Text(
                                  tr('AQARI VALUATION', 'تقييم عقاري الذكي'),
                                  style: AqariTypography.labelSm
                                      .copyWith(color: AqariColors.secondary),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AqariColors.secondaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                item.confidence,
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSecondaryContainer,
                                    fontSize: 9),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Asking Price', 'السعر المطلوب'),
                                    style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                        fontSize: 10),
                                  ),
                                  Text(
                                    item.askShort,
                                    style: AqariTypography.labelLg
                                        .copyWith(color: AqariColors.primary),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('AI Market Value', 'القيمة السوقية الذكية'),
                                    style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                        fontSize: 10),
                                  ),
                                  Text(
                                    item.aiShort,
                                    style: AqariTypography.labelLg
                                        .copyWith(color: AqariColors.secondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '✦  ${item.aiDelta}',
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),

                // CTA Row
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.primaryContainer,
                            foregroundColor: AqariColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.propertyDetails),
                          icon: const Icon(Icons.arrow_forward, size: 17),
                          label: Text(tr('View Details', 'عرض التفاصيل')),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 46,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: comparing
                              ? AqariColors.primary
                              : AqariColors.surfaceContainerHigh,
                          foregroundColor: comparing
                              ? AqariColors.onPrimary
                              : AqariColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            if (comparing) {
                              _compareIds.remove(index);
                            } else if (_compareIds.length < 3) {
                              _compareIds.add(index);
                            }
                          });
                        },
                        icon: const Icon(Icons.compare_arrows, size: 17),
                        label: Text(
                          comparing
                              ? tr('Selected ✓', 'محدد ✓')
                              : tr('Compare', 'مقارنة'),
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
    );
  }

  Widget _specMini(IconData icon, String val, String label) {
    return Column(
      children: [
        Icon(icon, size: 17, color: AqariColors.primary),
        const SizedBox(height: 2),
        Text(val,
            style: AqariTypography.labelMd.copyWith(
                color: AqariColors.primary, fontWeight: FontWeight.w700)),
        Text(label,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 9)),
      ],
    );
  }
}

class _ListingItem {
  final String type;
  final String title;
  final String location;
  final String price;
  final String listedAgo;
  final List<(String, String)> topBadges;
  final String beds;
  final String baths;
  final String area;
  final String pricePerSqm;
  final String subMetaLabel;
  final String subMetaVal;
  final String confidence;
  final String askShort;
  final String aiShort;
  final String aiDelta;
  final bool aiInProgress;

  const _ListingItem({
    required this.type,
    required this.title,
    required this.location,
    required this.price,
    required this.listedAgo,
    required this.topBadges,
    required this.beds,
    required this.baths,
    required this.area,
    required this.pricePerSqm,
    required this.subMetaLabel,
    required this.subMetaVal,
    required this.confidence,
    required this.askShort,
    required this.aiShort,
    required this.aiDelta,
    required this.aiInProgress,
  });
}
