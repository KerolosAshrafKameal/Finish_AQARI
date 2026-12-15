import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_dataset_locations.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class AddPropertyToPortfolioScreen extends StatefulWidget {
  const AddPropertyToPortfolioScreen({super.key});

  @override
  State<AddPropertyToPortfolioScreen> createState() =>
      _AddPropertyToPortfolioScreenState();
}

class _AddPropertyToPortfolioScreenState
    extends State<AddPropertyToPortfolioScreen> {
  String _selectedRegion = 'Sheikh Zayed';
  String _selectedClassification = 'Townhouse';
  int _bedrooms = 4;
  int _bathrooms = 5;
  String _valuationMethod = 'Owner Estimate';
  int _tenancyStatus = 0;

  List<String> get _regions => const [
    'Sheikh Zayed',
    'New Cairo',
    'New Capital City',
    'North Coast',
    'Gouna',
    '6th of October',
  ];

  final List<String> _classifications = const [
    'Apartment',
    'Penthouse',
    'Townhouse',
    'Standalone Villa',
    'Commercial Office',
    'Retail Unit',
  ];

  @override
  Widget build(BuildContext context) {
    final tenancyOptions = [
      {
        'title': tr('Leased / Generating Cash Flow', 'مؤجر / يحقق تدفقاً نقدياً'),
        'subtitle': tr('Active lease agreement in effect', 'عقد إيجار ساري المفعول'),
      },
      {
        'title': tr('Vacant / Available for Rent', 'شاغر / متاح للإيجار'),
        'subtitle': tr('Actively marketed to prospective tenants', 'معروض حالياً للمستأجرين'),
      },
      {
        'title': tr('Personal / Vacation Retreat', 'استخدام شخصي / عطلات'),
        'subtitle': tr('Private seasonal or permanent family residence', 'إقامة عائلية خاصة أو موسمية'),
      },
      {
        'title': tr('Under Construction / Handover Pending', 'تحت الإنشاء / بانتظار التسليم'),
        'subtitle': tr('Off-plan installment lifecycle', 'وحدة تحت الإنشاء بنظام الأقساط'),
      },
    ];

    String regionLabel(String r) => AqariDatasetLocations.localizedCity(r);

    String classLabel(String c) {
      switch (c) {
        case 'Apartment':
          return tr('Apartment', 'شقة');
        case 'Penthouse':
          return tr('Penthouse', 'بنتهاوس');
        case 'Standalone Villa':
          return tr('Standalone Villa', 'فيلا مستقلة');
        case 'Commercial Office':
          return tr('Commercial Office', 'مكتب إداري');
        case 'Retail Unit':
          return tr('Retail Unit', 'وحدة تجارية');
        default:
          return tr('Townhouse', 'تاون هاوس');
      }
    }

    String methodLabel(String m) {
      if (m == 'Recent Comps') return tr('Recent Comps', 'مقارنات السوق');
      if (m == 'Bank Appraisal') return tr('Bank Appraisal', 'تقييم بنكي');
      return tr('Owner Estimate', 'تقدير المالك');
    }

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AqariColors.onSurface),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Text(
          tr('Asset Details', 'تفاصيل الأصل'),
          style: AqariTypography.headlineSm,
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.more_vert,
              color: AqariColors.onSurfaceVariant,
            ),
            onPressed: () {},
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sub-header bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AqariColors.surfaceContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            size: 20,
                            color: AqariColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('PORTFOLIO MANAGER', 'إدارة المحفظة'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            tr('Add Property', 'إضافة عقار'),
                            style: AqariTypography.headlineSm,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        height: 24,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(
                          tr('Cancel', 'إلغاء'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Notice Banner: Portfolio Self-Registration
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AqariColors.secondaryContainer.withValues(alpha: 0.30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info,
                      size: 22,
                      color: AqariColors.secondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(
                              'Portfolio Self-Registration',
                              'تسجيل ذاتي بالمحفظة',
                            ),
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.onSecondaryFixed,
                            ),
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSecondaryContainer,
                                height: 1.45,
                              ),
                              children: [
                                TextSpan(
                                  text: tr(
                                    'Manually added properties are for portfolio tracking and personal financial performance metrics. They will be designated as ',
                                    'تُستخدم العقارات المضافة يدوياً لمتابعة المحفظة ومؤشرات الأداء المالي الشخصي، وتُصنّف كعقارات ',
                                  ),
                                ),
                                TextSpan(
                                  text: tr('Self-Registered', 'مسجلة ذاتياً'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text: tr(
                                    ' and are not classified as AQARI-Verified or Escrow-Backed transactions.',
                                    ' ولا تُعد معاملات موثقة أو مضمونة عبر حساب الضمان.',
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
            ),
            const SizedBox(height: 20),

            // Section 1: Property Identification
            _SectionCard(
              title: tr('1. Property Identification', '1. تعريف العقار'),
              trailingText: tr('STEP 1 OF 6', 'خطوة 1 من 6'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel(tr('Property Portfolio Alias', 'اسم العقار بالمحفظة')),
                  _filledField(
                    initialValue: tr(
                      'Allegria Fairways Villa F12',
                      'فيلا أليجريا فيرويز F12',
                    ),
                    trailing: const Icon(
                      Icons.edit,
                      size: 20,
                      color: AqariColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel(tr('Primary Region / City', 'المنطقة / المدينة الأساسية')),
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedRegion,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.expand_more,
                          color: AqariColors.onSurfaceVariant,
                        ),
                        style: AqariTypography.bodyMd,
                        items: _regions
                            .map(
                              (r) => DropdownMenuItem(
                                value: r,
                                child: Text(regionLabel(r)),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedRegion = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel(
                    tr('Compound & Detailed Address', 'الكمبوند والعنوان التفصيلي'),
                  ),
                  _filledField(
                    initialValue: tr(
                      'The Allegria, SODIC West, Plot F12',
                      'أليجريا، سوديك ويست، قطعة F12',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel(tr('Asset Classification', 'تصنيف الأصل')),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _classifications.map((chip) {
                      final active = _selectedClassification == chip;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedClassification = chip),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AqariColors.primaryContainer
                                : AqariColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (active) ...[
                                const Icon(
                                  Icons.check,
                                  size: 15,
                                  color: AqariColors.onPrimary,
                                ),
                                const SizedBox(width: 5),
                              ],
                              Text(
                                classLabel(chip),
                                style: AqariTypography.labelMd.copyWith(
                                  color: active
                                      ? AqariColors.onPrimary
                                      : AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Built Area', 'المساحة المبنية')),
                            _filledField(
                              initialValue: '280',
                              suffixText: tr('m²', 'م²'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Bedrooms', 'غرف النوم')),
                            _StepperBox(
                              value: _bedrooms,
                              onDecrement: () => setState(() {
                                if (_bedrooms > 0) _bedrooms--;
                              }),
                              onIncrement: () => setState(() => _bedrooms++),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Bathrooms', 'الحمامات')),
                            _StepperBox(
                              value: _bathrooms,
                              onDecrement: () => setState(() {
                                if (_bathrooms > 0) _bathrooms--;
                              }),
                              onIncrement: () => setState(() => _bathrooms++),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 2: Acquisition & Cost Basis
            _SectionCard(
              title: tr('2. Acquisition & Cost Basis', '2. الاستحواذ وأساس التكلفة'),
              trailingText: tr('FINANCIALS', 'الماليات'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel(tr('Purchase Execution Date', 'تاريخ الشراء')),
                  _filledField(
                    initialValue: tr('March 15, 2023', '15 مارس 2023'),
                    trailing: const Icon(
                      Icons.calendar_today,
                      size: 18,
                      color: AqariColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel(tr('Original Purchase Price', 'سعر الشراء الأصلي')),
                  _filledField(
                    initialValue: '15,500,000',
                    suffixText: tr('EGP', 'ج.م'),
                    boldValue: true,
                    suffixGold: true,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Acquisition Costs', 'رسوم الشراء')),
                            _filledField(
                              initialValue: '450,000',
                              suffixText: tr('EGP', 'ج.م'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Renovations', 'التشطيبات والتجديد')),
                            _filledField(
                              initialValue: '1,200,000',
                              suffixText: tr('EGP', 'ج.م'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'TOTAL COST BASIS (NET)',
                                  'إجمالي التكلفة الاستثمارية',
                                ),
                                style: AqariTypography.labelSm,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tr(
                                  'Original price + capital investments',
                                  'السعر الأصلي + المصروفات الرأسمالية',
                                ),
                                style: AqariTypography.bodySm,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '17,150,000',
                              style: AqariTypography.headlineSm.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              tr('EGP', 'ج.م'),
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.secondary,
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
            const SizedBox(height: 20),

            // Section 3: Valuation & Benchmark
            _SectionCard(
              title: tr('3. Valuation & Benchmark', '3. التقييم والمقارنة'),
              trailingText: tr('UNREALIZED GAIN', 'نمو غير محقق'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel(
                    tr('Current Estimated Market Value', 'القيمة السوقية التقديرية الحالية'),
                  ),
                  _filledField(
                    initialValue: '21,000,000',
                    suffixText: tr('EGP', 'ج.م'),
                    boldValue: true,
                    suffixGold: true,
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel(tr('Valuation Methodology', 'منهجية التقييم')),
                  Row(
                    children: [
                      'Owner Estimate',
                      'Recent Comps',
                      'Bank Appraisal',
                    ].map((method) {
                      final active = _valuationMethod == method;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _valuationMethod = method),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? AqariColors.primaryContainer
                                    : AqariColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                methodLabel(method),
                                textAlign: TextAlign.center,
                                style: AqariTypography.labelMd.copyWith(
                                  color: active
                                      ? AqariColors.onPrimary
                                      : AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Effective Valuation Date', 'تاريخ التقييم الفعلي'),
                        style: AqariTypography.bodySm,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('Nov 2024', 'نوفمبر 2024'),
                          style: AqariTypography.labelMd,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.tertiaryFixed.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.trending_up,
                                size: 18,
                                color: AqariColors.onTertiaryContainer,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  tr(
                                    'Unrealized Capital Appreciation',
                                    'الزيادة الرأسمالية غير المحققة',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AqariColors.onTertiaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          tr(
                            '+3,850,000 EGP (+22.4%)',
                            '+3,850,000 ج.م (+22.4%)',
                          ),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.onTertiaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 4: Tenancy & Cash Flow
            _SectionCard(
              title: tr('4. Tenancy & Cash Flow', '4. التأجير والتدفق النقدي'),
              trailingText: tr('INCOME STATUS', 'حالة الدخل'),
              child: Column(
                children: [
                  ...List.generate(tenancyOptions.length, (i) {
                    final active = _tenancyStatus == i;
                    final opt = tenancyOptions[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _tenancyStatus = i),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: active
                                ? AqariColors.primaryContainer
                                : AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                active
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                size: 20,
                                color: active
                                    ? AqariColors.secondaryFixed
                                    : AqariColors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      opt['title']!,
                                      style: AqariTypography.labelLg.copyWith(
                                        color: active
                                            ? AqariColors.onPrimary
                                            : AqariColors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      opt['subtitle']!,
                                      style: AqariTypography.bodySm.copyWith(
                                        color: active
                                            ? AqariColors.onPrimaryContainer
                                            : AqariColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (active)
                                const Icon(
                                  Icons.check_circle,
                                  size: 20,
                                  color: AqariColors.tertiaryFixedDim,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Monthly Rent', 'الإيجار الشهري')),
                            _filledField(
                              initialValue: '130,000',
                              suffixText: tr('EGP', 'ج.م'),
                              boldValue: true,
                              suffixGold: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Lease Expiry', 'انتهاء العقد')),
                            _filledField(
                              initialValue: tr('Dec 2025', 'ديسمبر 2025'),
                              trailing: const Icon(
                                Icons.event,
                                size: 18,
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Security Deposit', 'مبلغ التأمين')),
                            _filledField(
                              initialValue: '260,000',
                              suffixText: tr('EGP', 'ج.م'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel(tr('Annual HOA / Fee', 'رسوم الصيانة السنوية')),
                            _filledField(
                              initialValue: '65,000',
                              suffixText: tr('EGP', 'ج.م'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('Gross Annualized Yield', 'إجمالي العائد السنوي'),
                          style: AqariTypography.labelMd,
                        ),
                        const Text('7.43%', style: AqariTypography.labelLg),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 5: Media & Verification Documents
            _SectionCard(
              title: tr('5. Media & Verification Documents', '5. الصور ومستندات التوثيق'),
              trailingText: tr('Optional', 'اختياري'),
              trailingGold: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel(
                    tr(
                      'Property Media Gallery (2 of 8 added)',
                      'معرض صور العقار (تمت إضافة 2 من 8)',
                    ),
                  ),
                  GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _MediaThumb(label: tr('Living', 'المعيشة')),
                      _MediaThumb(label: tr('Suite', 'الجناح')),
                      Container(
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_a_photo,
                              size: 24,
                              color: AqariColors.secondary,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tr('Add Photo', 'إضافة صورة'),
                              style: AqariTypography.labelSm,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr(
                          'Title Deed / Final Sales Contract',
                          'عقد الملكية / العقد النهائي',
                        ),
                        style: AqariTypography.labelMd,
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.verified_user,
                            size: 14,
                            color: AqariColors.onTertiaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tr('Verification badge', 'شارة التوثيق'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onTertiaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AqariColors.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.upload_file,
                            size: 22,
                            color: AqariColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Upload Deed / Contract PDF',
                            'رفع عقد الملكية PDF',
                          ),
                          style: AqariTypography.labelMd,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr(
                            'Confidential review by AQARI institutional audit desk',
                            'مراجعة سرية بواسطة فريق التدقيق في عقاري',
                          ),
                          textAlign: TextAlign.center,
                          style: AqariTypography.bodySm,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr(
                              'Browse Files (Max 25MB)',
                              'تصفح الملفات (حد أقصى 25 ميجابايت)',
                            ),
                            style: AqariTypography.labelSm,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 6: Notes & Investment Thesis
            _SectionCard(
              title: tr('6. Notes & Investment Thesis', '6. الملاحظات والرؤية الاستثمارية'),
              trailingText: tr('STRATEGY', 'الاستراتيجية'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel(tr('Strategic Investment Notes', 'ملاحظات استثمارية استراتيجية')),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextFormField(
                      initialValue: tr(
                        'Purchased off-market with immediate 12% rental yield potential in prime Sheikh Zayed. Premium turnkey finish, overlooking fairway lake.',
                        'تم الشراء بفرصة مميزة بعائد إيجاري فوري متوقع 12% في قلب الشيخ زايد، تشطيب كامل وإطلالة على البحيرة.',
                      ),
                      maxLines: 3,
                      style: AqariTypography.bodyMd,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Actions & CTA
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed(
                          AqariRouteNames.portfolioPropertyDetails,
                        );
                      },
                      icon: const Icon(
                        Icons.bookmark_add,
                        color: AqariColors.secondaryFixed,
                      ),
                      label: Text(
                        tr(
                          'Save Property to Portfolio',
                          'حفظ العقار في المحفظة',
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.primaryContainer,
                        foregroundColor: AqariColors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      tr('Cancel & Discard Draft', 'إلغاء وتجاهل المسودة'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock,
                          size: 15, color: AqariColors.secondary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          tr(
                            'Values are securely stored in your private encrypted portfolio ledger.',
                            'تُحفظ جميع البيانات بشكل آمن ومشفر في سجل محفظتك الخاص.',
                          ),
                          textAlign: TextAlign.center,
                          style: AqariTypography.bodySm,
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
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: AqariTypography.labelMd.copyWith(
          color: AqariColors.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _filledField({
    required String initialValue,
    String? suffixText,
    Widget? trailing,
    bool boldValue = false,
    bool suffixGold = false,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              initialValue: initialValue,
              style: boldValue
                  ? AqariTypography.headlineSm
                  : AqariTypography.bodyMd,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (suffixText != null)
            Text(
              suffixText,
              style: AqariTypography.labelSm.copyWith(
                color: suffixGold
                    ? AqariColors.secondary
                    : AqariColors.onSurfaceVariant,
              ),
            ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String trailingText;
  final bool trailingGold;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.trailingText,
    this.trailingGold = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AqariColors.primaryContainer.withValues(alpha: 0.04),
              blurRadius: 8,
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
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AqariColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(title, style: AqariTypography.labelLg),
                  ],
                ),
                Text(
                  trailingText,
                  style: AqariTypography.labelSm.copyWith(
                    color: trailingGold
                        ? AqariColors.secondary
                        : AqariColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _StepperBox extends StatelessWidget {
  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _StepperBox({
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onDecrement,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.remove, size: 16),
            ),
          ),
          Text('$value', style: AqariTypography.labelLg),
          GestureDetector(
            onTap: onIncrement,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaThumb extends StatelessWidget {
  final String label;

  const _MediaThumb({required this.label});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AqariPropertyImage(
            unitId: label.hashCode,
            unitType: label.toLowerCase().contains('interior')
                ? 'interior'
                : 'Villa',
            title: label,
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.45),
                ],
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AqariColors.primary.withValues(alpha: 0.70),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 13, color: Colors.white),
            ),
          ),
          Positioned(
            bottom: 6,
            left: 8,
            child: Text(
              label,
              style: AqariTypography.labelSm.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
