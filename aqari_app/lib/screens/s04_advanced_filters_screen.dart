import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_dataset_locations.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_interactive_map_sheet.dart';
import '../widgets/aqari_profile_avatar.dart';

class AdvancedFiltersScreen extends StatefulWidget {
  const AdvancedFiltersScreen({super.key});

  @override
  State<AdvancedFiltersScreen> createState() => _AdvancedFiltersScreenState();
}

class _AdvancedFiltersScreenState extends State<AdvancedFiltersScreen> {
  String _purpose = 'For Sale';
  final Set<String> _selectedTypes = {'Villa', 'Penthouse'};
  RangeValues _priceRange = const RangeValues(15, 45);
  String _pricePreset = '25M - 50M';
  RangeValues _areaRange = const RangeValues(200, 650);
  String _areaPreset = '200 - 400 m²';
  String _selectedBeds = '4';
  String _selectedBaths = '4';
  String _furnishing = 'Furnished';
  String _finishing = 'Ultra Super Lux';
  String _handover = 'Ready to Move';
  int _aiTier = 0;

  String _selectedGov = 'Cairo';
  String _selectedCity = 'New Cairo';
  String _selectedDistrict = 'General District';
  int _neighborhoodIdx = 0;
  LatLng? _mapCoords;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await AqariDatasetLocations.ensureLoaded();
      if (mounted) setState(() {});
    });
  }

  List<(String, String)> get _governorates => AqariDatasetLocations.governorates
      .map((g) => (g, AqariDatasetLocations.localizedGovernorate(g)))
      .toList();

  List<(String, String)> get _cities =>
      AqariDatasetLocations.citiesFor(_selectedGov)
          .map((c) => (c, AqariDatasetLocations.localizedCity(c)))
          .toList();

  List<(String, String)> get _districts =>
      AqariDatasetLocations.districtsFor(_selectedCity)
          .map((d) => (d, AqariDatasetLocations.localizedDistrict(d)))
          .toList();

  static const List<(String, String)> _neighborhoods = [
    ('All Neighborhoods', 'جميع المجاورات'),
    ('Zone A • Gated Villas', 'المنطقة أ • فيلات خاصة'),
    ('Zone B • Golf View', 'المنطقة ب • إطلالة جولف'),
    ('Zone C • Waterfront', 'المنطقة ج • واجهة بحرية'),
  ];

  void _pickLocationOption(
    String title,
    List<(String, String)> options,
    String currentKey,
    ValueChanged<String> onPicked,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AqariColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.6,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AqariTypography.headlineSm),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (_, i) {
                      final selected = options[i].$1 == currentKey;
                      return ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 8),
                        title: Text(
                          options[i].$2,
                          style: AqariTypography.bodyMd.copyWith(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? AqariColors.primaryContainer
                                : AqariColors.onSurface,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(Icons.check_circle,
                                color: AqariColors.secondary)
                            : null,
                        onTap: () {
                          onPicked(options[i].$1);
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _verifiedOnly = true;
  bool _directOwner = false;
  bool _aiValuation = true;
  bool _highResGallery = true;
  bool _virtualTour = false;

  final List<Map<String, dynamic>> _propertyTypeChips = const [
    {'key': 'Apartment', 'ar': 'شقة', 'icon': Icons.apartment},
    {'key': 'Villa', 'ar': 'فيلا', 'icon': Icons.villa},
    {'key': 'Duplex', 'ar': 'دوبلكس', 'icon': Icons.layers},
    {'key': 'Penthouse', 'ar': 'بنتهاوس', 'icon': Icons.roofing},
    {'key': 'Townhouse', 'ar': 'تاون هاوس', 'icon': Icons.holiday_village},
    {'key': 'Twin House', 'ar': 'توين هاوس', 'icon': Icons.cottage},
    {'key': 'Standalone', 'ar': 'فيلا مستقلة', 'icon': Icons.home},
    {'key': 'Commercial', 'ar': 'تجاري', 'icon': Icons.storefront},
    {'key': 'Office', 'ar': 'مكتب إداري', 'icon': Icons.desk},
    {'key': 'Land', 'ar': 'أرض', 'icon': Icons.landscape},
    {'key': 'Administrative', 'ar': 'إداري', 'icon': Icons.corporate_fare},
  ];

  void _resetAll() {
    setState(() {
      _purpose = 'For Sale';
      _selectedTypes
        ..clear()
        ..addAll({'Villa', 'Penthouse'});
      _priceRange = const RangeValues(15, 45);
      _pricePreset = '25M - 50M';
      _areaRange = const RangeValues(200, 650);
      _areaPreset = '200 - 400 m²';
      _selectedBeds = '4';
      _selectedBaths = '4';
      _furnishing = 'Furnished';
      _finishing = 'Ultra Super Lux';
      _handover = 'Ready to Move';
      _aiTier = 0;
      _selectedGov = 'Cairo';
      _selectedCity = 'New Cairo';
      _selectedDistrict = AqariDatasetLocations.districtsFor('New Cairo').first;
      _neighborhoodIdx = 0;
      _verifiedOnly = true;
      _directOwner = false;
      _aiValuation = true;
      _highResGallery = true;
      _virtualTour = false;
    });
    AqariAppState.instance.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.90),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AqariColors.onSurface),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        centerTitle: true,
        title: Text(
          tr('Property Filters', 'فلاتر العقارات'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        actions: [
          TextButton(
            onPressed: _resetAll,
            child: Text(
              tr('Reset All', 'إعادة ضبط الكل'),
              style: AqariTypography.labelMd.copyWith(
                color: AqariColors.secondary,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Active Filter Status Sub-bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AqariColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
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
                                  tr('5 Active Filters', '5 فلاتر نشطة'),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AqariColors.onSecondaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              tr('Refining 1,840 properties', 'تصفية 1,840 عقار'),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AqariColors.outline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.verified,
                            size: 15,
                            color: AqariColors.secondary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            tr('VERIFIED LIVE', 'مباشر وموثق'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // SECTION 1: For Sale / For Rent Toggle
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ('For Sale', tr('For Sale', 'للبيع')),
                        ('For Rent', tr('For Rent', 'للإيجار')),
                      ].map((tab) {
                        final active = _purpose == tab.$1;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _purpose = tab.$1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: active
                                    ? AqariColors.surfaceContainerLowest
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tab.$2,
                                textAlign: TextAlign.center,
                                style: AqariTypography.labelLg.copyWith(
                                  color: active
                                      ? AqariColors.primary
                                      : AqariColors.outline,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 2: Location Hierarchy
                  _FilterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 20,
                                  color: AqariColors.secondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  tr('Location Hierarchy', 'التسلسل الجغرافي للموقع'),
                                  style: AqariTypography.headlineSm,
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                tr('Egypt Prime', 'مصر المتميزة'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _LocationBox(
                                label: tr('Country', 'الدولة'),
                                value: tr('Egypt', 'مصر'),
                                icon: Icons.lock_outline,
                                iconColor: AqariColors.outline,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _LocationBox(
                                label: tr('Governorate', 'المحافظة'),
                                value: AqariDatasetLocations.localizedGovernorate(
                                  _selectedGov,
                                ),
                                icon: Icons.expand_more,
                                iconColor: AqariColors.secondary,
                                onTap: () => _pickLocationOption(
                                  tr('Select Governorate', 'اختر المحافظة'),
                                  _governorates,
                                  _selectedGov,
                                  (v) => setState(() {
                                    _selectedGov = v;
                                    final nextCities =
                                        AqariDatasetLocations.citiesFor(v);
                                    _selectedCity = nextCities.isNotEmpty
                                        ? nextCities.first
                                        : '';
                                    final nextDists =
                                        AqariDatasetLocations.districtsFor(
                                            _selectedCity);
                                    _selectedDistrict = nextDists.first;
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _LocationBox(
                          label: tr('City', 'المدينة'),
                          value: AqariDatasetLocations.localizedCity(_selectedCity),
                          icon: Icons.expand_more,
                          iconColor: AqariColors.secondary,
                          boldValue: true,
                          onTap: () => _pickLocationOption(
                            tr('Select City', 'اختر المدينة'),
                            _cities,
                            _selectedCity,
                            (v) => setState(() {
                              _selectedCity = v;
                              _selectedDistrict =
                                  AqariDatasetLocations.districtsFor(v).first;
                            }),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _LocationBox(
                          label: tr('District / Prestige Compound', 'الحي / الكمبوند الراقي'),
                          value: AqariDatasetLocations.localizedDistrict(
                            _selectedDistrict,
                          ),
                          leadingIcon: Icons.domain,
                          icon: Icons.expand_more,
                          iconColor: AqariColors.secondary,
                          onTap: () => _pickLocationOption(
                            tr('Select District', 'اختر الحي'),
                            _districts,
                            _selectedDistrict,
                            (v) => setState(() => _selectedDistrict = v),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _LocationBox(
                          label: tr('Neighborhood / Sector', 'المجاورة / القطاع'),
                          value: tr(
                            _neighborhoods[_neighborhoodIdx].$1,
                            _neighborhoods[_neighborhoodIdx].$2,
                          ),
                          icon: Icons.tune,
                          iconColor: AqariColors.outline,
                          mutedValue: _neighborhoodIdx == 0,
                          onTap: () => _pickLocationOption(
                            tr('Select Neighborhood', 'اختر المجاورة'),
                            _neighborhoods,
                            _neighborhoods[_neighborhoodIdx].$1,
                            (v) => setState(() {
                              final idx = _neighborhoods
                                  .indexWhere((e) => e.$1 == v);
                              if (idx >= 0) _neighborhoodIdx = idx;
                            }),
                          ),
                        ),
                        const SizedBox(height: 12),
                        AqariEmbeddedMapPreview(
                          center: _mapCoords ??
                              AqariDatasetLocations.coordinatesFor(
                                _selectedGov,
                                _selectedCity,
                              ),
                          height: 112,
                          label:
                              '${AqariDatasetLocations.localizedCity(_selectedCity)}, ${AqariDatasetLocations.localizedGovernorate(_selectedGov)}',
                          onTap: () async {
                            final picked = await showAqariInteractiveMapDialog(
                              context,
                              initialGovernorate: _selectedGov,
                              initialCity: _selectedCity,
                              initialLat: _mapCoords?.latitude,
                              initialLng: _mapCoords?.longitude,
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _selectedGov = picked.governorate;
                                _selectedCity = picked.city;
                                _mapCoords = LatLng(
                                  picked.latitude,
                                  picked.longitude,
                                );
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 3: Property Type
                  _FilterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr('Property Type', 'نوع العقار'),
                              style: AqariTypography.headlineSm,
                            ),
                            Text(
                              tr('${_selectedTypes.length} Selected', 'تم تحديد ${_selectedTypes.length}'),
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _propertyTypeChips.map((item) {
                            final key = item['key'] as String;
                            final label = tr(key, item['ar'] as String);
                            final selected = _selectedTypes.contains(key);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (selected) {
                                    _selectedTypes.remove(key);
                                  } else {
                                    _selectedTypes.add(key);
                                  }
                                });
                              },
                              child: Container(
                                height: 36,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AqariColors.primaryContainer
                                      : AqariColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      item['icon'] as IconData,
                                      size: 16,
                                      color: selected
                                          ? AqariColors.secondaryFixed
                                          : AqariColors.outline,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      label,
                                      style: AqariTypography.labelMd.copyWith(
                                        color: selected
                                            ? AqariColors.onPrimary
                                            : AqariColors.onSurface,
                                      ),
                                    ),
                                    if (selected) ...[
                                      const SizedBox(width: 5),
                                      const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: AqariColors.onPrimary,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 4: Price Range (EGP)
                  _FilterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.payments_outlined,
                                  size: 20,
                                  color: AqariColors.secondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  tr('Price Range (EGP)', 'نطاق السعر (ج.م)'),
                                  style: AqariTypography.headlineSm,
                                ),
                              ],
                            ),
                            Text(
                              tr('In Egyptian Pounds', 'بالجنيه المصري'),
                              style: AqariTypography.labelSm,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _RangeBox(
                                label: tr('Minimum', 'الحد الأدنى'),
                                value:
                                    '${(_priceRange.start * 1000000).round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _RangeBox(
                                label: tr('Maximum', 'الحد الأقصى'),
                                value:
                                    '${(_priceRange.end * 1000000).round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}',
                              ),
                            ),
                          ],
                        ),
                        RangeSlider(
                          values: _priceRange,
                          min: 5,
                          max: 60,
                          activeColor: AqariColors.primaryContainer,
                          inactiveColor: AqariColors.surfaceContainer,
                          onChanged: (val) => setState(() => _priceRange = val),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tr('5M EGP', '5 مليون ج.م'), style: AqariTypography.labelSm),
                            Text(tr('25M EGP', '25 مليون ج.م'), style: AqariTypography.labelSm),
                            Text(tr('60M+ EGP', '60+ مليون ج.م'), style: AqariTypography.labelSm),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            ('< 10M', tr('< 10M', '< 10 مليون')),
                            ('10M - 25M', tr('10M - 25M', '10 - 25 مليون')),
                            ('25M - 50M', tr('25M - 50M', '25 - 50 مليون')),
                            ('50M+', tr('50M+', '50+ مليون')),
                          ].map((preset) {
                            final active = _pricePreset == preset.$1;
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _pricePreset = preset.$1;
                                    if (preset.$1 == '< 10M') {
                                      _priceRange = const RangeValues(5, 10);
                                    } else if (preset.$1 == '10M - 25M') {
                                      _priceRange = const RangeValues(10, 25);
                                    } else if (preset.$1 == '25M - 50M') {
                                      _priceRange = const RangeValues(25, 50);
                                    } else {
                                      _priceRange = const RangeValues(50, 60);
                                    }
                                  }),
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 7),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AqariColors.secondaryContainer
                                          : AqariColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      preset.$2,
                                      textAlign: TextAlign.center,
                                      style: AqariTypography.labelSm.copyWith(
                                        color: active
                                            ? AqariColors.onSecondaryContainer
                                            : AqariColors.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 5: Built-up Area (m²)
                  _FilterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.square_foot,
                                  size: 20,
                                  color: AqariColors.secondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  tr('Built-up Area (m²)', 'مساحة البناء (م²)'),
                                  style: AqariTypography.headlineSm,
                                ),
                              ],
                            ),
                            Text(
                              tr(
                                '${_areaRange.start.round()} — ${_areaRange.end.round()} m²',
                                '${_areaRange.start.round()} — ${_areaRange.end.round()} م²',
                              ),
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        RangeSlider(
                          values: _areaRange,
                          min: 80,
                          max: 1200,
                          activeColor: AqariColors.primaryContainer,
                          inactiveColor: AqariColors.surfaceContainer,
                          onChanged: (val) => setState(() => _areaRange = val),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tr('80 m²', '80 م²'), style: AqariTypography.labelSm),
                            Text(tr('350 m²', '350 م²'), style: AqariTypography.labelSm),
                            Text(tr('1,200+ m²', '1,200+ م²'), style: AqariTypography.labelSm),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            ('100 - 200 m²', tr('100 - 200 m²', '100 - 200 م²')),
                            ('200 - 400 m²', tr('200 - 400 m²', '200 - 400 م²')),
                            ('400+ m²', tr('400+ m²', '400+ م²')),
                          ].map((preset) {
                            final active = _areaPreset == preset.$1;
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _areaPreset = preset.$1;
                                    if (preset.$1 == '100 - 200 m²') {
                                      _areaRange = const RangeValues(100, 200);
                                    } else if (preset.$1 == '200 - 400 m²') {
                                      _areaRange = const RangeValues(200, 400);
                                    } else {
                                      _areaRange = const RangeValues(400, 1200);
                                    }
                                  }),
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 9),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AqariColors.primaryContainer
                                          : AqariColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      preset.$2,
                                      textAlign: TextAlign.center,
                                      style: AqariTypography.labelMd.copyWith(
                                        color: active
                                            ? AqariColors.onPrimary
                                            : AqariColors.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 6: Interior Specifications
                  _FilterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Interior Specifications', 'المواصفات الداخلية'),
                          style: AqariTypography.headlineSm,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr('Bedrooms', 'غرف النوم'),
                              style: AqariTypography.labelMd,
                            ),
                            Text(
                              tr(
                                'Selected: $_selectedBeds Beds',
                                'المحدد: ${_selectedBeds == 'Studio' ? 'استوديو' : _selectedBeds} غرف',
                              ),
                              style: AqariTypography.bodySm,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _SegmentedRow(
                          options: [
                            ('Studio', tr('Studio', 'استوديو')),
                            ('1', '1'),
                            ('2', '2'),
                            ('3', '3'),
                            ('4', '4'),
                            ('5+', '5+'),
                          ],
                          selected: _selectedBeds,
                          onSelect: (v) => setState(() => _selectedBeds = v),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr('Bathrooms', 'الحمامات'),
                              style: AqariTypography.labelMd,
                            ),
                            Text(
                              tr(
                                'Selected: $_selectedBaths Baths',
                                'المحدد: $_selectedBaths حمامات',
                              ),
                              style: AqariTypography.bodySm,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _SegmentedRow(
                          options: const [
                            ('1', '1'),
                            ('2', '2'),
                            ('3', '3'),
                            ('4', '4'),
                            ('5+', '5+'),
                          ],
                          selected: _selectedBaths,
                          onSelect: (v) => setState(() => _selectedBaths = v),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr('Floor Preference', 'تفضيل الطابق'),
                          style: AqariTypography.labelMd,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                tr('Penthouse / Highest Levels', 'بنتهاوس / الأدوار العليا'),
                                style: AqariTypography.bodyMd,
                              ),
                              const Icon(
                                Icons.expand_more,
                                size: 18,
                                color: AqariColors.secondary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr('Furnishing', 'الأثاث والفرش'),
                          style: AqariTypography.labelMd,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ('Any', tr('Any', 'الكل')),
                            ('Furnished', tr('Furnished', 'مفروش')),
                            ('Semi-Furnished', tr('Semi-Furnished', 'نصف مفروش')),
                            ('Unfurnished', tr('Unfurnished', 'غير مفروش')),
                          ].map((f) {
                            final active = _furnishing == f.$1;
                            return GestureDetector(
                              onTap: () => setState(() => _furnishing = f.$1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AqariColors.secondaryContainer
                                      : AqariColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  f.$2,
                                  style: AqariTypography.labelMd.copyWith(
                                    color: active
                                        ? AqariColors.onSecondaryContainer
                                        : AqariColors.onSurface,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr('Finishing Standard', 'مستوى التشطيب'),
                          style: AqariTypography.labelMd,
                        ),
                        const SizedBox(height: 8),
                        GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 3.4,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            ('Core & Shell', tr('Core & Shell', 'على الطوب')),
                            ('Semi-Finished', tr('Semi-Finished', 'نصف تشطيب')),
                            ('Fully Finished', tr('Fully Finished', 'تشطيب كامل')),
                            ('Ultra Super Lux', tr('Ultra Super Lux', 'ألترا سوبر لوكس')),
                          ].map((std) {
                            final active = _finishing == std.$1;
                            return GestureDetector(
                              onTap: () => setState(() => _finishing = std.$1),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AqariColors.primaryContainer
                                      : AqariColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        std.$2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AqariTypography.labelMd.copyWith(
                                          color: active
                                              ? AqariColors.onPrimary
                                              : AqariColors.onSurface,
                                        ),
                                      ),
                                    ),
                                    if (active)
                                      const Icon(
                                        Icons.done,
                                        size: 16,
                                        color: AqariColors.secondaryFixed,
                                      )
                                    else
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AqariColors
                                              .surfaceContainerHighest,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 7: Handover Status & Condition
                  _FilterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Handover Status & Condition', 'حالة التسليم والوضع'),
                          style: AqariTypography.headlineSm,
                        ),
                        const SizedBox(height: 12),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _HandoverCard(
                                  icon: Icons.key_outlined,
                                  count: '${AqariAppState.instance.publishedUnits.where((u) => !u.isOffPlan).length}',
                                  title: tr('Ready to Move', 'جاهز للسكن'),
                                  selected: _handover == 'Ready to Move',
                                  onTap: () => setState(
                                      () => _handover = 'Ready to Move'),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _HandoverCard(
                                  icon: Icons.construction_outlined,
                                  count: '${AqariAppState.instance.publishedUnits.where((u) => u.isOffPlan).length}',
                                  title: tr('Under Construction', 'تحت الإنشاء'),
                                  selected: _handover == 'Under Construction',
                                  onTap: () => setState(
                                      () => _handover = 'Under Construction'),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _HandoverCard(
                                  icon: Icons.sell_outlined,
                                  count: '${AqariAppState.instance.publishedUnits.where((u) => u.sellerType == 'owner').length}',
                                  title: tr('Resale Properties', 'عقارات إعادة بيع'),
                                  selected: _handover == 'Resale Properties',
                                  onTap: () => setState(
                                      () => _handover = 'Resale Properties'),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _HandoverCard(
                                  icon: Icons.apartment_outlined,
                                  count: '${AqariAppState.instance.publishedUnits.where((u) => u.sellerType == 'developer').length}',
                                  title: tr('Developer Launches', 'طروحات المطورين'),
                                  selected: _handover == 'Developer Launches',
                                  onTap: () => setState(
                                      () => _handover = 'Developer Launches'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 8: AQARI Intelligence™
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AqariColors.primaryContainer,
                          AqariColors.primary,
                        ],
                      ),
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
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 20,
                                  color: AqariColors.secondaryFixed,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  tr('AQARI Intelligence™', 'ذكاء عقاري™'),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('Exclusive Model', 'نموذج حصري'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AqariColors.secondaryFixed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tr(
                            'Filtered automatically against actual Egyptian land registry deeds & recent golden zone comps.',
                            'تتم التصفية تلقائيًا وفق عقود الشهر العقاري المصري الفعلية ومقارنات المناطق الذهبية الحديثة.',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AqariColors.outlineVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _AiTierTile(
                          title: tr('Below AI Estimated Value', 'أقل من القيمة التقديرية للذكاء الاصطناعي'),
                          badge: tr('HIGH ROI', 'عائد مرتفع'),
                          subtitle: tr('Priced 5-18% under fair market index', 'سعر أقل بنسبة 5-18% من مؤشر السوق العادل'),
                          selected: _aiTier == 0,
                          onTap: () => setState(() => _aiTier = 0),
                        ),
                        const SizedBox(height: 8),
                        _AiTierTile(
                          title: tr('At Fair Market Value', 'بسعر السوق العادل'),
                          subtitle: tr('Balanced pricing aligned with current trades', 'تسعير متوازن متوافق مع الصفقات الحالية'),
                          selected: _aiTier == 1,
                          onTap: () => setState(() => _aiTier = 1),
                        ),
                        const SizedBox(height: 8),
                        _AiTierTile(
                          title: tr('Premium Trophy Assets', 'أصول فاخرة نادرة'),
                          subtitle: tr('Ultra-rare architectural estates', 'قصور وعقارات معمارية فائقة الندرة'),
                          selected: _aiTier == 2,
                          onTap: () => setState(() => _aiTier = 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SECTION 9: Verification & Assets
                  _FilterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Verification & Assets', 'التوثيق والمزايا'),
                          style: AqariTypography.headlineSm,
                        ),
                        const SizedBox(height: 8),
                        _VerificationSwitchRow(
                          icon: Icons.verified_outlined,
                          title: tr('Verified Properties Only', 'العقارات الموثقة فقط'),
                          subtitle: tr('Legal deeds reviewed by AQARI legal team', 'عقود قانونية تمت مراجعتها من الفريق القانوني لعقاري'),
                          value: _verifiedOnly,
                          onChanged: (v) => setState(() => _verifiedOnly = v),
                        ),
                        const Divider(color: AqariColors.surfaceContainer),
                        _VerificationSwitchRow(
                          icon: Icons.person_outline,
                          title: tr('Direct Owner Listings', 'عروض المالك مباشرة'),
                          subtitle: tr('No broker intermediary fees', 'بدون عمولات وسطاء'),
                          value: _directOwner,
                          onChanged: (v) => setState(() => _directOwner = v),
                        ),
                        const Divider(color: AqariColors.surfaceContainer),
                        _VerificationSwitchRow(
                          icon: Icons.analytics_outlined,
                          title: tr('AI Valuation Included', 'يشمل التقييم بالذكاء الاصطناعي'),
                          subtitle: tr('Automated yield & appreciation curves', 'منحنيات العائد ونمو القيمة التلقائية'),
                          value: _aiValuation,
                          onChanged: (v) => setState(() => _aiValuation = v),
                        ),
                        const Divider(color: AqariColors.surfaceContainer),
                        _VerificationSwitchRow(
                          icon: Icons.photo_camera_outlined,
                          title: tr('High-Res Architectural Gallery', 'معرض صور معمارية عالية الدقة'),
                          subtitle: tr('Studio-inspected visual photography', 'تصوير احترافي معتمد للوحدة'),
                          value: _highResGallery,
                          onChanged: (v) => setState(() => _highResGallery = v),
                        ),
                        const Divider(color: AqariColors.surfaceContainer),
                        _VerificationSwitchRow(
                          icon: Icons.videocam_outlined,
                          title: tr('360° Walkthrough or Video', 'جولة 360° أو فيديو'),
                          subtitle: tr('Immersive virtual private inspection', 'معاينة افتراضية خاصة ومفصلة'),
                          value: _virtualTour,
                          onChanged: (v) => setState(() => _virtualTour = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Disclaimer
                  Center(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.shield_outlined,
                              size: 14,
                              color: AqariColors.secondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tr(
                                'AQARI Curated Luxury Standard Guarantee',
                                'ضمان معيار عقاري للعقارات الفاخرة المختارة',
                              ),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tr(
                            'Every filtered result is vetted against strict land ownership laws.',
                            'تخضع كل نتيجة مفلترة للتحقق وفق قوانين الملكية العقارية الصارمة.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AqariColors.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Fixed Bottom Bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            color: AqariColors.surface.withValues(alpha: 0.94),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _resetAll,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.surfaceContainerLow,
                          foregroundColor: AqariColors.secondary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          tr('Clear Selection', 'مسح التحديد'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          AqariAppState.instance.applyFilters(
                            purpose: _purpose,
                            types: _selectedTypes,
                            minPrice: _priceRange.start,
                            maxPrice: _priceRange.end,
                            minArea: _areaRange.start,
                            maxArea: _areaRange.end,
                            beds: _selectedBeds,
                            baths: _selectedBaths,
                            furnishing: _furnishing,
                            finishing: _finishing,
                            handover: _handover,
                          );
                          Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.searchResults);
                        },
                        icon: const Icon(Icons.tune, size: 18),
                        label: Text(
                          tr('Show Results', 'عرض النتائج'),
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
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterCard extends StatelessWidget {
  final Widget child;
  const _FilterCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
      child: child,
    );
  }
}

class _LocationBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final IconData? leadingIcon;
  final bool boldValue;
  final bool mutedValue;
  final VoidCallback? onTap;

  const _LocationBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.leadingIcon,
    this.boldValue = false,
    this.mutedValue = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AqariTypography.labelSm.copyWith(color: AqariColors.outline),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
          child: Row(
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 16, color: AqariColors.secondary),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.bodyMd.copyWith(
                    fontWeight: boldValue ? FontWeight.w600 : FontWeight.w400,
                    color: mutedValue
                        ? AqariColors.outline
                        : AqariColors.primaryContainer,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: iconColor),
            ],
          ),
          ),
        ),
      ],
    );
  }
}

class _RangeBox extends StatelessWidget {
  final String label;
  final String value;

  const _RangeBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AqariTypography.labelSm.copyWith(color: AqariColors.outline),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AqariTypography.headlineSm.copyWith(
              color: AqariColors.primary,
            ),
          ),
          Text(
            tr('EGP', 'ج.م'),
            style: AqariTypography.bodySm.copyWith(
              color: AqariColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedRow extends StatelessWidget {
  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onSelect;

  const _SegmentedRow({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: options.map((opt) {
          final active = selected == opt.$1;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(opt.$1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: active
                      ? AqariColors.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  opt.$2,
                  textAlign: TextAlign.center,
                  style: AqariTypography.labelMd.copyWith(
                    color: active ? AqariColors.onPrimary : AqariColors.outline,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _HandoverCard extends StatelessWidget {
  final IconData icon;
  final String count;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _HandoverCard({
    required this.icon,
    required this.count,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AqariColors.primaryContainer
              : AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AqariColors.primaryContainer
                : AqariColors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: selected
                  ? Colors.white.withValues(alpha: 0.16)
                  : AqariColors.surfaceContainerLowest,
              child: Icon(
                icon,
                size: 14,
                color: selected
                    ? AqariColors.secondaryFixed
                    : AqariColors.secondary,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              count,
              style: AqariTypography.labelLg.copyWith(
                color: selected ? Colors.white : AqariColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AqariTypography.labelSm.copyWith(
                color: selected
                    ? Colors.white.withValues(alpha: 0.92)
                    : AqariColors.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiTierTile extends StatelessWidget {
  final String title;
  final String? badge;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _AiTierTile({
    required this.title,
    this.badge,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: selected ? 0.16 : 0.06),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AqariTypography.labelLg.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.tertiaryFixedDim,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badge!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AqariColors.tertiaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AqariColors.primaryFixedDim,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            selected
                ? const Icon(
                    Icons.check_circle,
                    size: 20,
                    color: AqariColors.secondaryFixed,
                  )
                : Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _VerificationSwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _VerificationSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 18,
              color: value ? AqariColors.secondary : AqariColors.outline,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AqariTypography.labelMd),
                Text(subtitle, style: AqariTypography.bodySm),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 48,
              height: 26,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value
                    ? AqariColors.primaryContainer
                    : AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Align(
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: value
                        ? AqariColors.secondaryFixed
                        : AqariColors.surfaceContainerLowest,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
