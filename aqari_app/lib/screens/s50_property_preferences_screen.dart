import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_dataset_locations.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class PropertyPreferencesScreen extends StatefulWidget {
  const PropertyPreferencesScreen({super.key});

  @override
  State<PropertyPreferencesScreen> createState() =>
      _PropertyPreferencesScreenState();
}

class _PropertyPreferencesScreenState extends State<PropertyPreferencesScreen> {
  bool _showToast = true;
  final Set<int> _selectedPurposes = {0, 1};
  final Set<int> _selectedTypes = {0, 1, 2, 3};
  final List<String> _zones = [
    'New Cairo',
    'Sheikh Zayed',
    '6th of October',
    'Gouna',
    'New Capital City',
  ];
  final TextEditingController _zoneCtrl = TextEditingController();

  int _currencyIdx = 0;
  RangeValues _budgetRange = const RangeValues(5, 35);
  int _presetIdx = 1;
  int _minBedsIdx = 3;
  int _minBathsIdx = 2;
  double _minArea = 220;
  final Set<int> _finishingIdxs = {2, 3};
  int _deliveryIdx = 2;
  final Set<int> _amenities = {0, 1, 2, 3};

  // Conditional Investment Section
  int _objectiveIdx = 2;
  int _horizonIdx = 1;
  int _assetClassIdx = 1;
  int _riskIdx = 0;

  String _zoneLabel(String z) => AqariDatasetLocations.localizedCity(z);

  List<String> get _purposeLabels => [
    tr('Residential Living', 'سكن عائلي'),
    tr('Investment', 'استثمار عقاري'),
    tr('Vacation Home', 'منزل عطلات / ساحلي'),
    tr('Commercial Asset', 'أصل تجاري / إداري'),
  ];

  final List<IconData> _purposeIcons = const [
    Icons.home_outlined,
    Icons.trending_up,
    Icons.beach_access_outlined,
    Icons.apartment,
  ];

  List<String> get _propertyTypes => [
    tr('Apartment', 'شقة'),
    tr('Standalone Villa', 'فيلا مستقلة'),
    tr('Penthouse', 'بنتهاوس'),
    tr('Townhouse / Twin', 'تاون / توين هاوس'),
    tr('Duplex', 'دوبلكس'),
    tr('Studio', 'ستوديو'),
    tr('Serviced Hotel Suite', 'جناح فندقي مخدوم'),
    tr('Executive Office', 'مكتب تنفيذي'),
    tr('Commercial Retail', 'محل تجاري'),
    tr('Prime Land Plot', 'أرض مميزة'),
  ];

  List<String> get _amenityTitles => [
    tr('Dedicated Underground Parking', 'جراج خاص تحت الأرض'),
    tr('Private / Clubhouse Swimming Pool', 'حمام سباحة خاص / كلوب هاوس'),
    tr('Gated Compound 24/7 Security', 'كمبوند مغلق بحراسة 24/7'),
    tr('Water Lagoon or Golf Course View', 'إطلالة على بحيرة مائية أو ملاعب جولف'),
    tr('Maid\'s Quarters & Driver Suite', 'غرفة مربية وجناح للسائق'),
  ];

  @override
  void dispose() {
    _zoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool showInvestment = _selectedPurposes.contains(1);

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
          tr('Property Preferences', 'تفضيلات العقارات'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toast Banner
            if (_showToast) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AqariColors.primaryContainer
                          .withValues(alpha: 0.06),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AqariColors.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.verified,
                          size: 16, color: AqariColors.onSecondaryContainer),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('AI ENGINE SYNCHRONIZED', 'تمت مزامنة محرك الذكاء الاصطناعي'),
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.secondary),
                          ),
                          Text(
                            tr(
                              'Preferences updated • 142 luxury matches ready',
                              'تم تحديث التفضيلات • 142 عقاراً مطابقاً جاهزاً',
                            ),
                            style: AqariTypography.bodySm
                                .copyWith(color: AqariColors.onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close,
                          size: 18, color: AqariColors.onSurfaceVariant),
                      onPressed: () => setState(() => _showToast = false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Intro Hero Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_awesome,
                                size: 13,
                                color: AqariColors.onSecondaryContainer),
                            const SizedBox(width: 4),
                            Text(
                              tr('SMART PERSONALIZATION ACTIVE', 'التخصيص الذكي مُفعَّل'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSecondaryContainer,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        tr('Step 2 of 2', 'الخطوة 2 من 2'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr('Tailor Your AQARI Experience', 'خصّص تجربتك في عقاري'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.primaryContainer),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Define your luxury living goals, top Egyptian districts, and financial models. Our algorithmic curator tunes private feeds and exclusive developer launches in real time.',
                      'حدّد أهدافك السكنية أو الاستثمارية وأفضل المناطق والميزانية، ليقوم نظام التوصية بضبط العروض الحصرية وإطلاقات المطورين لك لحظياً.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 1: Property Purpose
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Property Purpose', 'الغرض من العقار'),
                  style: AqariTypography.headlineSm
                      .copyWith(color: AqariColors.primaryContainer),
                ),
                Text(
                  tr('Multi-select', 'اختيار متعدد'),
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.secondary),
                ),
              ],
            ),
            Text(
              tr(
                'Select all intentions shaping your portfolio today',
                'اختر جميع الأهداف التي تشكّل تفضيلاتك اليوم',
              ),
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.9,
              children: List.generate(_purposeLabels.length, (i) {
                final active = _selectedPurposes.contains(i);
                return InkWell(
                  onTap: () {
                    setState(() {
                      if (active) {
                        _selectedPurposes.remove(i);
                      } else {
                        _selectedPurposes.add(i);
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: active
                          ? AqariColors.primaryContainer
                          : AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _purposeIcons[i],
                          size: 18,
                          color: active
                              ? AqariColors.secondaryFixed
                              : AqariColors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _purposeLabels[i],
                            style: AqariTypography.labelMd.copyWith(
                              color: active
                                  ? AqariColors.onPrimary
                                  : AqariColors.onSurface,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          active
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 16,
                          color: active
                              ? AqariColors.secondaryFixed
                              : AqariColors.outlineVariant,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),

            // Section 2: Preferred Property Types
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Preferred Property Types', 'أنواع العقارات المفضلة'),
                  style: AqariTypography.headlineSm
                      .copyWith(color: AqariColors.primaryContainer),
                ),
                Text(
                  tr('${_selectedTypes.length} Selected', 'تم اختيار ${_selectedTypes.length}'),
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.secondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_propertyTypes.length, (i) {
                final active = _selectedTypes.contains(i);
                return FilterChip(
                  selected: active,
                  label: Text(_propertyTypes[i]),
                  selectedColor: AqariColors.primaryContainer,
                  backgroundColor: AqariColors.surfaceContainerLowest,
                  checkmarkColor: AqariColors.secondaryFixed,
                  labelStyle: AqariTypography.labelMd.copyWith(
                    color:
                        active ? AqariColors.onPrimary : AqariColors.onSurface,
                  ),
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _selectedTypes.add(i);
                      } else {
                        _selectedTypes.remove(i);
                      }
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 20),

            // Section 3: Preferred Locations & Districts
            Text(
              tr('Preferred Locations & Districts', 'المواقع والأحياء المفضلة'),
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.primaryContainer),
            ),
            Text(
              tr(
                'Prioritize key metropolitan hubs, coasts, and master developments',
                'رتّب أولوياتك من المراكز العمرانية والسواحل والمشروعات الكبرى',
              ),
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.map_outlined,
                        size: 18, color: AqariColors.secondary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('METROPOLITAN AREA', 'النطاق الجغرافي الرئيسي'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.outline, fontSize: 9),
                        ),
                        Text(
                          tr(
                            'Cairo & Giza (Greater Cairo Region)',
                            'القاهرة والجيزة (إقليم القاهرة الكبرى)',
                          ),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.onSurface),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.expand_more, color: AqariColors.secondary),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _zoneCtrl,
              decoration: InputDecoration(
                hintText: tr(
                  'Add compound or area (e.g., Palm Hills, Mivida)...',
                  'أضف كمبوند أو منطقة (مثل: بالم هيلز، ميفيدا)...',
                ),
                hintStyle:
                    AqariTypography.bodySm.copyWith(color: AqariColors.outline),
                prefixIcon: const Icon(Icons.search,
                    size: 18, color: AqariColors.secondary),
                suffixIcon: TextButton(
                  onPressed: () {
                    final txt = _zoneCtrl.text.trim();
                    if (txt.isNotEmpty) {
                      setState(() {
                        _zones.add(txt);
                        _zoneCtrl.clear();
                      });
                    }
                  },
                  child: Text(tr('Add', 'إضافة')),
                ),
                filled: true,
                fillColor: AqariColors.surfaceContainerLowest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              tr(
                'ACTIVE SEARCH ZONES (${_zones.length})',
                'نطاقات البحث النشطة (${_zones.length})',
              ),
              style: AqariTypography.labelSm
                  .copyWith(color: AqariColors.outline),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _zones.map((z) {
                return Chip(
                  avatar: const Icon(Icons.location_on,
                      size: 15, color: AqariColors.secondary),
                  label: Text(
                    _zoneLabel(z),
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.onSurface, fontSize: 11),
                  ),
                  backgroundColor: AqariColors.surfaceContainerLow,
                  deleteIcon: const Icon(Icons.close, size: 14),
                  onDeleted: () => setState(() => _zones.remove(z)),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Section 4: Budget Range & Currency
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('Budget Range', 'نطاق الميزانية'),
                        style: AqariTypography.headlineSm
                            .copyWith(color: AqariColors.primaryContainer),
                      ),
                      Text(
                        tr(
                          'Calibrate total acquisition capacity',
                          'اضبط إجمالي القدرة التمويلية للشراء',
                        ),
                        style: AqariTypography.bodySm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      tr('EGP', 'ج.م'),
                      tr('USD', 'دولار'),
                      tr('EUR', 'يورو'),
                    ].asMap().entries.map((e) {
                      final active = _currencyIdx == e.key;
                      return GestureDetector(
                        onTap: () => setState(() => _currencyIdx = e.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: active
                                ? AqariColors.primaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            e.value,
                            style: AqariTypography.labelSm.copyWith(
                              color: active
                                  ? AqariColors.onPrimary
                                  : AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _budgetCard(
                    tr('MINIMUM BUDGET', 'الحد الأدنى للميزانية'),
                    '${_budgetRange.start.round()},000,000',
                    tr(
                      'EGP (~USD ${(_budgetRange.start * 20).round()}K)',
                      'ج.م (~${(_budgetRange.start * 20).round()}أ دولار)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _budgetCard(
                    tr('MAXIMUM BUDGET', 'الحد الأقصى للميزانية'),
                    '${_budgetRange.end.round()},000,000',
                    tr(
                      'EGP (~USD ${(_budgetRange.end * 20).round()}K)',
                      'ج.م (~${(_budgetRange.end * 20).round()}أ دولار)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  RangeSlider(
                    values: _budgetRange,
                    min: 1,
                    max: 60,
                    activeColor: AqariColors.secondary,
                    inactiveColor: AqariColors.surfaceContainerHighest,
                    onChanged: (v) => setState(() => _budgetRange = v),
                  ),
                  Wrap(
                    spacing: 6,
                    children: [
                      tr('Up to 10M', 'حتى 10 مليون'),
                      tr('10M - 25M', '10م - 25م'),
                      tr('25M - 50M', '25م - 50م'),
                      tr('50M+ EGP', '50م+ ج.م'),
                    ].asMap().entries.map((e) {
                      final active = _presetIdx == e.key;
                      return ChoiceChip(
                        label: Text(e.value),
                        selected: active,
                        selectedColor: AqariColors.primaryContainer,
                        backgroundColor: AqariColors.surfaceContainerLow,
                        labelStyle: AqariTypography.labelSm.copyWith(
                          color: active
                              ? AqariColors.onPrimary
                              : AqariColors.onSurface,
                        ),
                        onSelected: (_) => setState(() => _presetIdx = e.key),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 5: Unit Specifications & Features
            Text(
              tr('Unit Specifications & Features', 'مواصفات ومميزات الوحدة'),
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.primaryContainer),
            ),
            Text(
              tr(
                'Fine-tune floor plans, area, and finishings',
                'حدّد المساحة والتقسيم ومستوى التشطيب',
              ),
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Text(
              tr('Minimum Bedrooms', 'الحد الأدنى لغرف النوم'),
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.onSurface),
            ),
            const SizedBox(height: 6),
            _segmentedRow(
              options: [tr('Any', 'الكل'), '1+', '2+', '3+', '4+', '5+'],
              selected: _minBedsIdx,
              onSelect: (v) => setState(() => _minBedsIdx = v),
            ),
            const SizedBox(height: 12),
            Text(
              tr('Minimum Bathrooms', 'الحد الأدنى للحمامات'),
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.onSurface),
            ),
            const SizedBox(height: 6),
            _segmentedRow(
              options: [tr('Any', 'الكل'), '2+', '3+', '4+'],
              selected: _minBathsIdx,
              onSelect: (v) => setState(() => _minBathsIdx = v),
            ),
            const SizedBox(height: 12),

            // Area Slider
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Min. Built-up Area', 'أقل مساحة بنائية'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.onSurface),
                      ),
                      Text(
                        tr(
                          '${_minArea.round()} m² (${(_minArea * 10.764).round()} sq ft)',
                          '${_minArea.round()} م² (${(_minArea * 10.764).round()} قدم²)',
                        ),
                        style: AqariTypography.labelLg
                            .copyWith(color: AqariColors.secondary),
                      ),
                    ],
                  ),
                  Slider(
                    value: _minArea,
                    min: 80,
                    max: 600,
                    activeColor: AqariColors.secondary,
                    inactiveColor: AqariColors.surfaceContainerHighest,
                    onChanged: (v) => setState(() => _minArea = v),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('80 m²', '80 م²'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.outline)),
                      Text(
                          tr(
                            'Targeting mid-to-large layouts',
                            'تستهدف المساحات المتوسطة والكبيرة',
                          ),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.outline)),
                      Text(tr('600+ m²', '600+ م²'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.outline)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Text(
              tr('Finishing Level', 'مستوى التشطيب'),
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.onSurface),
            ),
            const SizedBox(height: 6),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3.1,
              children: [
                tr('Core & Shell', 'على المحارة / طوب أحمر'),
                tr('Semi-Finished', 'نصف تشطيب'),
                tr('Fully Finished', 'تشطيب كامل'),
                tr('Ultra-Super Lux', 'ألترا سوبر لوكس'),
              ].asMap().entries.map((e) {
                final active = _finishingIdxs.contains(e.key);
                return InkWell(
                  onTap: () {
                    setState(() {
                      if (active) {
                        _finishingIdxs.remove(e.key);
                      } else {
                        _finishingIdxs.add(e.key);
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: active
                          ? AqariColors.primaryContainer
                          : AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            e.value,
                            style: AqariTypography.labelMd.copyWith(
                              color: active
                                  ? AqariColors.onPrimary
                                  : AqariColors.onSurface,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (active)
                          const Icon(Icons.check,
                              size: 16, color: AqariColors.secondaryFixed),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            Text(
              tr('Delivery Phase & Condition', 'مرحلة التسليم وحالة الطرح'),
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.onSurface),
            ),
            const SizedBox(height: 6),
            _segmentedRow(
              options: [
                tr('New Launch', 'طرح جديد'),
                tr('Primary Developer', 'من المطور مباشرة'),
                tr('Secondary Resale', 'إعادة بيع'),
              ],
              selected: _deliveryIdx,
              onSelect: (v) => setState(() => _deliveryIdx = v),
            ),
            const SizedBox(height: 14),

            Text(
              tr('Must-Have Amenities & Views', 'المرافق والإطلالات الأساسية'),
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.onSurface),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: List.generate(_amenityTitles.length, (i) {
                  final checked = _amenities.contains(i);
                  return CheckboxListTile(
                    value: checked,
                    activeColor: AqariColors.primaryContainer,
                    checkColor: AqariColors.secondaryFixed,
                    title: Text(
                      _amenityTitles[i],
                      style: AqariTypography.bodyMd
                          .copyWith(color: AqariColors.onSurface),
                    ),
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _amenities.add(i);
                        } else {
                          _amenities.remove(i);
                        }
                      });
                    },
                  );
                }),
              ),
            ),
            const SizedBox(height: 18),

            // Section 6: Conditional Investment Criteria
            if (showInvestment) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AqariColors.secondary.withValues(alpha: 0.3),
                  ),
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
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AqariColors.secondaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.work_outline,
                                  size: 18,
                                  color: AqariColors.onSecondaryContainer),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr(
                                    'Investment Portfolio Criteria',
                                    'معايير المحفظة الاستثمارية',
                                  ),
                                  style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.primaryContainer,
                                      fontSize: 15),
                                ),
                                Text(
                                  tr(
                                    'Active Conditional Strategy Flow',
                                    'استراتيجية الاستثمار المشروطة النشطة',
                                  ),
                                  style: AqariTypography.labelSm
                                      .copyWith(color: AqariColors.secondary),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Icon(Icons.trending_up,
                            color: AqariColors.secondary),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      tr('PRIMARY FINANCIAL OBJECTIVE', 'الهدف المالي الرئيسي'),
                      style: AqariTypography.labelSm
                          .copyWith(color: AqariColors.outline),
                    ),
                    const SizedBox(height: 6),
                    _segmentedRow(
                      options: [
                        tr('Rental Yield', 'عائد إيجاري'),
                        tr('Capital Gains', 'نمو رأسمالي'),
                        tr('Balanced / Both', 'متوازن / كلاهما'),
                      ],
                      selected: _objectiveIdx,
                      onSelect: (v) => setState(() => _objectiveIdx = v),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr('TARGET HOLDING HORIZON', 'أفق الاحتفاظ المستهدف'),
                      style: AqariTypography.labelSm
                          .copyWith(color: AqariColors.outline),
                    ),
                    const SizedBox(height: 6),
                    _segmentedRow(
                      options: [
                        tr('Short (1-2y)', 'قصير (1-2 سنة)'),
                        tr('Medium (3-5y)', 'متوسط (3-5 سنوات)'),
                        tr('Long (5-10y+)', 'طويل (5-10+ سنوات)'),
                      ],
                      selected: _horizonIdx,
                      onSelect: (v) => setState(() => _horizonIdx = v),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr('TARGET HIGH-PERFORMANCE ASSET', 'فئة الأصول المستهدفة'),
                      style: AqariTypography.labelSm
                          .copyWith(color: AqariColors.outline),
                    ),
                    const SizedBox(height: 6),
                    ...[
                      tr(
                        'Residential Buy-to-Let (New Cairo / Zayed)',
                        'سكني للتأجير (القاهرة الجديدة / زايد)',
                      ),
                      tr(
                        'Branded Hotel Residences • Managed Operator',
                        'وحدات فندقية فاخرة • إدارة تشغيل متخصصة',
                      ),
                      tr(
                        'Commercial Medical Clinics & Strip Malls',
                        'عيادات طبية ومراكز تجارية',
                      ),
                    ].asMap().entries.map((e) {
                      final active = _assetClassIdx == e.key;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: InkWell(
                          onTap: () =>
                              setState(() => _assetClassIdx = e.key),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.primaryContainer
                                  : AqariColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    e.value,
                                    style: AqariTypography.labelMd.copyWith(
                                      color: active
                                          ? AqariColors.onPrimary
                                          : AqariColors.onSurface,
                                    ),
                                  ),
                                ),
                                Icon(
                                  active
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  size: 18,
                                  color: active
                                      ? AqariColors.secondaryFixed
                                      : AqariColors.outline,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Text(
                      tr('RISK & DEVELOPER TOLERANCE', 'مستوى المخاطرة والمطور'),
                      style: AqariTypography.labelSm
                          .copyWith(color: AqariColors.outline),
                    ),
                    const SizedBox(height: 6),
                    _segmentedRow(
                      options: [
                        tr('Blue-Chip Only', 'مطورون كبار فقط'),
                        tr('Emerging Hubs', 'مناطق واعدة'),
                        tr('High Growth', 'نمو مرتفع'),
                      ],
                      selected: _riskIdx,
                      onSelect: (v) => setState(() => _riskIdx = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Section 7: AI Personalization Note
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: AqariColors.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.verified_user_outlined,
                        size: 17, color: AqariColors.onSecondaryContainer),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'AQARI AI Personalization Note',
                            'ملاحظة التخصيص الذكي في عقاري',
                          ),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primaryContainer),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tr(
                            'The selected parameters directly calibrate our machine learning matching algorithm, listing priority scores, and push alerts.',
                            'تعمل المعايير المختارة مباشرة على ضبط خوارزمية المطابقة الذكية وترتيب أولويات العقارات والتنبيهات الفورية.',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Bottom Actions
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushNamed(AqariRouteNames.aiRecommendations);
                },
                icon: const Icon(Icons.bookmark_added_outlined,
                    size: 19, color: AqariColors.secondaryFixed),
                label: Text(tr('Save Preferences', 'حفظ التفضيلات')),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _selectedPurposes
                        ..clear()
                        ..add(0);
                      _selectedTypes
                        ..clear()
                        ..add(0);
                    });
                  },
                  icon: const Icon(Icons.restart_alt,
                      size: 18, color: AqariColors.onSurfaceVariant),
                  label: Text(
                    tr('Reset All', 'إعادة تعيين الكل'),
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: Text(
                    tr('Skip for Now', 'تخطي الآن'),
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.secondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _budgetCard(String title, String val, String sub) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.outline, fontSize: 9),
          ),
          const SizedBox(height: 4),
          Text(
            val,
            style: AqariTypography.headlineSm
                .copyWith(color: AqariColors.primaryContainer),
          ),
          Text(
            sub,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.secondary, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _segmentedRow({
    required List<String> options,
    required int selected,
    required ValueChanged<int> onSelect,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final active = selected == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  color: active
                      ? AqariColors.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  options[i],
                  style: AqariTypography.labelSm.copyWith(
                    color: active
                        ? AqariColors.onPrimary
                        : AqariColors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
