import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_property_image.dart';

class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  String _selectedFilter = 'all';
  String _sortMode = 'Newest';
  final TextEditingController _searchCtrl = TextEditingController();

  List<Map<String, dynamic>> get _listings {
    return AqariAppState.instance.ownerUnits.map((u) {
      return {
        'unitId': u.unitId,
        'unit': u,
        'imageUrl': u.imageUrl,
        'title': u.title,
        'titleAr': u.titleAr,
        'loc': u.locationLabel,
        'locAr': u.locationLabel,
        'type': u.unitType,
        'typeAr': u.unitType,
        'typeKey': u.unitType.toLowerCase(),
        'area': '${u.areaSqm.round()} m²',
        'areaAr': '${u.areaSqm.round()} م²',
        'beds': '${u.bedrooms} Beds',
        'bedsAr': '${u.bedrooms} غرف',
        'price': u.listedPrice.round(),
        'priceStr': u.formattedPriceEgp,
        'status': u.status,
        'badge': u.status == 'draft'
            ? 'Draft'
            : (u.status == 'pending'
                ? 'Pending Review'
                : (u.status == 'rejected' ? 'Rejected' : u.projectName)),
        'badgeAr': u.status == 'draft'
            ? 'مسودة'
            : (u.status == 'pending'
                ? 'بانتظار المراجعة'
                : (u.status == 'rejected' ? 'مرفوض' : u.projectName)),
      };
    }).toList();
  }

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

  void _openOptionsSheet(int unitId, String title, String currentStatus) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: const BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                tr('Property Options — $title', 'خيارات العقار — $title'),
                style: AqariTypography.headlineSm.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              _SheetOption(
                icon: Icons.visibility_outlined,
                label: tr('View Public Preview', 'عرض المعاينة العامة'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  AqariAppState.instance.selectUnit(unitId);
                  Navigator.of(context).pushNamed(
                    AqariRouteNames.propertyDetails,
                  );
                },
              ),
              const SizedBox(height: 8),
              _SheetOption(
                icon: Icons.edit_square,
                label: tr('Edit Listing Details', 'تعديل تفاصيل الإعلان'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  AqariAppState.instance.selectUnit(unitId);
                  final unit = AqariAppState.instance.selectedUnit;
                  AqariAppState.instance.ownerDraft.loadFromUnit(unit);
                  await Navigator.of(context).pushNamed(
                    AqariRouteNames.manageProperty,
                  );
                  if (mounted) {
                    await AqariSupabaseService.instance
                        .loadCatalogAndUserData();
                  }
                },
              ),
              if (currentStatus == 'published' || currentStatus == 'available')
                _SheetOption(
                  icon: Icons.archive_outlined,
                  label: tr('Unpublish / Archive', 'إلغاء النشر / أرشفة'),
                  isError: true,
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    try {
                      await AqariSupabaseService.instance.updateOwnerUnitStatus(
                        unitId,
                        'draft',
                      );
                      if (mounted) setState(() {});
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AqariColors.error,
                          content: Text('$e'),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allListings = _listings;
    final liveCount = allListings
        .where((p) => p['status'] == 'published' || p['status'] == 'available')
        .length;
    final pendingCount =
        allListings.where((p) => p['status'] == 'pending').length;
    final draftCount =
        allListings.where((p) => p['status'] == 'draft').length;
    final pendingAndDraftCount = pendingCount + draftCount;

    final query = _searchCtrl.text.trim().toLowerCase();
    var filtered = allListings.where((p) {
      final st = p['status'] as String;
      final tk = p['typeKey'] as String;
      final matchesFilter = _selectedFilter == 'all' ||
          (_selectedFilter == 'published' &&
              (st == 'published' || st == 'available')) ||
          (_selectedFilter == 'pending' && st == 'pending') ||
          (_selectedFilter == 'draft' && st == 'draft') ||
          (_selectedFilter == 'villa' &&
              (tk.contains('villa') || tk.contains('townhouse')));
      final matchesSearch = query.isEmpty ||
          (p['title'] as String).toLowerCase().contains(query) ||
          (p['titleAr'] as String).toLowerCase().contains(query) ||
          (p['loc'] as String).toLowerCase().contains(query) ||
          (p['locAr'] as String).toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();

    if (_sortMode == 'Price: Low') {
      filtered.sort((a, b) => (a['price'] as int).compareTo(b['price'] as int));
    } else if (_sortMode == 'Price: High') {
      filtered.sort((a, b) => (b['price'] as int).compareTo(a['price'] as int));
    }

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
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr('AQARI • MY PROPERTIES', 'عقاري • عقاراتي'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AqariTypography.labelLg.copyWith(
                  color: AqariColors.secondary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('My Properties', 'عقاراتي'),
                              style: AqariTypography.headlineMd.copyWith(
                                color: AqariColors.primary,
                              ),
                            ),
                            Text(
                              tr(
                                'Manage your real estate portfolio & listings',
                                'إدارة محفظتك العقارية وإعلاناتك',
                              ),
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primaryContainer,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.listYourProperty),
                        icon: const Icon(
                          Icons.add_circle_outline,
                          size: 17,
                          color: AqariColors.secondaryFixed,
                        ),
                        label: Text(tr('Add Property', 'إضافة عقار')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 3 Summary Cards (Dynamic live counts)
                  Row(
                    children: [
                      Expanded(
                        child: _InvCountCard(
                          label: tr('TOTAL', 'الإجمالي'),
                          count: '${allListings.length}',
                          unit: tr('Units', 'وحدات'),
                          icon: Icons.apartment,
                          color: AqariColors.outline,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _InvCountCard(
                          label: tr('LIVE', 'منشور'),
                          count: '$liveCount',
                          unit: tr('Active', 'نشط'),
                          icon: Icons.check_circle_outline,
                          color: AqariColors.emeraldText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _InvCountCard(
                          label: tr('REVIEW / DRAFTS', 'المراجعة / المسودات'),
                          count: '$pendingAndDraftCount',
                          unit: tr('Pending', 'معلق'),
                          icon: Icons.edit_note,
                          color: AqariColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Search Bar + Filters + AI Prediction
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search,
                                size: 19,
                                color: AqariColors.outline,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchCtrl,
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: tr(
                                      'Search by title, compound, or city...',
                                      'ابحث بالعنوان أو الكمبوند أو المدينة...',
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
                      const SizedBox(width: 8),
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
                  const SizedBox(height: 10),

                  // Filters + Sort Button
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _PropChip(
                                label: tr(
                                  'All (${allListings.length})',
                                  'الكل (${allListings.length})',
                                ),
                                active: _selectedFilter == 'all',
                                onTap: () =>
                                    setState(() => _selectedFilter = 'all'),
                              ),
                              const SizedBox(width: 6),
                              _PropChip(
                                label: tr(
                                  'Pending ($pendingCount)',
                                  'بانتظار المراجعة ($pendingCount)',
                                ),
                                active: _selectedFilter == 'pending',
                                onTap: () =>
                                    setState(() => _selectedFilter = 'pending'),
                              ),
                              const SizedBox(width: 6),
                              _PropChip(
                                label: tr(
                                  'Published ($liveCount)',
                                  'المنشورة ($liveCount)',
                                ),
                                active: _selectedFilter == 'published',
                                onTap: () => setState(
                                  () => _selectedFilter = 'published',
                                ),
                              ),
                              const SizedBox(width: 6),
                              _PropChip(
                                label: tr(
                                  'Drafts ($draftCount)',
                                  'المسودات ($draftCount)',
                                ),
                                active: _selectedFilter == 'draft',
                                onTap: () =>
                                    setState(() => _selectedFilter = 'draft'),
                              ),
                              const SizedBox(width: 6),
                              _PropChip(
                                label: tr('Villas', 'فيلات'),
                                active: _selectedFilter == 'villa',
                                onTap: () =>
                                    setState(() => _selectedFilter = 'villa'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => setState(() {
                          _sortMode = _sortMode == 'Newest'
                              ? 'Price: Low'
                              : _sortMode == 'Price: Low'
                                  ? 'Price: High'
                                  : 'Newest';
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.sort,
                                size: 15,
                                color: AqariColors.secondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _sortMode == 'Price: Low'
                                    ? tr('Price: Low', 'السعر: الأقل')
                                    : _sortMode == 'Price: High'
                                        ? tr('Price: High', 'السعر: الأعلى')
                                        : tr('Newest', 'الأحدث'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Property Cards
                  if (filtered.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          tr(
                            'No matching properties found.',
                            'لا توجد عقارات مطابقة.',
                          ),
                          style: AqariTypography.bodyMd.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ...filtered.map((item) {
                      final String st = item['status'] as String;
                      final bool isDraft = st == 'draft';
                      final bool isPending = st == 'pending';
                      final bool isRejected = st == 'rejected';
                      final bool isLive = st == 'published' || st == 'available';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  AqariPropertyImage(
                                    unit: item['unit'],
                                    unitId: (item['unitId'] as int?) ??
                                        (item['title'] ?? '').hashCode,
                                    unitType:
                                        (item['type'] ?? 'Apartment').toString(),
                                    title: (item['title'] ?? '').toString(),
                                    imageUrl: item['imageUrl'] as String?,
                                    width: double.infinity,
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
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isRejected
                                                ? AqariColors.errorContainer
                                                : (isPending || isDraft)
                                                    ? AqariColors.secondaryContainer
                                                    : AqariColors
                                                        .surfaceContainerLowest
                                                        .withValues(alpha: 0.94),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            isLive
                                                ? tr('● Published', '● منشور')
                                                : isPending
                                                    ? tr(
                                                        '⏳ Pending Admin Approval',
                                                        '⏳ بانتظار موافقة الأدمن',
                                                      )
                                                    : isRejected
                                                        ? tr('✕ Rejected', '✕ مرفوض')
                                                        : tr(
                                                            item['badge'] as String,
                                                            item['badgeAr'] as String,
                                                          ),
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color: isRejected
                                                      ? AqariColors.onErrorContainer
                                                      : (isPending || isDraft)
                                                          ? AqariColors
                                                              .onSecondaryFixed
                                                          : AqariColors.emeraldText,
                                                ),
                                          ),
                                        ),
                                        if (isLive) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AqariColors
                                                  .primaryContainer
                                                  .withValues(alpha: 0.85),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              tr(
                                                item['badge'] as String,
                                                item['badgeAr'] as String,
                                              ),
                                              style: AqariTypography.labelSm
                                                  .copyWith(
                                                    color: Colors.white,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: GestureDetector(
                                      onTap: () => _openOptionsSheet(
                                        item['unitId'] as int,
                                        tr(
                                          item['title'] as String,
                                          item['titleAr'] as String,
                                        ),
                                        item['status'] as String,
                                      ),
                                      child: CircleAvatar(
                                        radius: 15,
                                        backgroundColor: AqariColors
                                            .surfaceContainerLowest
                                            .withValues(alpha: 0.92),
                                        child: const Icon(
                                          Icons.more_vert,
                                          size: 17,
                                          color: AqariColors.onSurface,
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
                                      tr(
                                        item['title'] as String,
                                        item['titleAr'] as String,
                                      ),
                                      style: AqariTypography.headlineSm
                                          .copyWith(color: AqariColors.primary),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tr(
                                        item['loc'] as String,
                                        item['locAr'] as String,
                                      ),
                                      style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AqariColors.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            tr(
                                              item['type'] as String,
                                              item['typeAr'] as String,
                                            ),
                                            style: AqariTypography.labelMd
                                                .copyWith(
                                                  color: AqariColors
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                          Text(
                                            tr(
                                              item['area'] as String,
                                              item['areaAr'] as String,
                                            ),
                                            style: AqariTypography.labelMd
                                                .copyWith(
                                                  color: AqariColors
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                          Text(
                                            tr(
                                              item['beds'] as String,
                                              item['bedsAr'] as String,
                                            ),
                                            style: AqariTypography.labelMd
                                                .copyWith(
                                                  color: AqariColors
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isDraft
                                                  ? tr(
                                                      'ESTIMATED VALUE',
                                                      'القيمة التقديرية',
                                                    )
                                                  : tr(
                                                      'ASKING PRICE',
                                                      'السعر المطلوب',
                                                    ),
                                              style: AqariTypography.labelSm
                                                  .copyWith(
                                                    color: AqariColors.outline,
                                                  ),
                                            ),
                                            Text(
                                              '${item['priceStr']} ${tr('EGP', 'ج.م')}',
                                              style: AqariTypography.headlineSm
                                                  .copyWith(
                                                    color: AqariColors.primary,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        if (isDraft)
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AqariColors.secondary,
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () {
                                              final unit = item['unit'];
                                              AqariAppState.instance.ownerDraft
                                                  .loadFromUnit(unit);
                                              Navigator.of(
                                                context,
                                              ).pushNamed(
                                                AqariRouteNames
                                                    .addPropertyBasicInfo,
                                              );
                                            },
                                            child: Text(
                                              tr(
                                                'Finish Listing →',
                                                'استكمال الإعلان ←',
                                              ),
                                            ),
                                          )
                                        else
                                          Row(
                                            children: [
                                              OutlinedButton(
                                                style: OutlinedButton.styleFrom(
                                                  backgroundColor: AqariColors
                                                      .surfaceContainerHigh,
                                                  foregroundColor:
                                                      AqariColors.onSurface,
                                                  side: BorderSide.none,
                                                ),
                                                onPressed: () {
                                                  AqariAppState.instance
                                                      .selectUnit(
                                                    item['unitId'] as int,
                                                  );
                                                  Navigator.of(
                                                    context,
                                                  ).pushNamed(
                                                    AqariRouteNames.propertyDetails,
                                                  );
                                                },
                                                child: Text(tr('View', 'عرض')),
                                              ),
                                              const SizedBox(width: 6),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AqariColors
                                                      .primaryContainer,
                                                  foregroundColor: Colors.white,
                                                ),
                                                onPressed: () async {
                                                  AqariAppState.instance
                                                      .selectUnit(
                                                    item['unitId'] as int,
                                                  );
                                                  final unit = AqariAppState
                                                      .instance
                                                      .selectedUnit;
                                                  AqariAppState.instance
                                                      .ownerDraft
                                                      .loadFromUnit(unit);
                                                  await Navigator.of(
                                                    context,
                                                  ).pushNamed(
                                                    AqariRouteNames
                                                        .manageProperty,
                                                  );
                                                  if (mounted) {
                                                    await AqariSupabaseService
                                                        .instance
                                                        .loadCatalogAndUserData();
                                                  }
                                                },
                                                child: Text(tr('Edit', 'تعديل')),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                  // Verified Seller Advantage Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AqariColors.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.verified_user,
                                color: AqariColors.secondaryFixed,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(
                                      'Verified Seller Advantage',
                                      'مزايا المالك الموثق',
                                    ),
                                    style: AqariTypography.labelLg.copyWith(
                                      color: AqariColors.primary,
                                    ),
                                  ),
                                  Text(
                                    tr(
                                      'Showcase across Egypt\'s high-net-worth network',
                                      'اعرض عقاراتك لأبرز المشترين والمستثمرين في مصر',
                                    ),
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Publish listings in New Cairo, Sheikh Zayed, or the North Coast. Connect directly with pre-approved buyers and verified institutional investors.',
                            'انشر وحداتك في القاهرة الجديدة أو الشيخ زايد أو الساحل الشمالي وتواصل مباشرة مع المشترين والمستثمرين المعتمدين.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                tr('CONCIERGE VERIFIED', 'موثق من عقاري'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                tr('Seller Guide ›', 'دليل البائع ‹'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.labelMd.copyWith(
                                  color: AqariColors.secondary,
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

          // Unified Bottom Nav (Home active = 0)
          const AqariBottomNav(currentIndex: 0),
        ],
      ),
    );
  }
}

class _InvCountCard extends StatelessWidget {
  final String label;
  final String count;
  final String unit;
  final IconData icon;
  final Color color;

  const _InvCountCard({
    required this.label,
    required this.count,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelSm.copyWith(color: color),
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 17, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                count,
                style: AqariTypography.headlineMd.copyWith(
                  color: AqariColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  unit,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.outline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PropChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _PropChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? AqariColors.primaryContainer
              : AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AqariTypography.labelMd.copyWith(
            color: active ? Colors.white : AqariColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isError;
  final VoidCallback onTap;
  const _SheetOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: isError
              ? AqariColors.errorContainer.withValues(alpha: 0.35)
              : AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isError ? AqariColors.error : AqariColors.secondary,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: AqariTypography.labelLg.copyWith(
                color: isError ? AqariColors.error : AqariColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
