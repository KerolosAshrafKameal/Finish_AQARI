import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_dataset_locations.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_interactive_map_sheet.dart';
import '../widgets/aqari_profile_avatar.dart';

class PropertyLocationScreen extends StatefulWidget {
  const PropertyLocationScreen({super.key});

  @override
  State<PropertyLocationScreen> createState() => _PropertyLocationScreenState();
}

class _PropertyLocationScreenState extends State<PropertyLocationScreen> {
  String _governorate = '';
  String _city = '';
  String _area = '';
  LatLng? _pickedCoords;
  bool _attemptedContinue = false;

  final TextEditingController _streetCtrl = TextEditingController();
  final TextEditingController _buildingCtrl = TextEditingController();
  final TextEditingController _detailsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await AqariDatasetLocations.ensureLoaded();
      if (mounted) setState(() {});
    });
  }

  List<String> get _governorates => AqariDatasetLocations.allEgyptGovernorates;

  List<String> get _cities {
    if (_governorate.isEmpty) {
      return AqariDatasetLocations.govToCities.values
          .expand((e) => e)
          .toSet()
          .toList()
        ..sort();
    }
    final list = AqariDatasetLocations.citiesFor(_governorate);
    return list.isNotEmpty ? list : <String>[_governorate];
  }

  List<String> get _areas {
    if (_city.isEmpty) {
      return const ['General District'];
    }
    return AqariDatasetLocations.districtsFor(_city);
  }

  Future<void> _openInteractiveMap() async {
    final res = await showAqariInteractiveMapDialog(
      context,
      initialGovernorate: _governorate.isNotEmpty ? _governorate : 'Cairo',
      initialCity: _city.isNotEmpty ? _city : 'New Cairo',
      initialLat: _pickedCoords?.latitude,
      initialLng: _pickedCoords?.longitude,
    );
    if (res == null || !mounted) return;
    setState(() {
      _pickedCoords = LatLng(res.latitude, res.longitude);
      if (_governorate.isEmpty) _governorate = res.governorate;
      if (_city.isEmpty) _city = res.city;
    });
  }

  @override
  void dispose() {
    _streetCtrl.dispose();
    _buildingCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  void _pickOption({
    required String title,
    required List<String> options,
    required String current,
    required String Function(String) labelBuilder,
    required ValueChanged<String> onSelected,
  }) {
    String query = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AqariColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = options
                .where((e) =>
                    e.toLowerCase().contains(query.toLowerCase()) ||
                    labelBuilder(e).toLowerCase().contains(query.toLowerCase()))
                .toList();
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.65,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    20, 18, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.primary),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (v) => setModalState(() => query = v),
                      decoration: InputDecoration(
                        hintText: tr('Search...', 'بحث...'),
                        prefixIcon: const Icon(Icons.search, size: 18),
                        filled: true,
                        fillColor: AqariColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: filtered.map((opt) {
                          final selected = opt == current;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(labelBuilder(opt),
                                style: AqariTypography.bodyMd),
                            trailing: selected
                                ? const Icon(Icons.check,
                                    color: AqariColors.secondary)
                                : null,
                            onTap: () {
                              onSelected(opt);
                              Navigator.pop(ctx);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final parts = [
      if (_area.isNotEmpty) AqariDatasetLocations.localizedDistrict(_area),
      if (_city.isNotEmpty) AqariDatasetLocations.localizedCity(_city),
      if (_governorate.isNotEmpty)
        AqariDatasetLocations.localizedGovernorate(_governorate),
    ];
    final summary = parts.isEmpty ? '—' : parts.join(tr(', ', '، '));
    final mapCenter = _pickedCoords ??
        AqariDatasetLocations.coordinatesFor(
          _governorate.isNotEmpty ? _governorate : 'Cairo',
          _city.isNotEmpty ? _city : 'New Cairo',
        );

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              size: 22, color: AqariColors.onSurface),
          onPressed: () => Navigator.maybePop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Text(
              tr('AQARI', 'عقاري'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: AqariColors.secondary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              tr('SELLER HUB', 'مركز البائع'),
              style: AqariTypography.labelMd.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 1.0,
              ),
            ),
          ],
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
                // Logo + Step Progress
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset('assets/images/logo.png', height: 26),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AqariColors.secondaryContainer
                            .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tr('Step 2 of 5', 'الخطوة 2 من 5'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.secondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const LinearProgressIndicator(
                    value: 0.4,
                    minHeight: 6,
                    backgroundColor: AqariColors.surfaceContainerHigh,
                    valueColor:
                        AlwaysStoppedAnimation(AqariColors.primaryContainer),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr('Property Location', 'موقع العقار'),
                  style: AqariTypography.headlineLg
                      .copyWith(color: AqariColors.onSurface),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Where is your property located?',
                    'أين يقع عقارك؟',
                  ),
                  style: AqariTypography.bodyMd
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),

                // 1. Governorate *
                _selectorField(
                  label: tr('Governorate', 'المحافظة'),
                  requiredField: true,
                  hasError: _attemptedContinue && _governorate.isEmpty,
                  value: _governorate.isEmpty
                      ? ''
                      : AqariDatasetLocations.localizedGovernorate(_governorate),
                  hint: tr(
                    'Select Governorate from dataset',
                    'اختر المحافظة من قاعدة البيانات',
                  ),
                  onTap: () => _pickOption(
                    title: tr('Select Governorate', 'اختر المحافظة'),
                    options: _governorates,
                    current: _governorate,
                    labelBuilder: AqariDatasetLocations.localizedGovernorate,
                    onSelected: (v) => setState(() {
                      _governorate = v;
                      final validCities = AqariDatasetLocations.citiesFor(v);
                      if (!validCities.contains(_city)) {
                        _city = '';
                        _area = '';
                      }
                      _pickedCoords = AqariDatasetLocations.coordinatesFor(
                        v,
                        validCities.isNotEmpty ? validCities.first : '',
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),

                // 2. City *
                _selectorField(
                  label: tr('City', 'المدينة'),
                  requiredField: true,
                  hasError: _attemptedContinue && _city.isEmpty,
                  value: _city.isEmpty
                      ? ''
                      : AqariDatasetLocations.localizedCity(_city),
                  hint: tr(
                    'Select City from dataset',
                    'اختر المدينة من قاعدة البيانات',
                  ),
                  onTap: () => _pickOption(
                    title: tr('Select City', 'اختر المدينة'),
                    options: _cities,
                    current: _city,
                    labelBuilder: AqariDatasetLocations.localizedCity,
                    onSelected: (v) => setState(() {
                      _city = v;
                      final validAreas = AqariDatasetLocations.districtsFor(v);
                      if (!validAreas.contains(_area)) {
                        _area = '';
                      }
                      _pickedCoords = AqariDatasetLocations.coordinatesFor(
                        _governorate,
                        v,
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),

                // 3. Area / District *
                _selectorField(
                  label: tr('Area / District', 'المنطقة / الحي'),
                  requiredField: true,
                  hasError: _attemptedContinue && _area.isEmpty,
                  value: _area.isEmpty
                      ? ''
                      : AqariDatasetLocations.localizedDistrict(_area),
                  hint: tr(
                    'Select Area / Compound from dataset',
                    'اختر المنطقة / الكمبوند من قاعدة البيانات',
                  ),
                  onTap: () => _pickOption(
                    title: tr('Select Area / District', 'اختر المنطقة / الحي'),
                    options: _areas,
                    current: _area,
                    labelBuilder: AqariDatasetLocations.localizedDistrict,
                    onSelected: (v) => setState(() => _area = v),
                  ),
                ),
                const SizedBox(height: 14),

                // 4. Street Name
                _textInputField(
                  label: tr('Street Name', 'اسم الشارع'),
                  controller: _streetCtrl,
                  hint: tr(
                    'e.g., Teseen Street, El Hegaz Street',
                    'مثال: شارع التسعين، شارع الحجاز',
                  ),
                ),
                const SizedBox(height: 14),

                // 5. Building Number
                _textInputField(
                  label: tr('Building Number', 'رقم المبنى'),
                  controller: _buildingCtrl,
                  hint: tr('e.g., Building 14B', 'مثال: مبنى 14 ب'),
                ),
                const SizedBox(height: 14),

                // 6. Additional Location Details
                _textInputField(
                  label: tr(
                    'Additional Location Details',
                    'تفاصيل إضافية للموقع',
                  ),
                  controller: _detailsCtrl,
                  hint: tr(
                    'Landmarks, compound gate, or floor directions',
                    'معالم قريبة، بوابة الكمبوند، أو وصف الوصول',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 18),

                // Real Interactive Egypt Map Preview
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr('Property Location on Map', 'موقع العقار على الخريطة'),
                      style: AqariTypography.labelLg
                          .copyWith(color: AqariColors.onSurface),
                    ),
                    Text(
                      tr('Tap to pick pin', 'اضغط لتحديد الموقع'),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.secondary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AqariEmbeddedMapPreview(
                  center: mapCenter,
                  height: 156,
                  label: _pickedCoords != null
                      ? '${_pickedCoords!.latitude.toStringAsFixed(4)}, ${_pickedCoords!.longitude.toStringAsFixed(4)} • $summary'
                      : (summary == '—'
                          ? tr('Cairo, Egypt • Tap to choose pin', 'القاهرة، مصر • اضغط لاختيار الموقع')
                          : summary),
                  onTap: _openInteractiveMap,
                ),
                const SizedBox(height: 14),

                // Location Summary Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer
                              .withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.pin_drop_outlined,
                            size: 19, color: AqariColors.onSecondaryContainer),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('SELECTED LOCATION', 'الموقع المختار'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.outline),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              summary,
                              style: AqariTypography.labelLg
                                  .copyWith(color: AqariColors.onSurface),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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

          // Sticky Footer Bar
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
                    color: AqariColors.primaryContainer.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.surfaceContainerLow,
                          foregroundColor: AqariColors.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: Text(tr('Back', 'رجوع')),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primaryContainer,
                          foregroundColor: AqariColors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          if (_governorate.isEmpty ||
                              _city.isEmpty ||
                              _area.isEmpty) {
                            setState(() => _attemptedContinue = true);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  backgroundColor: AqariColors.error,
                                  content: Text(
                                    tr(
                                      'Please complete all required (*) fields before continuing.',
                                      'يرجى إدخال جميع الحقول المطلوبة (*) قبل المتابعة.',
                                    ),
                                  ),
                                ),
                              );
                            return;
                          }
                          final draft = AqariAppState.instance.ownerDraft;
                          draft.governorate = _governorate;
                          draft.city = _city;
                          draft.district = _area;
                          draft.latitude = mapCenter.latitude;
                          draft.longitude = mapCenter.longitude;
                          draft.locationId = _governorate == 'Giza'
                              ? 2
                              : (_city.contains('Capital')
                                  ? 3
                                  : (_governorate == 'Matruh' ? 4 : 1));
                          Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.propertySpecifications);
                        },
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: Text(tr('Continue', 'متابعة')),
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

  Widget _selectorField({
    required String label,
    required bool requiredField,
    bool hasError = false,
    required String value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AqariTypography.labelLg
                  .copyWith(color: AqariColors.onSurface),
            ),
            if (requiredField)
              Text(
                ' *',
                style:
                    AqariTypography.labelLg.copyWith(color: AqariColors.error),
              ),
            if (hasError) ...[
              const SizedBox(width: 8),
              Text(
                tr('Required', 'مطلوب'),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: hasError
                  ? Border.all(color: AqariColors.error, width: 1.5)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: AqariColors.primaryContainer.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value.isEmpty ? hint : value,
                    style: AqariTypography.bodyMd.copyWith(
                      color: value.isEmpty
                          ? AqariColors.outline
                          : AqariColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.expand_more,
                    size: 20,
                    color: hasError ? AqariColors.error : AqariColors.outline),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _textInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AqariTypography.labelLg
                  .copyWith(color: AqariColors.onSurface),
            ),
            Text(
              tr('Optional', 'اختياري'),
              style:
                  AqariTypography.bodySm.copyWith(color: AqariColors.outline),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                AqariTypography.bodyMd.copyWith(color: AqariColors.outline),
            filled: true,
            fillColor: AqariColors.surfaceContainerLowest,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
