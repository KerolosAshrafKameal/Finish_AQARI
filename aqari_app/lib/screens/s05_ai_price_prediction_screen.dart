import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_dataset_locations.dart';
import '../services/aqari_price_prediction_service.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class AiPricePredictionScreen extends StatefulWidget {
  const AiPricePredictionScreen({super.key});

  @override
  State<AiPricePredictionScreen> createState() =>
      _AiPricePredictionScreenState();
}

class _AiPricePredictionScreenState extends State<AiPricePredictionScreen> {
  final bool _compareWithExisting = true;
  String _selectedGovernorate = 'Cairo';
  String _selectedArea = 'New Cairo';
  String _selectedCompound = 'No Compound';
  String _selectedType = 'Villa';
  String _selectedPlanType = 'Ready';
  String _selectedFinishing = 'Ultra Super Lux';
  bool _isStudio = false;
  String _bedsBeforeStudio = '4';
  final TextEditingController _sqmCtrl = TextEditingController(text: '420');
  final TextEditingController _bedsCtrl = TextEditingController(text: '4');
  final TextEditingController _bathsCtrl = TextEditingController(text: '4');
  final TextEditingController _dpEgpCtrl = TextEditingController(text: '0');
  final TextEditingController _dpPctCtrl = TextEditingController(text: '0');

  bool _predictionRequested = false;
  bool _isPredicting = false;
  bool _syncingDp = false;
  String _lastDpEdited = 'pct';
  String? _serverValidationError;
  AqariPricePredictionResult? _latestResult;

  String? get _dpEgpError => AqariNumericValidator.validateNumberText(
        _dpEgpCtrl.text,
        required: false,
        min: 0,
      );

  String? get _dpPctError => AqariNumericValidator.validateNumberText(
        _dpPctCtrl.text,
        required: false,
        min: 0,
        max: 100,
      );

  bool get _hasAnyNonNumericError {
    if (!AqariNumericValidator.isStrictNumeric(_sqmCtrl.text, allowDecimal: true)) {
      return true;
    }
    if (!_isStudio &&
        !AqariNumericValidator.isStrictNumeric(_bedsCtrl.text, allowDecimal: false)) {
      return true;
    }
    if (!AqariNumericValidator.isStrictNumeric(_bathsCtrl.text, allowDecimal: false)) {
      return true;
    }
    if (_dpEgpError != null || _dpPctError != null) return true;
    return false;
  }

  AqariAreaValidationResult _currentValidation() {
    final areaVal = AqariNumericValidator.parseStrictDouble(_sqmCtrl.text);
    final bedsVal =
        _isStudio ? 0 : AqariNumericValidator.parseStrictInt(_bedsCtrl.text);
    final bathsVal = AqariNumericValidator.parseStrictInt(_bathsCtrl.text);
    final base = AqariPricePredictionService.validateAreaAllocation(
      areaSqm: areaVal,
      beds: bedsVal,
      baths: bathsVal,
      isStudio: _isStudio,
      type: _selectedType,
    );
    final areaNonNumErr = !AqariNumericValidator.isStrictNumeric(
      _sqmCtrl.text,
      allowDecimal: true,
    )
        ? AqariNumericValidator.validateNumberText(_sqmCtrl.text, min: 20, max: 5000)
        : null;
    final bedsNonNumErr = (!_isStudio &&
            !AqariNumericValidator.isStrictNumeric(_bedsCtrl.text, allowDecimal: false))
        ? AqariNumericValidator.validateNumberText(
            _bedsCtrl.text,
            allowDecimal: false,
            min: 0,
            max: 20,
          )
        : null;
    final bathsNonNumErr = !AqariNumericValidator.isStrictNumeric(
      _bathsCtrl.text,
      allowDecimal: false,
    )
        ? AqariNumericValidator.validateNumberText(
            _bathsCtrl.text,
            allowDecimal: false,
            min: 0,
            max: 20,
          )
        : null;
    return AqariAreaValidationResult(
      isValid: base.isValid && !_hasAnyNonNumericError,
      maxBedrooms: base.maxBedrooms,
      maxBathrooms: base.maxBathrooms,
      areaError: areaNonNumErr ?? base.areaError,
      bedsError: bedsNonNumErr ?? base.bedsError,
      bathsError: bathsNonNumErr ?? base.bathsError,
      generalError: _dpEgpError ?? _dpPctError ?? base.generalError,
    );
  }

  // Committed snapshot shown in the Prediction Card below (updates ONLY on Predict tap)
  String _committedArea = 'New Cairo';
  String _committedCompound = 'No Compound';
  String _committedType = 'Villa';
  String _committedPlanType = 'Ready';
  String _committedFinishing = 'Ultra Super Lux';
  String _committedSqm = '420';
  String _committedBeds = '4';
  String _committedBaths = '4';
  bool _committedIsStudio = false;

  bool get _hasPendingSpecChanges =>
      _predictionRequested &&
      (_committedArea != _selectedArea ||
          _committedCompound != _selectedCompound ||
          _committedType != _selectedType ||
          _committedPlanType != _selectedPlanType ||
          _committedFinishing != _selectedFinishing ||
          _committedSqm != _sqmCtrl.text.trim() ||
          _committedBeds != _bedsCtrl.text.trim() ||
          _committedBaths != _bathsCtrl.text.trim() ||
          _committedIsStudio != _isStudio);

  Map<String, List<String>> _districtToCompounds = const {
    'New Cairo': ['No Compound', '5th Settlement', 'Taj City Compound', 'Mountain View iCity Compound'],
    'New Capital City': ['No Compound', 'Il Bosco', 'R7'],
    'Sheikh Zayed': ['No Compound', 'Village West Compound', 'Solana', 'ZED West Compound'],
    '6th of October': ['No Compound', 'Badya Palm Hills Compound', 'O West Compound'],
    'North Coast': ['No Compound', 'Marassi', 'Hacienda Bay', 'Silver Sands'],
  };

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadServerMetadata);
  }

  double _referenceValuationEgp() {
    if (_latestResult != null && !_hasPendingSpecChanges) {
      return _latestResult!.estimatedPriceEgp.toDouble();
    }
    final sqm = double.tryParse(_sqmCtrl.text.replaceAll(',', '').trim()) ?? 420;
    final beds = _isStudio ? 0 : (int.tryParse(_bedsCtrl.text.trim()) ?? 4);
    final baths = int.tryParse(_bathsCtrl.text.trim()) ?? 4;
    final areaRate = switch (_selectedArea) {
      'New Cairo' => 76000.0,
      'Sheikh Zayed' => 72000.0,
      'New Capital City' || 'New Capital' => 62000.0,
      'North Coast' => 84000.0,
      _ => 68000.0,
    };
    final typeMult = switch (_selectedType) {
      'Villa' => 1.08,
      'Penthouse' => 1.0,
      'Townhouse' => 0.94,
      _ => 0.86,
    };
    final finishMult = switch (_selectedFinishing) {
      'Ultra Super Lux' => 1.045,
      'Super Lux' => 0.97,
      'Semi-Finished' => 0.85,
      _ => 0.78,
    };
    final base = sqm * areaRate * typeMult * finishMult;
    final roomAdj = (beds - 4) * 450000 + (baths - 4) * 250000;
    return (base + roomAdj).clamp(2500000.0, 180000000.0);
  }

  void _onDpEgpChanged(String value) {
    if (_syncingDp) return;
    _syncingDp = true;
    _lastDpEdited = 'egp';
    final egp = AqariNumericValidator.parseStrictDouble(value);
    if (egp != null) {
      final total = _referenceValuationEgp();
      final pct = total > 0 ? ((egp / total) * 100).clamp(0.0, 100.0) : 0.0;
      _dpPctCtrl.text = pct.toStringAsFixed(1);
    }
    _syncingDp = false;
    setState(() => _serverValidationError = null);
  }

  void _onDpPctChanged(String value) {
    if (_syncingDp) return;
    _syncingDp = true;
    _lastDpEdited = 'pct';
    final pct = AqariNumericValidator.parseStrictDouble(value);
    if (pct != null) {
      final total = _referenceValuationEgp();
      final egp = (total * (pct.clamp(0.0, 100.0) / 100.0)).round();
      _dpEgpCtrl.text = egp.toString();
    }
    _syncingDp = false;
    setState(() => _serverValidationError = null);
  }

  List<String> _compoundOptionsFor(String area) {
    final fromMeta = _districtToCompounds[area];
    final fromDataset = AqariDatasetLocations.districtsFor(area);
    final raw = (fromMeta != null && fromMeta.isNotEmpty)
        ? fromMeta
        : (fromDataset.isNotEmpty ? fromDataset : const ['No Compound']);
    final unique = <String>{'No Compound'};
    for (final c in raw) {
      if (unique.length >= 40) break;
      unique.add(c);
    }
    return unique.toList();
  }

  Future<void> _loadServerMetadata() async {
    await AqariDatasetLocations.ensureLoaded();
    final meta = await AqariPricePredictionService.instance.fetchMetadata();
    if (!mounted) return;
    final rawComp = meta?['district_to_compounds'];
    setState(() {
      if (rawComp is Map<String, dynamic>) {
        _districtToCompounds = rawComp.map(
          (k, v) => MapEntry(k, (v as List).map((e) => e.toString()).toList()),
        );
      }
      final valid = _compoundOptionsFor(_selectedArea);
      if (!valid.contains(_selectedCompound)) {
        _selectedCompound = valid.first;
      }
    });
  }

  AqariPricePredictionInput _buildInput() {
    return AqariPricePredictionInput(
      type: _selectedType,
      governorate: _selectedGovernorate,
      cityDistrict: _selectedArea,
      compound: _selectedCompound,
      planType: _selectedPlanType,
      areaSqm: double.tryParse(_sqmCtrl.text.replaceAll(',', '').trim()) ?? 0,
      beds: int.tryParse(_bedsCtrl.text.trim()) ?? 0,
      baths: int.tryParse(_bathsCtrl.text.trim()) ?? 0,
      isStudio: _isStudio,
      downPaymentEgp:
          double.tryParse(_dpEgpCtrl.text.replaceAll(',', '').trim()) ?? 0,
      downPaymentPercent:
          double.tryParse(_dpPctCtrl.text.replaceAll(',', '').trim()) ?? 0,
    );
  }

  Future<void> _runPrediction() async {
    if (_isPredicting) return;
    final validation = _currentValidation();
    if (!validation.isValid) {
      setState(() {
        _serverValidationError = validation.firstError;
      });
      return;
    }

    setState(() {
      _isPredicting = true;
      _serverValidationError = null;
    });
    try {
      final res = await AqariPricePredictionService.instance.predictPrice(
        _buildInput(),
      );
      if (!mounted) return;
      setState(() {
        _latestResult = res;
        _predictionRequested = true;
        _isPredicting = false;
        _committedArea = _selectedArea;
        _committedCompound = _selectedCompound;
        _committedType = _selectedType;
        _committedPlanType = _selectedPlanType;
        _committedFinishing = _selectedFinishing;
        _committedSqm = _sqmCtrl.text.trim();
        _committedBeds = _isStudio ? '0' : _bedsCtrl.text.trim();
        _committedBaths = _bathsCtrl.text.trim();
        _committedIsStudio = _isStudio;
      });
      if (_lastDpEdited == 'pct') {
        _onDpPctChanged(_dpPctCtrl.text);
      } else {
        _onDpEgpChanged(_dpEgpCtrl.text);
      }
      if (_compareWithExisting && AqariSupabaseService.instance.isSignedIn) {
        try {
          await AqariSupabaseService.instance.insertRow('price_predictions', {
            'unit_id': AqariAppState.instance.selectedUnit.unitId,
            'predicted_price': res.estimatedPriceEgp,
          });
        } catch (_) {}
      }
    } on AqariMlValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _serverValidationError = e.message;
        _isPredicting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _serverValidationError = e.toString();
        _isPredicting = false;
      });
    }
  }

  int _computeEstimatedEgp() {
    if (_latestResult != null) return _latestResult!.estimatedPriceEgp;
    final sqm = double.tryParse(_committedSqm) ?? 420;
    final beds = _committedIsStudio ? 0 : (int.tryParse(_committedBeds) ?? 4);
    final baths = int.tryParse(_committedBaths) ?? 4;
    final areaRate = switch (_committedArea) {
      'New Cairo' => 76000.0,
      'Sheikh Zayed' => 72000.0,
      'New Capital City' || 'New Capital' => 62000.0,
      'North Coast' => 84000.0,
      _ => 68000.0,
    };
    final typeMult = switch (_committedType) {
      'Villa' => 1.08,
      'Penthouse' => 1.0,
      'Townhouse' => 0.94,
      _ => 0.86,
    };
    final finishMult = switch (_committedFinishing) {
      'Ultra Super Lux' => 1.045,
      'Super Lux' => 0.97,
      'Semi-Finished' => 0.85,
      _ => 0.78,
    };
    final base = sqm * areaRate * typeMult * finishMult;
    final roomAdj = (beds - 4) * 450000 + (baths - 4) * 250000;
    final raw = (base + roomAdj).clamp(2500000, 180000000).round();
    return ((raw / 50000).round() * 50000);
  }

  int _computeLowEgp() =>
      _latestResult?.conservativeEgp ?? ((_computeEstimatedEgp() * 0.94).round());

  int _computeHighEgp() =>
      _latestResult?.highBoundEgp ?? ((_computeEstimatedEgp() * 1.06).round());

  int _computeRatePerSqm() {
    if (_latestResult != null) return _latestResult!.pricePerSqmEgp;
    final sqm = (double.tryParse(_committedSqm) ?? 420).clamp(1, 100000);
    return (_computeEstimatedEgp() / sqm).round();
  }

  String _localizedCommittedType() {
    return switch (_committedType) {
      'Villa' => tr('Villa', 'فيلا'),
      'Penthouse' => tr('Penthouse', 'بنتهاوس'),
      'Apartment' => tr('Apartment', 'شقة'),
      'Townhouse' => tr('Townhouse', 'تاون هاوس'),
      'Duplex' => tr('Duplex', 'دوبلكس'),
      'Chalet' => tr('Chalet', 'شاليه'),
      _ => _committedType,
    };
  }

  String _localizedCommittedArea() {
    return switch (_committedArea) {
      'New Cairo' => tr('New Cairo', 'القاهرة الجديدة'),
      'Sheikh Zayed' => tr('Sheikh Zayed', 'الشيخ زايد'),
      'New Capital City' || 'New Capital' => tr('New Capital', 'العاصمة الإدارية'),
      'North Coast' => tr('North Coast', 'الساحل الشمالي'),
      '6th of October' => tr('6th of October', '6 أكتوبر'),
      'Maadi' => tr('Maadi', 'المعادي'),
      _ => _committedArea,
    };
  }

  String _formatEgp(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => ',',
    );
  }

  @override
  void dispose() {
    _sqmCtrl.dispose();
    _bedsCtrl.dispose();
    _bathsCtrl.dispose();
    _dpEgpCtrl.dispose();
    _dpPctCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: AqariColors.onSurface,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.villa,
                size: 18,
                color: AqariColors.secondaryFixed,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('AQARI ELITE', 'عقاري إيليت'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.secondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    tr('Property Valuation Detail', 'تفاصيل تقييم العقار'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AqariTypography.headlineSm,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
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
            // Interactive UX State Switcher
            // Active Valuation Status Pill
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AqariColors.secondaryFixed,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              tr('Active Valuation', 'تقييم نشط'),
                              textAlign: TextAlign.center,
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            _buildActiveView(context),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand Identity & Model Version
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 28,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        tr('VALUATION INTELLIGENCE ENGINE', 'محرك التقييم الذكي'),
                        overflow: TextOverflow.ellipsis,
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AqariColors.secondaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified,
                      size: 14,
                      color: AqariColors.onSecondaryContainer,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tr('v4.8 Verified Comp', 'إصدار 4.8 موثق'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Property Valuation Form Card (Layout per Image 2)
          Builder(
            builder: (context) {
              final validation = _currentValidation();
              final errorBanner = validation.firstError ?? _serverValidationError;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: AqariColors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            tr(
                              'ENTER PROPERTY SPECS FOR AI PREDICTION',
                              'أدخل مواصفات العقار لتوقع السعر',
                            ),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 1. Property Types Row at the Top
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ('Villa', tr('Villa', 'فيلا')),
                        ('Penthouse', tr('Penthouse', 'بنتهاوس')),
                        ('Apartment', tr('Apartment', 'شقة')),
                        ('Townhouse', tr('Townhouse', 'تاون هاوس')),
                        ('Duplex', tr('Duplex', 'دوبلكس')),
                        ('Chalet', tr('Chalet', 'شاليه')),
                      ].map((type) {
                        final active = _selectedType == type.$1;
                        return ChoiceChip(
                          label: Text(type.$2),
                          selected: active,
                          onSelected: (_) =>
                              setState(() => _selectedType = type.$1),
                          selectedColor: AqariColors.primaryContainer,
                          backgroundColor: AqariColors.surfaceContainerLowest,
                          labelStyle: AqariTypography.labelSm.copyWith(
                            color: active ? Colors.white : AqariColors.onSurface,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    // 2. Governorate & Area/City directly below Property Types
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            key: ValueKey('gov-$_selectedGovernorate'),
                            initialValue: AqariDatasetLocations.governorates
                                    .contains(_selectedGovernorate)
                                ? _selectedGovernorate
                                : AqariDatasetLocations.governorates.first,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: tr('Governorate', 'المحافظة'),
                              filled: true,
                              fillColor: AqariColors.surfaceContainerLowest,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            items: AqariDatasetLocations.governorates
                                .map(
                                  (g) => DropdownMenuItem(
                                    value: g,
                                    child: Text(
                                      AqariDatasetLocations.localizedGovernorate(
                                        g,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              final areas = AqariDatasetLocations.citiesFor(v);
                              setState(() {
                                _selectedGovernorate = v;
                                if (areas.isNotEmpty) {
                                  _selectedArea = areas.first;
                                }
                                _selectedCompound =
                                    _compoundOptionsFor(_selectedArea).first;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Builder(
                            builder: (_) {
                              final areas = AqariDatasetLocations.citiesFor(
                                _selectedGovernorate,
                              );
                              final currentArea = areas.contains(_selectedArea)
                                  ? _selectedArea
                                  : (areas.isNotEmpty
                                      ? areas.first
                                      : _selectedArea);
                              return DropdownButtonFormField<String>(
                                key: ValueKey(
                                  'area-$_selectedGovernorate-$currentArea',
                                ),
                                initialValue: currentArea,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText:
                                      tr('Area / City', 'المنطقة / المدينة'),
                                  filled: true,
                                  fillColor: AqariColors.surfaceContainerLowest,
                                  isDense: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                items: areas
                                    .map(
                                      (a) => DropdownMenuItem(
                                        value: a,
                                        child: Text(
                                          AqariDatasetLocations.localizedCity(a),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v == null) return;
                                  setState(() {
                                    _selectedArea = v;
                                    _selectedCompound =
                                        _compoundOptionsFor(_selectedArea).first;
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // 3. Compound & Plan Type directly below Governorate & Area/City
                    Row(
                      children: [
                        Expanded(
                          child: Builder(
                            builder: (_) {
                              final compOptions =
                                  _compoundOptionsFor(_selectedArea);
                              final activeComp =
                                  compOptions.contains(_selectedCompound)
                                      ? _selectedCompound
                                      : compOptions.first;
                              return DropdownButtonFormField<String>(
                                key: ValueKey('comp-$_selectedArea-$activeComp'),
                                initialValue: activeComp,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: tr('Compound', 'الكمبوند'),
                                  filled: true,
                                  fillColor: AqariColors.surfaceContainerLowest,
                                  isDense: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                items: compOptions
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(
                                          c,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _selectedCompound = v);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedPlanType,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: tr('Plan Type', 'خطة السداد'),
                              filled: true,
                              fillColor: AqariColors.surfaceContainerLowest,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'Ready',
                                child: Text(tr('Ready', 'جاهز')),
                              ),
                              DropdownMenuItem(
                                value: 'Off-Plan',
                                child: Text(tr('Off-Plan', 'تحت الإنشاء')),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedPlanType = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // 4. Area, Dynamic Beds & Baths
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _sqmCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {
                              _serverValidationError = null;
                            }),
                            decoration: InputDecoration(
                              labelText: tr('Area (m²)', 'المساحة (م²)'),
                              filled: true,
                              fillColor: AqariColors.surfaceContainerLowest,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: validation.areaError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: validation.areaError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _bedsCtrl,
                            enabled: !_isStudio,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {
                              _serverValidationError = null;
                            }),
                            decoration: InputDecoration(
                              labelText: _isStudio
                                  ? tr('Beds (0)', 'الغرف (0)')
                                  : tr(
                                      'Beds (max ${validation.maxBedrooms})',
                                      'الغرف (حد ${validation.maxBedrooms})',
                                    ),
                              filled: true,
                              fillColor: _isStudio
                                  ? AqariColors.surfaceContainer
                                  : AqariColors.surfaceContainerLowest,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: validation.bedsError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: validation.bedsError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _bathsCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {
                              _serverValidationError = null;
                            }),
                            decoration: InputDecoration(
                              labelText: tr(
                                'Baths (max ${validation.maxBathrooms})',
                                'الحمامات (حد ${validation.maxBathrooms})',
                              ),
                              filled: true,
                              fillColor: AqariColors.surfaceContainerLowest,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: validation.bathsError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: validation.bathsError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedFinishing,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: tr('Finishing Standard', 'مستوى التشطيب'),
                        filled: true,
                        fillColor: AqariColors.surfaceContainerLowest,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'Ultra Super Lux',
                          child: Text(tr('Ultra Super Lux', 'ألترا سوبر لوكس')),
                        ),
                        DropdownMenuItem(
                          value: 'Super Lux',
                          child: Text(tr('Super Lux', 'سوبر لوكس')),
                        ),
                        DropdownMenuItem(
                          value: 'Semi-Finished',
                          child: Text(tr('Semi-Finished', 'نصف تشطيب')),
                        ),
                        DropdownMenuItem(
                          value: 'Core & Shell',
                          child: Text(tr('Core & Shell', 'على الطوب')),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedFinishing = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _dpEgpCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: _onDpEgpChanged,
                            decoration: InputDecoration(
                              labelText:
                                  tr('Down Payment (EGP)', 'المقدم (ج.م)'),
                              errorText: _dpEgpError,
                              filled: true,
                              fillColor: AqariColors.surfaceContainerLowest,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: _dpEgpError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: _dpEgpError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _dpPctCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: _onDpPctChanged,
                            decoration: InputDecoration(
                              labelText:
                                  tr('Down Payment %', 'نسبة المقدم %'),
                              errorText: _dpPctError,
                              filled: true,
                              fillColor: AqariColors.surfaceContainerLowest,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: _dpPctError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: _dpPctError != null
                                    ? const BorderSide(
                                        color: AqariColors.error,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              tr(
                                'Studio Unit (0 Bedrooms)',
                                'وحدة استوديو (0 غرف)',
                              ),
                              style: AqariTypography.bodySm,
                            ),
                          ),
                          Switch.adaptive(
                            value: _isStudio,
                            activeTrackColor: AqariColors.primaryContainer,
                            onChanged: (v) {
                              setState(() {
                                if (v) {
                                  if (_bedsCtrl.text.trim().isNotEmpty &&
                                      _bedsCtrl.text.trim() != '0') {
                                    _bedsBeforeStudio = _bedsCtrl.text.trim();
                                  }
                                  _isStudio = true;
                                  _bedsCtrl.text = '0';
                                } else {
                                  _isStudio = false;
                                  _bedsCtrl.text = _bedsBeforeStudio;
                                }
                                _serverValidationError = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    if (errorBanner != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AqariColors.errorContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 16,
                              color: AqariColors.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                errorBanner,
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onErrorContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primaryContainer,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              AqariColors.surfaceContainerHighest,
                          disabledForegroundColor: AqariColors.onSurfaceVariant,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed:
                            (_isPredicting || !validation.isValid)
                                ? null
                                : _runPrediction,
                        icon: _isPredicting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.auto_awesome,
                                size: 17,
                                color: AqariColors.secondaryFixed,
                              ),
                        label: Text(
                          _isPredicting
                              ? tr(
                                  'Running ML Model (best_model.pkl)...',
                                  'جاري تشغيل نموذج التوقع...',
                                )
                              : tr(
                                  'Calculate AI Price Estimate',
                                  'احسب السعر التقديري بالذكاء الاصطناعي',
                                ),
                          style: AqariTypography.labelMd.copyWith(
                            color: (!validation.isValid)
                                ? AqariColors.onSurfaceVariant
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (_predictionRequested) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.emeraldBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AqariColors.emeraldText.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              _compareWithExisting
                                  ? tr(
                                      'Estimated Market Benchmark Ready',
                                      'التقدير الاسترشادي بالذكاء الاصطناعي جاهز',
                                    )
                                  : tr(
                                      'Standalone AI Valuation Ready',
                                      'التقدير المباشر بالـ AI جاهز',
                                    ),
                              textAlign: TextAlign.center,
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.emeraldText,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${_formatEgp(_computeEstimatedEgp())} ${tr('EGP', 'ج.م')}',
                              textAlign: TextAlign.center,
                              style: AqariTypography.headlineMd.copyWith(
                                color: AqariColors.emeraldText,
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _compareWithExisting
                                  ? tr(
                                      '${_localizedCommittedType()} • $_committedSqm m² • $_committedBeds Beds • $_committedFinishing in ${_localizedCommittedArea()} (compared below)',
                                      '${_localizedCommittedType()} • $_committedSqm م² • $_committedBeds غرف • $_committedFinishing في ${_localizedCommittedArea()} (مقارنةً بالعقار أدناه)',
                                    )
                                  : tr(
                                      '${_localizedCommittedType()} • $_committedSqm m² • $_committedBeds Beds • $_committedFinishing in ${_localizedCommittedArea()}',
                                      '${_localizedCommittedType()} • $_committedSqm م² • $_committedBeds غرف • $_committedFinishing في ${_localizedCommittedArea()}',
                                    ),
                              textAlign: TextAlign.center,
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.emeraldText,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.analytics_outlined,
                      size: 18,
                      color: AqariColors.secondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tr('INDICATIVE MARKET VALUATION MODEL', 'نموذج التقييم الاسترشادي للسوق'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
                    'AQARI analyzes verified Egyptian real-estate characteristics, recent district transactions, and property attributes to estimate an indicative market value.',
                    'تحلل عقاري خصائص العقارات المصرية الموثقة ومعاملات الأحياء الحديثة ومواصفات الوحدة لتقدير قيمة سوقية استرشادية.',
                  ),
                  style: AqariTypography.bodySm,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Property Summary Card (only when comparing vs existing property)
          if (_compareWithExisting) ...[
          Container(
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AqariColors.primaryContainer.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 176,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AqariPropertyImage(
                        unit: AqariAppState.instance.selectedUnit,
                        unitId: _committedArea.hashCode,
                        unitType: _committedType,
                        title: '$_committedType $_committedArea',
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              AqariColors.primary.withValues(alpha: 0.78),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.primaryContainer
                                .withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.villa,
                                size: 14,
                                color: AqariColors.secondaryFixed,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                tr('Palm Sanctuary Villa', 'فيلا ملاذ النخيل'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        left: 12,
                        right: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('The Palm Sanctuary Signature Villa', 'فيلا ملاذ النخيل المميزة'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 14,
                                  color: AqariColors.surfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    tr('Mivida, Golden Square, New Cairo', 'ميفيدا، المربع الذهبي، القاهرة الجديدة'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AqariColors.surfaceVariant,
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
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _specChip(Icons.home_outlined, tr('Standalone Villa', 'فيلا مستقلة')),
                          _specChip(Icons.square_foot, tr('620 m² BUA', '620 م² مساحة مبنية')),
                          _specChip(Icons.bed_outlined, tr('5 Beds', '5 غرف')),
                          _specChip(Icons.bathtub_outlined, tr('6 Baths', '6 حمامات')),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              tr('Owner Asking Price', 'السعر المطلوب من المالك'),
                              style: AqariTypography.bodySm,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              tr('34,500,000 EGP', '34,500,000 ج.م'),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primary,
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
          const SizedBox(height: 16),
          ],

          // Prominent AI Estimated Market Price Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AqariColors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AqariColors.secondaryFixed
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.query_stats,
                              size: 17,
                              color: AqariColors.secondaryFixed,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              tr('ESTIMATED MARKET BENCHMARK', 'المؤشر الاسترشادي لقيمة السوق'),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AqariColors.secondaryFixed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            AqariColors.onPrimaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tr('High Confidence', 'ثقة عالية'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AqariColors.surfaceBright,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        _formatEgp(_computeEstimatedEgp()),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AqariColors.surfaceBright,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tr('EGP', 'ج.م'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AqariColors.secondaryFixed,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _latestResult != null
                      ? (_latestResult!.fromMlServer
                          ? tr(
                              'Live ML Inference: best_model.pkl (RandomForest • Bayut Egypt)',
                              'نتيجة مباشرة من نموذج التعلم الآلي best_model.pkl',
                            )
                          : _latestResult!.modelVersion)
                      : tr(
                          'Model Ready: best_model.pkl • Press Predict to run ML pipeline',
                          'نموذج التوقع جاهز • اضغط توقع لتشغيل التقدير الآلي',
                        ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AqariColors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceTint.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _darkSpecTag(Icons.home_work_outlined, _localizedCommittedType()),
                      _darkSpecTag(
                        Icons.location_on_outlined,
                        '${_localizedCommittedArea()} • $_committedCompound',
                      ),
                      _darkSpecTag(Icons.square_foot, '$_committedSqm ${tr('m²', 'م²')}'),
                      _darkSpecTag(Icons.bed_outlined, '$_committedBeds ${tr('Beds', 'غرف')}'),
                      _darkSpecTag(Icons.bathtub_outlined, '$_committedBaths ${tr('Baths', 'حمامات')}'),
                      _darkSpecTag(
                        Icons.payments_outlined,
                        _committedPlanType == 'Off-Plan'
                            ? tr('Off-Plan', 'تحت الإنشاء')
                            : tr('Ready', 'جاهز'),
                      ),
                    ],
                  ),
                ),
                if (_hasPendingSpecChanges) ...[
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'Specs updated above — press Predict to recalculate price.',
                      'تم تغيير المواصفات بالأعلى — اضغط توقع لإعادة حساب السعر.',
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AqariColors.secondaryFixed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // Range Bar Gauge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        tr('Conservative', 'تقدير متحفظ'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AqariColors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        tr('Indicated Value', 'القيمة الاسترشادية'),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AqariColors.secondaryFixed,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        tr('High Bound', 'الحد الأعلى'),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AqariColors.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 16,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceTint.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: 0.65,
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryFixed
                                .withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryFixed,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AqariColors.primaryContainer,
                            width: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${(_computeLowEgp() / 1e6).toStringAsFixed(2)}M ${tr('EGP', 'ج.م')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AqariColors.surfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${(_computeEstimatedEgp() / 1e6).toStringAsFixed(2)}M ${tr('EGP', 'ج.م')}',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AqariColors.secondaryFixed,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${(_computeHighEgp() / 1e6).toStringAsFixed(2)}M ${tr('EGP', 'ج.م')}',
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AqariColors.surfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Unit Metrics Row
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceTint.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('AI Estimated Rate', 'السعر التقديري للمتر'),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AqariColors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_formatEgp(_computeRatePerSqm())} ${tr('EGP/m²', 'ج.م/م²')}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AqariColors.surfaceBright,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceTint.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('Listed Asking Rate', 'سعر المتر المطلوب'),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AqariColors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_formatEgp(AqariAppState.instance.selectedUnit.pricePerSqm.round())} ${tr('EGP/m²', 'ج.م/م²')}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AqariColors.surfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Valuation Comparison Card (only when comparing vs existing property)
          if (_compareWithExisting) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        tr('Valuation Comparison', 'مقارنة التقييم'),
                        style: AqariTypography.headlineSm,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      tr('DELTA VARIANCE', 'فارق القيمة'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr("Owner's Asking", 'السعر المطلوب'), style: AqariTypography.labelSm),
                            const SizedBox(height: 2),
                            Text(
                              '${AqariAppState.instance.selectedUnit.listedPriceMillions.toStringAsFixed(2)} ${tr('M', 'مليون')}',
                              style: AqariTypography.headlineSm,
                            ),
                            Text(
                              '${AqariAppState.instance.selectedUnit.formattedPriceEgp} ${tr('EGP', 'ج.م')}',
                              style: AqariTypography.labelSm,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer
                              .withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('AI Estimated', 'تقدير الذكاء الاصطناعي'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${(_computeEstimatedEgp() / 1000000).toStringAsFixed(2)} ${tr('M', 'مليون')}',
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.onSecondaryContainer,
                              ),
                            ),
                            Text(
                              '${_formatEgp(_computeEstimatedEgp())} ${tr('EGP', 'ج.م')}',
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 13,
                              backgroundColor: AqariColors.secondaryFixed,
                              child: Icon(
                                Icons.trending_down,
                                size: 15,
                                color: AqariColors.onSecondaryFixed,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Listing Position', 'موقع السعر بالسوق'),
                                    style: AqariTypography.labelMd,
                                  ),
                                  Text(
                                    tr('Asking is below indicated model', 'السعر المطلوب أقل من تقدير النموذج'),
                                    style: AqariTypography.bodySm,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Builder(
                            builder: (_) {
                              final listed = AqariAppState.instance.selectedUnit.listedPrice.round();
                              final aiEst = _computeEstimatedEgp();
                              final diff = listed - aiEst;
                              final pct = aiEst > 0 ? (diff / aiEst) * 100.0 : 0.0;
                              final sign = diff >= 0 ? '+' : '';
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$sign${pct.toStringAsFixed(1)}%',
                                    style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.onSecondaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '$sign${_formatEgp(diff)} ${tr('EGP', 'ج.م')}',
                                    style: AqariTypography.labelSm,
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.balance,
                            size: 16,
                            color: AqariColors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tr('ANALYTICAL ASSESSMENT', 'التقييم التحليلي'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tr(
                          "The owner's asking price is currently 4.7% below the indicative AI market benchmark. In typical market conditions, this may indicate competitive pricing or high negotiation efficiency.",
                          'السعر المطلوب من المالك أقل حاليًا بنسبة 4.7% من المؤشر الاسترشادي للذكاء الاصطناعي، مما قد يشير في ظروف السوق المعتادة إلى تسعير تنافسي أو مرونة عالية في التفاوض.',
                        ),
                        style: AqariTypography.bodySm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ],

          // How AQARI Estimates Prices
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
            ),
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
                            tr('How AQARI Estimates Prices', 'كيف تقدر عقاري الأسعار'),
                            style: AqariTypography.headlineSm,
                          ),
                          Text(
                            tr('Primary algorithmic weighting signals', 'إشارات الترجيح الخوارزمية الأساسية'),
                            style: AqariTypography.bodySm,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.model_training, color: AqariColors.secondary),
                  ],
                ),
                const SizedBox(height: 12),
                _factorRow(
                  Icons.location_searching,
                  tr('Location & District Comps', 'الموقع ومقارنات الحي'),
                  tr('38% Weight', 'الوزن 38%'),
                  tr(
                    'Historical deeds within Mivida & Golden Square New Cairo over the last 180 days.',
                    'العقود التاريخية المسجلة في ميفيدا والمربع الذهبي بالقاهرة الجديدة خلال آخر 180 يومًا.',
                  ),
                ),
                const SizedBox(height: 8),
                _factorRow(
                  Icons.architecture,
                  tr('Typology & Built Area (m²)', 'النوع والمساحة المبنية (م²)'),
                  tr('26% Weight', 'الوزن 26%'),
                  tr(
                    '620 m² gross built area efficiency, private pool footprint, and standalone privacy premium.',
                    'كفاءة المساحة المبنية البالغة 620 م²، ومساحة المسبح الخاص، وميزة الخصوصية للفيلا المستقلة.',
                  ),
                ),
                const SizedBox(height: 8),
                _factorRow(
                  Icons.bed,
                  tr('Room Allocation & Layout', 'توزيع الغرف والتصميم'),
                  tr('19% Weight', 'الوزن 19%'),
                  tr(
                    '5 en-suite master suites, 6 bathrooms, dedicated maid quarters, and subterranean garage.',
                    '5 أجنحة رئيسية بحمام خاص، و6 حمامات، وغرفة مخصصة للعمالة المنزلية، وجراج سفلي.',
                  ),
                ),
                const SizedBox(height: 8),
                _factorRow(
                  Icons.workspace_premium,
                  tr('Finishing Grade & Community', 'مستوى التشطيب والمجتمع'),
                  tr('17% Weight', 'الوزن 17%'),
                  tr(
                    'Turnkey architectural finishes, Emaar master developer maintenance standards, and private club access.',
                    'تشطيبات معمارية متكاملة، ومعايير صيانة المطور الرئيسي إعمار، وعضوية النادي الخاص.',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  tr(
                    'Note: Factors considered depend strictly on verified attributes available in the active dataset. Not all variables are deployed in every valuation.',
                    'ملاحظة: تعتمد العوامل المحتسبة بدقة على الخصائص الموثقة المتوفرة في قاعدة البيانات النشطة، ولا تُطبق جميع المتغيرات في كل تقييم.',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Advisory Notice
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerHigh.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: AqariColors.secondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tr('ADVISORY NOTICE', 'تنبيه استرشادي'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
                    'This is an AI-generated indicative estimate, not an official property valuation or a guaranteed selling price. Realized market transactions depend on mutual negotiations, condition inspections, and formal legal deed appraisals.',
                    'هذا تقدير استرشادي مولد بالذكاء الاصطناعي وليس تقييمًا عقاريًا رسميًا أو سعر بيع مضمونًا. تعتمد الصفقات الفعلية على التفاوض المباشر والفحص الميداني والتقييم القانوني الرسمي.',
                  ),
                  style: AqariTypography.bodySm,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // CTAs
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, size: 20),
              label: Text(
                tr('Return to Property Details', 'العودة إلى تفاصيل العقار'),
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
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.propertyComparison),
                    icon: const Icon(
                      Icons.compare_arrows,
                      size: 18,
                      color: AqariColors.secondary,
                    ),
                    label: Text(
                      tr('Compare Property', 'مقارنة العقار'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AqariColors.surfaceContainerLowest,
                      foregroundColor: AqariColors.onSurface,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.searchResults),
                    icon: const Icon(
                      Icons.explore,
                      size: 18,
                      color: AqariColors.secondary,
                    ),
                    label: Text(
                      tr('Similar in Mivida', 'مشابه في ميفيدا'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AqariColors.surfaceContainerLowest,
                      foregroundColor: AqariColors.onSurface,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _darkSpecTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AqariColors.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AqariColors.secondaryFixed),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AqariColors.surfaceBright,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _specChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AqariColors.onSurfaceVariant),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AqariTypography.labelMd,
            ),
          ),
        ],
      ),
    );
  }

  Widget _factorRow(
    IconData icon,
    String title,
    String weight,
    String description,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AqariColors.secondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(title, style: AqariTypography.labelLg),
                    ),
                    Text(
                      weight,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(description, style: AqariTypography.bodySm),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
