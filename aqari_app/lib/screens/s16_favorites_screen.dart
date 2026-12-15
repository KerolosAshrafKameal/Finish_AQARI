import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String _selectedSort = 'Recently Saved';
  bool _multiSelectMode = true;
  final Set<int> _selectedIds = {};

  final List<String> _sorts = const [
    'Recently Saved',
    'Lowest Price',
    'Highest Price',
    'Largest Area',
    'Available Only',
  ];

  String _sortLabel(String key) {
    switch (key) {
      case 'Lowest Price':
        return tr('Lowest Price', 'الأقل سعرًا');
      case 'Highest Price':
        return tr('Highest Price', 'الأعلى سعرًا');
      case 'Largest Area':
        return tr('Largest Area', 'الأكبر مساحة');
      case 'Available Only':
        return tr('Available Only', 'المتاح فقط');
      default:
        return tr('Recently Saved', 'المحفوظة حديثًا');
    }
  }

  List<Map<String, dynamic>> get _items {
    final st = AqariAppState.instance;
    final favUnits = st.allUnits
        .where((u) => st.isFavorite(u.unitId))
        .toList();
    if (_selectedSort == 'Lowest Price') {
      favUnits.sort((a, b) => a.listedPrice.compareTo(b.listedPrice));
    } else if (_selectedSort == 'Highest Price') {
      favUnits.sort((a, b) => b.listedPrice.compareTo(a.listedPrice));
    } else if (_selectedSort == 'Largest Area') {
      favUnits.sort((a, b) => b.areaSqm.compareTo(a.areaSqm));
    } else if (_selectedSort == 'Available Only') {
      favUnits.removeWhere((u) => u.status != 'published');
    }
    return favUnits
        .map(
          (u) => {
            'unit': u,
            'unitId': u.unitId,
            'id': u.unitId,
            'imageUrl': u.imageUrl,
            'title': u.localizedTitle,
            'location': u.locationLabel,
            'price': '${u.formattedPriceEgp} ${tr('EGP', 'ج.م')}',
            'specs': tr(
              '${u.bedrooms} Beds • ${u.bathrooms} Baths • ${u.areaSqm.round()} m²',
              '${u.bedrooms} غرف • ${u.bathrooms} حمامات • ${u.areaSqm.round()} م²',
            ),
            'sold': u.status == 'sold' || u.status == 'reserved',
          },
        )
        .toList();
  }

  void _showUndoToast(String message, {List<int> restoredIds = const []}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AqariColors.primaryContainer,
          behavior: SnackBarBehavior.floating,
          content: Text(
            message,
            style: AqariTypography.bodySm.copyWith(color: Colors.white),
          ),
          action: SnackBarAction(
            label: tr('UNDO', 'تراجع'),
            textColor: AqariColors.secondaryFixed,
            onPressed: () {
              for (final uid in restoredIds) {
                AqariSupabaseService.instance.toggleFavoriteUnit(uid);
              }
              setState(() {});
            },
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
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.primary,
          onPressed: () => aqariNavigateBack(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Favorites', 'المفضلة'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              tr('Curated Luxury Residences', 'عقاراتك المختارة والفاخرة'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Count + Select Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            tr(
                              '${_items.length} Saved Properties',
                              '${_items.length} عقارات محفوظة',
                            ),
                            style: AqariTypography.headlineSm.copyWith(
                              color: AqariColors.primary,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () => setState(
                          () => _multiSelectMode = !_multiSelectMode,
                        ),
                        child: Text(
                          _multiSelectMode
                              ? tr('Done', 'تم')
                              : tr('Select', 'تحديد'),
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // 5 Sort Chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _sorts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final s = _sorts[i];
                        final active = s == _selectedSort;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedSort = s),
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
                              _sortLabel(s),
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
                  const SizedBox(height: 12),

                  // Multi-select Batch Bar
                  if (_multiSelectMode && _items.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AqariColors.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Text(
                            tr('${_selectedIds.length} Selected', 'تم تحديد ${_selectedIds.length}'),
                            style: AqariTypography.labelLg.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AqariColors.secondary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.of(
                              context,
                            ).pushNamed(AqariRouteNames.propertyComparison),
                            child: Text(tr('Compare (${_selectedIds.length})', 'مقارنة (${_selectedIds.length})')),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () {
                              final removed = _selectedIds.toList();
                              for (final uid in removed) {
                                AqariSupabaseService.instance
                                    .toggleFavoriteUnit(uid);
                              }
                              setState(() => _selectedIds.clear());
                              _showUndoToast(
                                tr(
                                  'Removed ${removed.length} saved listings.',
                                  'تمت إزالة ${removed.length} عقارات محفوظة.',
                                ),
                                restoredIds: removed,
                              );
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _multiSelectMode = false),
                            child: Text(
                              tr('Cancel', 'إلغاء'),
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.secondaryFixed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (_items.isEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.bookmark_border,
                            size: 46,
                            color: AqariColors.secondary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            tr('No Saved Properties Yet', 'لا توجد عقارات محفوظة بعد'),
                            style: AqariTypography.headlineSm.copyWith(
                              color: AqariColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr(
                              'Bookmark luxury residences while browsing Explore to track AI valuations and compare options.',
                              'احفظ العقارات الفاخرة أثناء التصفح لمتابعة تقييمات الذكاء الاصطناعي ومقارنة الخيارات.',
                            ),
                            style: AqariTypography.bodySm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    ..._items.map((item) {
                      final int id = item['id'] as int;
                      final bool sold = item['sold'] as bool;
                      final bool checked = _selectedIds.contains(id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Opacity(
                          opacity: sold ? 0.72 : 1.0,
                          child: GestureDetector(
                            onTap: () {
                              AqariAppState.instance.selectUnit(id);
                              Navigator.of(context).pushNamed(
                                AqariRouteNames.propertyDetails,
                              );
                            },
                            child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(16),
                              border: checked && _multiSelectMode
                                  ? Border.all(
                                      color: AqariColors.secondary,
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            child: Row(
                              children: [
                                if (_multiSelectMode && !sold)
                                  Checkbox(
                                    value: checked,
                                    activeColor: AqariColors.primaryContainer,
                                    onChanged: (v) {
                                      setState(() {
                                        if (v == true) {
                                          _selectedIds.add(id);
                                        } else {
                                          _selectedIds.remove(id);
                                        }
                                      });
                                    },
                                  ),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: AqariPropertyImage(
                                    unit: item['unit'] as AqariUnit?,
                                    unitId: id,
                                    unitType: (item['title'] ?? '').toString(),
                                    title: (item['title'] ?? '').toString(),
                                    imageUrl: item['imageUrl'] as String?,
                                    width: 78,
                                    height: 78,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item['price'] as String,
                                              style: AqariTypography.labelLg
                                                  .copyWith(
                                                    color: sold
                                                        ? AqariColors.outline
                                                        : AqariColors.secondary,
                                                  ),
                                            ),
                                          ),
                                          if (sold)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AqariColors
                                                    .surfaceContainerHigh,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                tr('SOLD', 'تم البيع'),
                                                style: AqariTypography.labelSm
                                                    .copyWith(
                                                      color: AqariColors
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item['title'] as String,
                                        style: AqariTypography.labelLg.copyWith(
                                          color: AqariColors.primary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        item['location'] as String,
                                        style: AqariTypography.bodySm.copyWith(
                                          color: AqariColors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            item['specs'] as String,
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color: AqariColors.primary,
                                                ),
                                          ),
                                          if (sold)
                                            GestureDetector(
                                              onTap: () => _showUndoToast(
                                                tr(
                                                  'Finding similar El Gouna villas...',
                                                  'جارٍ البحث عن فيلات مشابهة في الجونة...',
                                                ),
                                              ),
                                              child: Text(
                                                tr('Find Similar', 'ابحث عن مشابه'),
                                                style: AqariTypography.labelSm
                                                    .copyWith(
                                                      color: AqariColors
                                                          .secondary,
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
                        ),
                      ),
                    );
                    }),
                  ],
                ],
              ),
            ),
          ),

          // Unified Bottom Nav Bar (Saved active = index 2)
          const AqariBottomNav(currentIndex: 2),
        ],
      ),
    );
  }
}
