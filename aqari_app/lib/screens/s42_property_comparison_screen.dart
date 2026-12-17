import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PropertyComparisonScreen extends StatefulWidget {
  const PropertyComparisonScreen({super.key});

  @override
  State<PropertyComparisonScreen> createState() =>
      _PropertyComparisonScreenState();
}

class _PropertyComparisonScreenState extends State<PropertyComparisonScreen> {
  bool _diffOnly = false;
  String _simState = 'Compare (2)';

  String _simLabel(String key) {
    switch (key) {
      case 'Single (1)':
        return tr('Single (1)', 'واحد (1)');
      case 'Empty (0)':
        return tr('Empty (0)', 'فارغ (0)');
      case 'Skeleton':
        return tr('Skeleton', 'قالب التحميل');
      case 'Error':
        return tr('Error', 'خطأ');
      case 'Export PDF':
        return tr('Export PDF', 'تصدير ملف');
      default:
        return tr('Compare (2)', 'مقارنة (2)');
    }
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
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  tr('AQARI', 'عقاري'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '•',
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.secondary),
                ),
              ],
            ),
            Text(
              tr('Compare Properties', 'مقارنة العقارات'),
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.primary, fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _simState = 'Empty (0)'),
            child: Text(
              tr('Clear', 'مسح'),
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.secondary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Analytical Suite Top Strip
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AqariColors.secondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tr('ANALYTICAL SUITE', 'منظومة التحليل'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tr('Live Benchmarks', 'مؤشرات مباشرة'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title + Diff Only Switch
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _simState == 'Single (1)'
                                ? tr('1 of 3 Selected', 'تم تحديد 1 من 3')
                                : _simState == 'Empty (0)'
                                    ? tr('0 of 3 Selected', 'تم تحديد 0 من 3')
                                    : tr('2 of 3 Selected', 'تم تحديد 2 من 3'),
                            style: AqariTypography.headlineMd
                                .copyWith(color: AqariColors.primary),
                          ),
                          Text(
                            tr('Cairo East vs. Zayed West', 'شرق القاهرة مقابل غرب زايد'),
                            style: AqariTypography.bodySm
                                .copyWith(color: AqariColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          tr('Diff Only', 'الاختلافات فقط'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primary),
                        ),
                        const SizedBox(width: 4),
                        Switch.adaptive(
                          value: _diffOnly,
                          activeTrackColor: AqariColors.primaryContainer,
                          activeThumbColor: AqariColors.secondaryFixed,
                          onChanged: (v) => setState(() => _diffOnly = v),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // UX Simulator State Switcher
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      'Compare (2)',
                      'Single (1)',
                      'Empty (0)',
                      'Skeleton',
                      'Error',
                      'Export PDF',
                    ].map((state) {
                      final active = _simState == state;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(_simLabel(state)),
                          selected: active,
                          selectedColor: AqariColors.primaryContainer,
                          backgroundColor: AqariColors.surfaceContainerLow,
                          labelStyle: AqariTypography.labelSm.copyWith(
                            color: active
                                ? AqariColors.onPrimary
                                : AqariColors.onSurfaceVariant,
                          ),
                          onSelected: (_) {
                            if (state == 'Export PDF') {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    tr(
                                      'Generating AQARI Side-by-Side PDF...',
                                      'جارٍ إنشاء ملف المقارنة من عقاري...',
                                    ),
                                  ),
                                ),
                              );
                            } else {
                              setState(() => _simState = state);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),

                if (_simState == 'Empty (0)')
                  _buildEmptyState()
                else if (_simState == 'Skeleton')
                  _buildSkeletonState()
                else if (_simState == 'Error')
                  _buildErrorState()
                else
                  _buildCompareContent(singleOnly: _simState == 'Single (1)'),
              ],
            ),
          ),

          // Sticky Dual Dock
          if (_simState == 'Compare (2)' || _simState == 'Single (1)')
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
                      color:
                          AqariColors.primaryContainer.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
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
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              tr('Tour Villa', 'معاينة الفيلا'),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              tr('Mivida • 34.5M EGP', 'ميفيدا • 34.5 مليون ج.م'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondaryFixed,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_simState == 'Compare (2)') ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AqariColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            side: const BorderSide(
                                color: AqariColors.secondary, width: 1.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(
                              context,
                            ).pushNamed(AqariRouteNames.propertyInquiry);
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                tr('Inquire Penthouse', 'استفسار عن البنتهاوس'),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                tr('Allegria • 22.8M EGP', 'أليجريا • 22.8 مليون ج.م'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondary,
                                  fontSize: 10,
                                ),
                              ),
                            ],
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

  Widget _buildCompareContent({required bool singleOnly}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Horizontal Selected Property Strip
        SizedBox(
          height: 184,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _propertyCard(
                title: tr('Palm Sanctuary Villa', 'فيلا ملاذ النخيل'),
                price: tr('34,500,000 EGP', '34,500,000 ج.م'),
                meta: tr('620 m² • 5 Suites • 98% Match', '620 م² • 5 أجنحة • تطابق 98%'),
                badge: tr('BEST AI VALUE', 'أفضل قيمة ذكية'),
              ),
              if (!singleOnly) ...[
                const SizedBox(width: 12),
                _propertyCard(
                  title: tr('Skyline Golf Penthouse', 'بنتهاوس سكاي لاين جولف'),
                  price: tr('22,800,000 EGP', '22,800,000 ج.م'),
                  meta: tr('410 m² • 4 Beds • 92% Match', '410 م² • 4 غرف • تطابق 92%'),
                  badge: tr('18% CASH REBATE', 'خصم نقدي 18%'),
                ),
              ],
              const SizedBox(width: 12),
              InkWell(
                onTap: () => Navigator.of(
                  context,
                ).pushNamed(AqariRouteNames.propertyListings),
                child: Container(
                  width: 148,
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AqariColors.outlineVariant,
                      width: 1.3,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AqariColors.surfaceContainerLowest,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add,
                            color: AqariColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr('Add 3rd\nProperty', 'إضافة عقار\nثالث'),
                        textAlign: TextAlign.center,
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 1. Financial & Valuation
        _matrixSection(
          title: tr('Financial & Valuation', 'المالية والتقييم'),
          badge: tr('AI Audited', 'مراجع ذكيًا'),
          rows: [
            _CompareRowData(
              label: tr('Listed Asking Price', 'السعر المطلوب المعلن'),
              leftVal: tr('34.50M EGP', '34.50 مليون ج.م'),
              rightVal: tr('22.80M EGP\n+18% Cash Rebate', '22.80 مليون ج.م\n+ خصم نقدي 18%'),
              isDiff: true,
            ),
            _CompareRowData(
              label: tr('AI Fair Market Benchmark', 'مؤشر القيمة العادلة الذكي'),
              leftVal: tr('36.20M EGP', '36.20 مليون ج.م'),
              rightVal: tr('23.95M EGP', '23.95 مليون ج.م'),
              isDiff: true,
            ),
            _CompareRowData(
              label: tr('Price per m² (Built Area)', 'سعر المتر (المساحة المبنية)'),
              leftVal: tr('55,645 EGP', '55,645 ج.م'),
              rightVal: tr('55,609 EGP (Near Parity)', '55,609 ج.م (متقارب جدًا)'),
              isDiff: false,
            ),
            _CompareRowData(
              label: tr('Payment Schedule', 'خطة السداد'),
              leftVal: tr('15% Down • 7-Yr Plan', 'مقدم 15% • تقسيط 7 سنوات'),
              rightVal: tr('Cash Resale / 2-Yr Option', 'إعادة بيع كاش / خيار سنتين'),
              isDiff: true,
            ),
          ],
          singleOnly: singleOnly,
        ),
        const SizedBox(height: 14),

        // 2. Space & Architecture
        _matrixSection(
          title: tr('Space & Architecture', 'المساحة والتصميم'),
          rows: [
            _CompareRowData(
              label: tr('Residence Archetype', 'نمط الوحدة'),
              leftVal: tr('Triplex Standalone', 'فيلا مستقلة ثلاثية الطوابق'),
              rightVal: tr('Duplex Penthouse', 'بنتهاوس دوبلكس'),
              isDiff: true,
            ),
            _CompareRowData(
              label: tr('Private Land / Terrace', 'الأرض الخاصة / التراس'),
              leftVal: tr('780 m² Garden', 'حديقة 780 م²'),
              rightVal: tr('N/A • 120 m² Sky Deck', 'غير متاح • تراس علوي 120 م²'),
              isDiff: true,
            ),
            _CompareRowData(
              label: tr('Bedroom Suites', 'أجنحة النوم'),
              leftVal: tr('5 Master Suites', '5 أجنحة رئيسية'),
              rightVal: tr('4 Bedrooms', '4 غرف نوم'),
              isDiff: true,
            ),
          ],
          singleOnly: singleOnly,
        ),
        const SizedBox(height: 14),

        // 3. Finishes & Amenities
        _matrixSection(
          title: tr('Finishes & Amenities', 'التشطيب والمرافق'),
          rows: [
            _CompareRowData(
              label: tr('Interior Grade', 'مستوى التشطيب الداخلي'),
              leftVal: tr('Ultra Super Lux', 'ألترا سوبر لوكس'),
              rightVal: tr('Fully Finished Luxury', 'تشطيب فاخر متكامل'),
              isDiff: true,
            ),
            _CompareRowData(
              label: tr('Delivery Status', 'حالة التسليم'),
              leftVal: tr('Ready to Move (2025)', 'جاهز للسكن (2025)'),
              rightVal: tr('Immediate Delivery', 'تسليم فوري'),
              isDiff: true,
            ),
            _CompareRowData(
              label: tr('Parking & Access', 'المواقف والوصول'),
              leftVal: tr('3 Covered Garages', '3 جراجات مغطاة'),
              rightVal: tr('2 Underground Slots', 'موقفان تحت الأرض'),
              isDiff: true,
            ),
          ],
          singleOnly: singleOnly,
        ),
        const SizedBox(height: 14),

        // Disclaimer
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline,
                  size: 16, color: AqariColors.secondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(
                    'AI fair market benchmarks reflect official Egyptian deed registries & closing comparables within the last 90 days.',
                    'تعكس مؤشرات القيمة العادلة بالذكاء الاصطناعي سجلات العقود المصرية الرسمية والمقارنات الفعلية خلال آخر 90 يومًا.',
                  ),
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _propertyCard({
    required String title,
    required String price,
    required String meta,
    required String badge,
  }) {
    return Container(
      width: 210,
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AqariColors.primaryContainer.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 92,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AqariPropertyImage(
                  unitId: title.hashCode,
                  unitType: title,
                  title: title,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AqariColors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondaryFixed,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: InkWell(
                    onTap: () => setState(() => _simState = 'Single (1)'),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AqariTypography.labelLg
                      .copyWith(color: AqariColors.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  price,
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _matrixSection({
    required String title,
    String? badge,
    required List<_CompareRowData> rows,
    required bool singleOnly,
  }) {
    final visibleRows =
        _diffOnly ? rows.where((r) => r.isDiff).toList() : rows;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AqariColors.primaryContainer.withValues(alpha: 0.04),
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
                title,
                style: AqariTypography.headlineSm
                    .copyWith(color: AqariColors.primary, fontSize: 15),
              ),
              if (badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    style: AqariTypography.labelSm
                        .copyWith(color: AqariColors.onSecondaryContainer),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ...visibleRows.map((row) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AqariColors.surfaceContainerHigh,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        row.label,
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.outline),
                      ),
                      if (!row.isDiff) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr('Near Parity', 'تقارب سعري'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          row.leftVal,
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primary),
                        ),
                      ),
                      if (!singleOnly) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            row.rightVal,
                            style: AqariTypography.labelMd
                                .copyWith(color: AqariColors.secondary),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(Icons.compare_arrows,
              size: 48, color: AqariColors.secondary),
          const SizedBox(height: 12),
          Text(
            tr('No Properties Selected', 'لم يتم تحديد عقارات'),
            style:
                AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Select 2 or 3 luxury residences from the catalog to compare valuations, yields, and specs.',
              'اختر عقارين أو 3 عقارات فاخرة من القائمة لمقارنة التقييمات والعوائد والمواصفات.',
            ),
            textAlign: TextAlign.center,
            style: AqariTypography.bodySm
                .copyWith(color: AqariColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AqariColors.primaryContainer,
              foregroundColor: AqariColors.onPrimary,
            ),
            onPressed: () => setState(() => _simState = 'Compare (2)'),
            child: Text(tr('Restore Sample Comparison', 'استعادة نموذج المقارنة')),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonState() {
    return Column(
      children: List.generate(
        3,
        (_) => Container(
          height: 110,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AqariColors.errorContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off, size: 40, color: AqariColors.error),
          const SizedBox(height: 10),
          Text(
            tr('Unable to Sync Benchmarks', 'تعذر مزامنة المؤشرات'),
            style:
                AqariTypography.headlineSm.copyWith(color: AqariColors.error),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Live market feed interrupted. Retry to load deed comparisons.',
              'انقطع البث المباشر للسوق. أعد المحاولة لتحميل مقارنات العقود.',
            ),
            textAlign: TextAlign.center,
            style: AqariTypography.bodySm
                .copyWith(color: AqariColors.onErrorContainer),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AqariColors.primaryContainer,
              foregroundColor: AqariColors.onPrimary,
            ),
            onPressed: () => setState(() => _simState = 'Compare (2)'),
            child: Text(tr('Retry Sync', 'إعادة المزامنة')),
          ),
        ],
      ),
    );
  }
}

class _CompareRowData {
  final String label;
  final String leftVal;
  final String rightVal;
  final bool isDiff;

  const _CompareRowData({
    required this.label,
    required this.leftVal,
    required this.rightVal,
    required this.isDiff,
  });
}
