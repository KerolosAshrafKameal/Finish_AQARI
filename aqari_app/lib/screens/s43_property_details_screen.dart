import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_dataset_locations.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_interactive_map_sheet.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PropertyDetailsScreen extends StatefulWidget {
  const PropertyDetailsScreen({super.key});

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  bool _overviewExpanded = false;
  int _selectedThumb = 0;

  Future<void> _openInvestModal(AqariUnit unit) async {
    final defaultAmt = unit.downPayment > 0
        ? unit.downPayment.round()
        : (unit.listedPrice * 0.2).round();
    final amtCtrl = TextEditingController(text: '$defaultAmt');
    String? err;
    bool submitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AqariColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Submit Investment Request', 'تقديم طلب استثمار'),
                style: AqariTypography.headlineSm.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                unit.localizedTitle,
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) {
                  setModalState(() {
                    err = AqariNumericValidator.validateNumberText(
                      v,
                      allowDecimal: false,
                      min: 50000,
                    );
                  });
                },
                decoration: InputDecoration(
                  labelText: tr('Investment Amount (EGP)', 'مبلغ الاستثمار (ج.م)'),
                  errorText: err,
                  filled: true,
                  fillColor: AqariColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: submitting
                      ? null
                      : () async {
                          final vErr = AqariNumericValidator.validateNumberText(
                            amtCtrl.text,
                            allowDecimal: false,
                            min: 50000,
                          );
                          if (vErr != null) {
                            setModalState(() => err = vErr);
                            return;
                          }
                          final parsed = AqariNumericValidator.parseStrictDouble(
                                amtCtrl.text,
                              ) ??
                              defaultAmt.toDouble();
                          setModalState(() => submitting = true);
                          try {
                            await AqariSupabaseService.instance
                                .submitInvestmentRequest(
                              unit: unit,
                              amountEgp: parsed,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    tr(
                                      'Investment request sent to Admin for review!',
                                      'تم إرسال طلب الاستثمار للأدمن للمراجعة!',
                                    ),
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            setModalState(() {
                              submitting = false;
                              err = e.toString();
                            });
                          }
                        },
                  child: submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          tr('Confirm Investment Request', 'تأكيد طلب الاستثمار'),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    amtCtrl.dispose();
  }

  List<String> _resolvedGalleryFor(AqariUnit unit) {
    final result = <String>[];
    void addUnique(String path) {
      final clean = path.trim();
      if (clean.isNotEmpty &&
          clean != 'assets/images/villa_hero.png' &&
          !result.contains(clean)) {
        result.add(clean);
      }
    }

    for (final g in unit.galleryUrls) {
      addUnique(g);
    }
    addUnique(unit.imageUrl);
    if (result.any((p) => p.startsWith('http') || p.startsWith('data:image/'))) {
      return result;
    }

    final primaryAsset = AqariPropertyImage.specMatchedAsset(
      unitId: unit.unitId,
      unitType: unit.unitType,
      title: unit.title,
      city: unit.city,
      governorate: unit.governorate,
    );
    addUnique(primaryAsset);

    const extraAssets = [
      'assets/images/prop_interior.jpg',
      'assets/images/prop_villa_garden.jpg',
      'assets/images/prop_townhouse.jpg',
      'assets/images/prop_penthouse.jpg',
      'assets/images/prop_apartment.jpg',
      'assets/images/prop_capital_duplex.jpg',
      'assets/images/prop_marina_chalet.jpg',
      'assets/images/prop_villa_pool.jpg',
    ];
    final offset = unit.unitId.abs() % extraAssets.length;
    for (var k = 0; k < extraAssets.length && result.length < 5; k++) {
      addUnique(extraAssets[(offset + k) % extraAssets.length]);
    }
    return result;
  }

  String _formatAddedAgo(DateTime? createdAt) {
    if (createdAt == null) {
      return tr('Recently Added', 'أُضيف حديثاً');
    }
    final diff = DateTime.now().difference(createdAt.toLocal());
    if (diff.isNegative || diff.inSeconds < 60) {
      final secs = diff.inSeconds < 5 ? 0 : diff.inSeconds;
      return secs == 0
          ? tr('Just now', 'الآن')
          : tr('${secs}s ago', 'منذ $secs ثانية');
    }
    if (diff.inMinutes < 60) {
      return tr('${diff.inMinutes}m ago', 'منذ ${diff.inMinutes} دقيقة');
    }
    if (diff.inHours < 24) {
      return tr('${diff.inHours}h ago', 'منذ ${diff.inHours} ساعة');
    }
    return tr('${diff.inDays}d ago', 'منذ ${diff.inDays} يوم');
  }

  @override
  Widget build(BuildContext context) {
    final unit = AqariAppState.instance.selectedUnit;
    final gallery = _resolvedGalleryFor(unit);
    final safeIdx = _selectedThumb.clamp(0, gallery.length - 1);
    final isFavorite = AqariAppState.instance.isFavorite(unit.unitId);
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
        title: Text(
          tr('Property Details', 'تفاصيل العقار'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              size: 21,
              color: isFavorite ? AqariColors.error : AqariColors.primary,
            ),
            onPressed: () {
              AqariSupabaseService.instance.toggleFavoriteUnit(unit.unitId);
              setState(() {});
            },
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 14, start: 4),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Image Gallery
                SizedBox(
                  height: 270,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AqariPropertyImage(
                        unit: safeIdx == 0 ? unit : null,
                        unitId: unit.unitId + safeIdx,
                        unitType: unit.unitType,
                        title: '${unit.title} $safeIdx',
                        imageUrl: gallery[safeIdx],
                        fit: BoxFit.cover,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.transparent,
                              AqariColors.primary.withValues(alpha: 0.65),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 16,
                        right: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Wrap(
                              spacing: 6,
                              children: [
                                _heroBadge(
                                  tr('Verified Property', 'عقار موثق'),
                                  AqariColors.surfaceContainerLowest
                                      .withValues(alpha: 0.92),
                                  AqariColors.primary,
                                  icon: Icons.verified,
                                ),
                                _heroBadge(
                                  tr('Direct Developer', 'مباشرة من المطور'),
                                  AqariColors.primaryContainer
                                      .withValues(alpha: 0.85),
                                  AqariColors.onPrimary,
                                ),
                              ],
                            ),
                            _heroBadge(
                              _formatAddedAgo(unit.createdAt),
                              Colors.black.withValues(alpha: 0.55),
                              Colors.white,
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 14,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${safeIdx + 1} / ${gallery.length}',
                                style: AqariTypography.labelSm
                                    .copyWith(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 5-Thumbnail Strip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                  child: Row(
                    children: List.generate(gallery.length.clamp(1, 5), (i) {
                      final active = safeIdx == i;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedThumb = i),
                          child: Container(
                            height: 52,
                            margin: EdgeInsets.only(right: i < 4 ? 8 : 0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: active
                                  ? Border.all(
                                      color: AqariColors.secondary, width: 2)
                                  : null,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                AqariPropertyImage(
                                  unit: i == 0 ? unit : null,
                                  unitId: unit.unitId + i,
                                  unitType: unit.unitType,
                                  title: '${unit.title} $i',
                                  imageUrl: gallery[i],
                                  fit: BoxFit.cover,
                                ),
                                if (i == 4 && gallery.length > 5)
                                  Container(
                                    color: AqariColors.primary
                                        .withValues(alpha: 0.45),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '+${gallery.length - 5}',
                                      style: AqariTypography.labelMd
                                          .copyWith(color: Colors.white),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ref & Badge Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AqariColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('VERIFIED EXCLUSIVE', 'حصري موثق'),
                              style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSecondaryContainer),
                            ),
                          ),
                          Text(
                            '${tr('REF:', 'المرجع:')} AQ-NC-88241',
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        unit.localizedTitle,
                        style: AqariTypography.headlineLg
                            .copyWith(color: AqariColors.primary),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              size: 16, color: AqariColors.secondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${unit.locationLabel}, ${unit.governorate}',
                              style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Asking Price Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AqariColors.primaryContainer
                                  .withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tr('ASKING PRICE', 'السعر المطلوب'),
                                  style: AqariTypography.labelSm
                                      .copyWith(color: AqariColors.outline),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AqariColors.emeraldBg,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    tr('Immediate Resale', 'إعادة بيع فورية'),
                                    style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.emeraldText),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  unit.formattedPriceEgp,
                                  style: AqariTypography.headlineXl
                                      .copyWith(color: AqariColors.primary),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  tr('EGP', 'ج.م'),
                                  style: AqariTypography.labelLg
                                      .copyWith(color: AqariColors.secondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: () => Navigator.of(
                                context,
                              ).pushNamed(AqariRouteNames.purchaseRequest),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _priceTile(
                                      tr('Down Payment', 'المقدم'),
                                      unit.downPayment > 0
                                          ? '${(unit.downPayment / 1000000).toStringAsFixed(2)}M ${tr('EGP', 'ج.م')}'
                                          : tr('Full Cash', 'كاش'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _priceTile(
                                      tr('Monthly Inst.', 'القسط الشهري'),
                                      unit.monthlyInstallment > 0
                                          ? '${unit.monthlyInstallment.round()} ${tr('EGP', 'ج.م')}'
                                          : tr('N/A', 'غير مطبق'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _priceTile(
                                      tr('Purchase Now', 'طلب الشراء'),
                                      tr('Request →', 'تقديم الطلب ←'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Dark Navy AQARI AI Intelligence Card
                      GestureDetector(
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.aiPricePrediction),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AqariColors.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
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
                                        size: 18,
                                        color: AqariColors.secondaryFixed),
                                    const SizedBox(width: 6),
                                    Text(
                                      tr(
                                        'AQARI AI Intelligence™',
                                        'ذكاء عقاري التقديري',
                                      ),
                                      style: AqariTypography.headlineSm.copyWith(
                                        color: AqariColors.onPrimary,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AqariColors.secondaryFixed
                                        .withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    tr('98.4% Confidence', 'ثقة 98.4%'),
                                    style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.secondaryFixed),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AqariColors.emeraldBg
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tr(
                                  '4.7% Below Valuation • High ROI Asset',
                                  'أقل من التقييم بنسبة 4.7% • عائد استثماري مرتفع',
                                ),
                                style: AqariTypography.labelMd
                                    .copyWith(color: AqariColors.tertiaryFixed),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr(
                                          'AI Estimated Value',
                                          'القيمة التقديرية بالذكاء الاصطناعي',
                                        ),
                                        style: AqariTypography.labelSm.copyWith(
                                            color: AqariColors.onPrimary
                                                .withValues(alpha: 0.7)),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '36,200,000 ${tr('EGP', 'ج.م')}',
                                        style: AqariTypography.headlineSm
                                            .copyWith(
                                                color:
                                                    AqariColors.secondaryFixed),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr('Price per m²', 'سعر المتر المربع'),
                                        style: AqariTypography.labelSm.copyWith(
                                            color: AqariColors.onPrimary
                                                .withValues(alpha: 0.7)),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '55,645 ${tr('EGP', 'ج.م')}',
                                        style: AqariTypography.headlineSm
                                            .copyWith(
                                                color: AqariColors.onPrimary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              tr(
                                'Calibrated across 42 official deed transactions in Mivida Golden Square.',
                                'تمت المعايرة عبر 42 صفقة مسجلة رسمياً في ميفيدا بالمربع الذهبي.',
                              ),
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onPrimary
                                    .withValues(alpha: 0.75),
                              ),
                            ),
                          ],
                        ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Architectural Specifications
                      Text(
                        tr(
                          'Architectural Specifications',
                          'المواصفات المعمارية',
                        ),
                        style: AqariTypography.headlineSm
                            .copyWith(color: AqariColors.primary),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _specPill(
                              Icons.square_foot,
                              tr('620 m²', '620 م²'),
                              tr('Built-Up', 'مساحة المباني'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _specPill(
                              Icons.park_outlined,
                              tr('780 m²', '780 م²'),
                              tr('Plot/Garden', 'الأرض/الحديقة'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _specPill(
                              Icons.bed_outlined,
                              '5 + 2',
                              tr('Bed & Staff', 'غرف وخدم'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _SpecRow(
                              tr('Bathrooms', 'الحمامات'),
                              tr('6 Luxury Bathrooms', '6 حمامات فاخرة'),
                            ),
                            const Divider(height: 16),
                            _SpecRow(
                              tr('Levels', 'الطوابق'),
                              tr(
                                'Ground + First + Penthouse',
                                'أرضي + أول + روف',
                              ),
                            ),
                            const Divider(height: 16),
                            _SpecRow(
                              tr('Finishing Quality', 'جودة التشطيب'),
                              tr('Ultra Super Lux', 'ألترا سوبر لوكس'),
                            ),
                            const Divider(height: 16),
                            _SpecRow(
                              tr('Furnishing State', 'حالة الأثاث'),
                              tr('Semi-Furnished', 'نصف مفروشة'),
                            ),
                            const Divider(height: 16),
                            _SpecRow(
                              tr('Parking', 'موقف السيارات'),
                              tr('3 Covered Garages', '3 جراجات مغطاة'),
                            ),
                            const Divider(height: 16),
                            _SpecRow(
                              tr('Outdoor Features', 'المرافق الخارجية'),
                              tr(
                                'Heated Infinity Pool',
                                'حمام سباحة لا متناهي مدفأ',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Architectural Overview
                      Text(
                        tr('Architectural Overview', 'نظرة معمارية عامة'),
                        style: AqariTypography.headlineSm
                            .copyWith(color: AqariColors.primary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _overviewExpanded
                            ? tr(
                                'Positioned along Mivida’s signature botanical promenade, The Palm Sanctuary pairs triple-height limestone volumes with bespoke travertine flooring, smart KNX climate automation, sunken private pool deck, and full staff wing.',
                                'تقع فيلا ذا بالم سانكتشواري على الممشى النباتي المميز في ميفيدا، وتجمع بين الواجهات الحجرية ذات الارتفاع الثلاثي وأرضيات الترافرتين الفاخرة، والتحكم الذكي في المناخ، وحمام السباحة الخاص، وجناح متكامل لطاقم الخدمة.',
                              )
                            : tr(
                                'Positioned along Mivida’s signature botanical promenade, The Palm Sanctuary pairs triple-height limestone volumes with bespoke travertine flooring...',
                                'تقع فيلا ذا بالم سانكتشواري على الممشى النباتي المميز في ميفيدا، وتجمع بين الواجهات الحجرية ذات الارتفاع الثلاثي وأرضيات الترافرتين الفاخرة...',
                              ),
                        style: AqariTypography.bodyMd.copyWith(
                          color: AqariColors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: AqariColors.secondary,
                        ),
                        onPressed: () => setState(
                            () => _overviewExpanded = !_overviewExpanded),
                        child: Text(
                          _overviewExpanded
                              ? tr('Show Less', 'عرض أقل')
                              : tr('Read More', 'اقرأ المزيد'),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Location & Commute
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            tr('Location & Commute', 'الموقع والمسافات'),
                            style: AqariTypography.headlineSm
                                .copyWith(color: AqariColors.primary),
                          ),
                          TextButton(
                            onPressed: () => showAqariInteractiveMapDialog(
                              context,
                              initialGovernorate: unit.governorate,
                              initialCity: unit.city,
                            ),
                            child: Text(
                              tr('Expand Map', 'توسيع الخريطة'),
                              style: AqariTypography.labelMd
                                  .copyWith(color: AqariColors.secondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AqariEmbeddedMapPreview(
                        center: AqariDatasetLocations.coordinatesFor(
                          unit.governorate,
                          unit.city,
                        ),
                        height: 140,
                        label: unit.locationLabel,
                        onTap: () => showAqariInteractiveMapDialog(
                          context,
                          initialGovernorate: unit.governorate,
                          initialCity: unit.city,
                        ),
                      ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _commuteCard(
                                Icons.school_outlined,
                                tr('AUC Campus', 'الجامعة الأمريكية'),
                                tr('7 mins', '7 دقائق'),
                                onTap: () => Navigator.of(context)
                                    .pushNamed(AqariRouteNames.explore),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _commuteCard(
                                Icons.water_outlined,
                                tr('Mivida Lake District', 'بحيرة ميفيدا'),
                                tr('3 mins walk', '3 دقائق سيراً'),
                                onTap: () => Navigator.of(context)
                                    .pushNamed(AqariRouteNames.explore),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _commuteCard(
                                Icons.directions_transit_outlined,
                                tr('New Cairo Monorail', 'مونوريل القاهرة الجديدة'),
                                tr('4 mins', '4 دقائق'),
                                onTap: () => Navigator.of(context)
                                    .pushNamed(AqariRouteNames.explore),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _commuteCard(
                                Icons.flight_takeoff,
                                tr('Cairo Int\'l Airport', 'مطار القاهرة الدولي'),
                                tr('22 mins', '22 دقيقة'),
                                onTap: () => Navigator.of(context)
                                    .pushNamed(AqariRouteNames.explore),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Listing Representation
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AqariColors.primaryContainer
                                  .withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tr(
                                    'Listing Representation',
                                    'التمثيل العقاري للطرح',
                                  ),
                                  style: AqariTypography.labelMd
                                      .copyWith(color: AqariColors.primary),
                                ),
                                Text(
                                  '${tr('License', 'ترخيص')} #EGY-78904',
                                  style: AqariTypography.labelSm
                                      .copyWith(color: AqariColors.secondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor:
                                      AqariColors.surfaceContainerHigh,
                                  backgroundImage: const AssetImage(
                                      'assets/images/logo.png'),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr('Karim El-Sayed', 'كريم السيد'),
                                        style: AqariTypography.labelLg.copyWith(
                                            color: AqariColors.primary),
                                      ),
                                      Text(
                                        tr(
                                          'Emaar Premier Portfolio Director',
                                          'مدير محفظة إعمار المميزة',
                                        ),
                                        style: AqariTypography.bodySm.copyWith(
                                            color:
                                                AqariColors.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      tr('48 Listings', '48 عقاراً'),
                                      style: AqariTypography.labelSm.copyWith(
                                          color: AqariColors.primary),
                                    ),
                                    Text(
                                      tr('120+ Deals', '+120 صفقة'),
                                      style: AqariTypography.labelSm.copyWith(
                                          color: AqariColors.secondary),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AqariColors.primary,
                                  side: BorderSide(
                                    color: AqariColors.outlineVariant
                                        .withValues(alpha: 0.6),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => Navigator.of(
                                  context,
                                ).pushNamed(AqariRouteNames.propertyListings),
                                child: Text(
                                  tr(
                                    'View Other Properties by Karim (14)',
                                    'عرض عقارات أخرى بواسطة كريم (14)',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Dock
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: AqariColors.surface.withValues(alpha: 0.94),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: AqariAppState.instance.isOwnUnit(unit)
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AqariColors.secondaryContainer.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AqariColors.secondary.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 18,
                            color: AqariColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tr(
                                'This is your own listing. You cannot book a viewing or inquire on it.',
                                'هذا العقار مملوك لك ولا يمكنك حجز معاينة أو إرسال استفسار عليه.',
                              ),
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AqariColors.emeraldText,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(
                            color: AqariColors.emeraldText, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.propertyInquiry),
                      icon: const Icon(Icons.chat_bubble_outline, size: 17),
                      label: Text(
                        tr('Inquire', 'استفسار'),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.primaryContainer,
                        foregroundColor: AqariColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.schedulePropertyViewing);
                      },
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tr('Schedule Tour', 'حجز معاينة'),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ),
                  if (AqariAppState.instance.isInvestor) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.secondary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _openInvestModal(unit),
                        icon: const Icon(Icons.trending_up, size: 16),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tr('Invest Now', 'طلب استثمار'),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroBadge(String text, Color bg, Color fg, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: AqariColors.secondary),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: AqariTypography.labelSm.copyWith(color: fg, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _priceTile(String label, String val) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.outline, fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            val,
            style: AqariTypography.labelMd.copyWith(
              color: AqariColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _specPill(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: AqariColors.secondary),
          const SizedBox(height: 4),
          Text(
            value,
            style: AqariTypography.labelLg.copyWith(color: AqariColors.primary),
          ),
          Text(
            label,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _commuteCard(
    IconData icon,
    String place,
    String time, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AqariColors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: AqariColors.surfaceContainer,
              child: Icon(icon, size: 14, color: AqariColors.secondary),
            ),
            const SizedBox(height: 6),
            Text(
              place,
              style: AqariTypography.labelMd.copyWith(
                color: AqariColors.primary,
                fontSize: 10.5,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            const SizedBox(height: 4),
            Text(
              time,
              style: AqariTypography.bodySm.copyWith(
                color: AqariColors.secondary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AqariTypography.bodySm
              .copyWith(color: AqariColors.onSurfaceVariant),
        ),
        Text(
          value,
          style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
        ),
      ],
    );
  }
}
