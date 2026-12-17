import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class ManagePropertyScreen extends StatefulWidget {
  const ManagePropertyScreen({super.key});

  @override
  State<ManagePropertyScreen> createState() => _ManagePropertyScreenState();
}

class _ManagePropertyScreenState extends State<ManagePropertyScreen> {
  bool _showSyncBanner = true;
  bool _saving = false;
  bool _editedDetails = false;
  late AqariUnit _unit;
  late String _title;
  late String _titleAr;
  late double _areaSqm;
  late int _bedrooms;
  late int _bathrooms;
  late double _listedPrice;
  late String _finishing;
  late bool _isAvailable;

  @override
  void initState() {
    super.initState();
    _unit = AqariAppState.instance.selectedUnit;
    _title = _unit.title;
    _titleAr = _unit.titleAr;
    _areaSqm = _unit.areaSqm;
    _bedrooms = _unit.bedrooms;
    _bathrooms = _unit.bathrooms;
    _listedPrice = _unit.listedPrice;
    _finishing = _unit.finishing.isNotEmpty ? _unit.finishing : 'Ultra Super Lux';
    _isAvailable = _unit.status == 'published' || _unit.status == 'available';
  }

  String _fmtNum(double v) {
    final s = v.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final fromRight = s.length - i;
      if (i > 0 && fromRight % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  void _toast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor:
              isError ? AqariColors.error : AqariColors.primaryContainer,
          behavior: SnackBarBehavior.floating,
          content: Text(
            msg,
            style: AqariTypography.bodySm.copyWith(color: Colors.white),
          ),
        ),
      );
  }

  Future<void> _openEditBasicDialog() async {
    final isAr = AqariAppState.instance.isArabic;
    var titleText = isAr ? _titleAr : _title;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AqariColors.surfaceContainerLowest,
        title: Text(tr('Edit Basic Info', 'تعديل المعلومات الأساسية')),
        content: TextFormField(
          initialValue: titleText,
          onChanged: (v) => titleText = v,
          decoration: InputDecoration(
            labelText: tr('Listing Title', 'عنوان الإعلان'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AqariColors.primaryContainer,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Apply', 'تطبيق')),
          ),
        ],
      ),
    );
    if (saved == true && titleText.trim().isNotEmpty && mounted) {
      setState(() {
        if (isAr) {
          _titleAr = titleText.trim();
        } else {
          _title = titleText.trim();
        }
        _editedDetails = true;
      });
    }
  }

  Future<void> _openEditSpecsDialog() async {
    var areaText = _areaSqm.round().toString();
    var bedsText = _bedrooms.toString();
    var bathsText = _bathrooms.toString();
    String finishing = _finishing;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final areaErr = AqariNumericValidator.validateNumberText(
            areaText,
            min: 20,
            max: 5000,
          );
          final bedsErr = AqariNumericValidator.validateNumberText(
            bedsText,
            allowDecimal: false,
            min: 0,
            max: 20,
          );
          final bathsErr = AqariNumericValidator.validateNumberText(
            bathsText,
            allowDecimal: false,
            min: 0,
            max: 20,
          );
          final canApply = areaErr == null && bedsErr == null && bathsErr == null;
          return AlertDialog(
            backgroundColor: AqariColors.surfaceContainerLowest,
            title: Text(tr('Edit Specifications', 'تعديل المواصفات والمساحة')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: areaText,
                    onChanged: (v) => setModalState(() => areaText = v),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: tr('Area (m²)', 'المساحة (م²)'),
                      errorText: areaErr,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: bedsText,
                    onChanged: (v) => setModalState(() => bedsText = v),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: tr('Bedrooms', 'عدد الغرف'),
                      errorText: bedsErr,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: bathsText,
                    onChanged: (v) => setModalState(() => bathsText = v),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: tr('Bathrooms', 'عدد الحمامات'),
                      errorText: bathsErr,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: const [
                      'Ultra Super Lux',
                      'Super Lux',
                      'Fully Finished',
                      'Semi Finished',
                      'Core & Shell',
                    ].contains(finishing)
                        ? finishing
                        : 'Ultra Super Lux',
                    decoration: InputDecoration(
                      labelText: tr('Finishing', 'التشطيب'),
                    ),
                    items: const [
                      'Ultra Super Lux',
                      'Super Lux',
                      'Fully Finished',
                      'Semi Finished',
                      'Core & Shell',
                    ]
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => finishing = v);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr('Cancel', 'إلغاء')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: Colors.white,
                ),
                onPressed: canApply ? () => Navigator.pop(ctx, true) : null,
                child: Text(tr('Apply', 'تطبيق')),
              ),
            ],
          );
        },
      ),
    );
    if (saved == true && mounted) {
      final a = AqariNumericValidator.parseStrictDouble(areaText);
      final b = AqariNumericValidator.parseStrictInt(bedsText);
      final ba = AqariNumericValidator.parseStrictInt(bathsText);
      setState(() {
        if (a != null && a >= 20) _areaSqm = a;
        if (b != null && b >= 0) _bedrooms = b;
        if (ba != null && ba >= 0) _bathrooms = ba;
        _finishing = finishing;
        _editedDetails = true;
      });
    }
  }

  Future<void> _openEditPriceDialog() async {
    var priceText = _listedPrice.round().toString();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final priceErr = AqariNumericValidator.validateNumberText(
            priceText,
            min: 1,
          );
          return AlertDialog(
            backgroundColor: AqariColors.surfaceContainerLowest,
            title: Text(tr('Edit Asking Price', 'تعديل السعر المطلوب')),
            content: TextFormField(
              initialValue: priceText,
              onChanged: (v) => setModalState(() => priceText = v),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tr('Asking Price (EGP)', 'السعر المطلوب (ج.م)'),
                errorText: priceErr,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr('Cancel', 'إلغاء')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: Colors.white,
                ),
                onPressed:
                    priceErr == null ? () => Navigator.pop(ctx, true) : null,
                child: Text(tr('Apply', 'تطبيق')),
              ),
            ],
          );
        },
      ),
    );
    if (saved == true && mounted) {
      final p = AqariNumericValidator.parseStrictDouble(priceText);
      if (p != null && p > 0) {
        setState(() {
          _listedPrice = p;
          _editedDetails = true;
        });
      }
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
          icon: const Icon(Icons.arrow_back, size: 22),
          color: AqariColors.onSurface,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Text(
          tr('Manage Property', 'إدارة العقار'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.onSurface,
          ),
        ),
        actions: [
          AqariProfileAvatar(radius: 15),
          IconButton(
            onPressed: () => _toast(
              tr('More listing options opened.', 'تم فتح خيارات الإعلان الإضافية.'),
            ),
            icon: const Icon(Icons.more_vert, color: AqariColors.onSurface),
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
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AqariColors.emeraldText,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${tr('Listing ID: #AQR-', 'رقم الإعلان: #')}${AqariAppState.instance.selectedUnit.unitId}',
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (_showSyncBanner) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AqariColors.secondaryContainer.withValues(
                          alpha: 0.45,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.cloud_sync_outlined,
                            color: AqariColors.secondary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr('Draft Sync Active', 'مزامنة المسودة مفعّلة'),
                                  style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.onSecondaryContainer,
                                  ),
                                ),
                                Text(
                                  tr(
                                    'Recent modifications are cached safely on this device.',
                                    'تم حفظ التعديلات الأخيرة بأمان على هذا الجهاز.',
                                  ),
                                  style: AqariTypography.bodySm.copyWith(
                                    color: AqariColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () =>
                                setState(() => _showSyncBanner = false),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Property Hero Overview Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(
                            children: [
                              AqariPropertyImage(
                                unit: AqariAppState.instance.selectedUnit,
                                width: double.infinity,
                                height: 175,
                                fit: BoxFit.cover,
                              ),
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        AqariColors.primary.withValues(
                                          alpha: 0.78,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 10,
                                left: 10,
                                right: 10,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AqariColors
                                            .surfaceContainerLowest
                                            .withValues(alpha: 0.92),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '● ${_isAvailable ? tr("Active / Published", "نشط / منشور") : tr("Paused", "متوقف مؤقتاً")}',
                                        style: AqariTypography.labelSm.copyWith(
                                          color: _isAvailable
                                              ? AqariColors.emeraldText
                                              : AqariColors.outline,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AqariColors.primaryContainer
                                            .withValues(alpha: 0.85),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '${AqariAppState.instance.isArabic ? AqariUnit.unitTypeAr(_unit.unitType) : _unit.unitType} • ${_unit.purpose}',
                                        style: AqariTypography.labelSm.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                left: 12,
                                right: 12,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _unit.locationLabel,
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.secondaryFixed,
                                      ),
                                    ),
                                    Text(
                                      AqariAppState.instance.isArabic
                                          ? _titleAr
                                          : _title,
                                      style: AqariTypography.headlineSm
                                          .copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr('Asking Price', 'السعر المطلوب'),
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${_fmtNum(_listedPrice)} ${tr('EGP', 'ج.م')}',
                              style: AqariTypography.headlineMd.copyWith(
                                color: AqariColors.primaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _SpecBadge(label: '${_areaSqm.round()} ${tr('m²', 'م²')}'),
                              const SizedBox(width: 8),
                              _SpecBadge(label: '$_bedrooms ${tr('Bedrooms', 'غرف نوم')}'),
                              const SizedBox(width: 8),
                              _SpecBadge(label: '$_bathrooms ${tr('Bathrooms', 'حمامات')}'),
                              const SizedBox(width: 8),
                              _SpecBadge(label: _finishing),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quick Action Matrix (4 items)
                  Row(
                    children: [
                      _QuickActionIconBtn(
                        icon: Icons.edit_note,
                        label: tr('Details', 'التفاصيل'),
                        onTap: () {
                          AqariAppState.instance.ownerDraft.loadFromUnit(_unit);
                          Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.addPropertyBasicInfo);
                        },
                      ),
                      const SizedBox(width: 8),
                      _QuickActionIconBtn(
                        icon: Icons.add_a_photo_outlined,
                        label: tr('Photos', 'الصور'),
                        onTap: () {
                          AqariAppState.instance.ownerDraft.loadFromUnit(_unit);
                          Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.propertyPhotosMedia);
                        },
                      ),
                      const SizedBox(width: 8),
                      _QuickActionIconBtn(
                        icon: Icons.payments_outlined,
                        label: tr('Price', 'السعر'),
                        onTap: _openEditPriceDialog,
                      ),
                      const SizedBox(width: 8),
                      _QuickActionIconBtn(
                        icon: Icons.visibility_outlined,
                        label: tr('Preview', 'معاينة'),
                        gold: true,
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.propertyDetails),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Listing Availability Switch
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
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
                                  Icons.toggle_on_outlined,
                                  color: AqariColors.secondary,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  tr('Listing Availability', 'توافر الإعلان'),
                                  style: AqariTypography.labelLg.copyWith(
                                    color: AqariColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            Switch(
                              value: _isAvailable,
                              activeThumbColor: AqariColors.primaryContainer,
                              onChanged: (v) {
                                setState(() => _isAvailable = v);
                                _toast(
                                  tr(
                                    'Listing configurations updated.',
                                    'تم تحديث إعدادات الإعلان.',
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        Text(
                          tr(
                            'Control whether this property is actively visible to buyers and accepting verified inquiries.',
                            'تحكم في ظهور هذا العقار للمشترين واستقبال الاستفسارات الموثقة.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                size: 16,
                                color: AqariColors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  tr(
                                    'Availability toggle does not revoke legal ownership or verified deed status.',
                                    'تبديل حالة التوافر لا يلغي الملكية القانونية أو حالة العقد الموثق.',
                                  ),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSurfaceVariant,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 1: Basic Info
                  _ManageSectionCard(
                    icon: Icons.apartment,
                    title: tr('Basic Information', 'المعلومات الأساسية'),
                    actionLabel: tr('Edit', 'تعديل'),
                    onAction: _openEditBasicDialog,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _KvLine(
                          k: tr('Listing Title', 'عنوان الإعلان'),
                          v: AqariAppState.instance.isArabic ? _titleAr : _title,
                        ),
                        _KvLine(
                          k: tr('Type & Usage', 'النوع والاستخدام'),
                          v: '${AqariAppState.instance.isArabic ? AqariUnit.unitTypeAr(_unit.unitType) : _unit.unitType} • ${_unit.purpose}',
                        ),
                        _KvLine(
                          k: tr('District / Project', 'الحي / المشروع'),
                          v: _unit.district.isNotEmpty
                              ? _unit.district
                              : _unit.locationLabel,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 2: Location Details
                  _ManageSectionCard(
                    icon: Icons.near_me_outlined,
                    title: tr('Location Details', 'تفاصيل الموقع'),
                    actionLabel: tr('Edit', 'تعديل'),
                    onAction: () {
                      AqariAppState.instance.ownerDraft.loadFromUnit(_unit);
                      Navigator.of(context)
                          .pushNamed(AqariRouteNames.propertyLocation);
                    },
                    child: Column(
                      children: [
                        _KvLine(
                          k: tr('Governorate', 'المحافظة'),
                          v: _unit.governorate,
                        ),
                        _KvLine(
                          k: tr('City & District', 'المدينة والمنطقة'),
                          v: _unit.locationLabel,
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Opacity(
                                opacity: 0.45,
                                child: AqariPropertyImage(
                                  unit: AqariAppState.instance.selectedUnit,
                                  width: double.infinity,
                                  height: 90,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AqariColors.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 16,
                                      color: AqariColors.secondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      tr(
                                        'Verified Geolocation',
                                        'موقع جغرافي موثق',
                                      ),
                                      style: AqariTypography.labelMd.copyWith(
                                        color: AqariColors.primaryContainer,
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
                  const SizedBox(height: 14),

                  // Section 3: Specifications & Amenities
                  _ManageSectionCard(
                    icon: Icons.tune,
                    title: tr('Specifications', 'المواصفات'),
                    actionLabel: tr('Edit', 'تعديل'),
                    onAction: _openEditSpecsDialog,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 2.35,
                          children: [
                            _SpecTileBox(
                              label: tr('Built-up Area', 'مساحة المباني'),
                              val: '${_areaSqm.round()} ${tr('m²', 'م²')}',
                            ),
                            _SpecTileBox(
                              label: tr('Finishing Status', 'حالة التشطيب'),
                              val: _finishing,
                            ),
                            _SpecTileBox(
                              label: tr('Bedrooms / Baths', 'الغرف / الحمامات'),
                              val: '$_bedrooms ${tr('Beds', 'غرف')} / $_bathrooms ${tr('Baths', 'حمامات')}',
                            ),
                            _SpecTileBox(
                              label: tr('Handover Status', 'حالة التسليم'),
                              val: _unit.handoverLabel.isNotEmpty
                                  ? _unit.handoverLabel
                                  : tr('Ready to Move', 'جاهز للاستلام'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tr('Selected Amenities', 'المرافق المختارة'),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _AmenityChip(tr('Private Garden', 'حديقة خاصة')),
                            _AmenityChip(tr('Lake View', 'إطلالة على البحيرة')),
                            _AmenityChip(tr('2 Covered Parking', 'موقفان مغطيان للسيارات')),
                            _AmenityChip(tr('24/7 Security', 'أمن وحراسة 24/7')),
                            _AmenityChip(tr('Smart Automation', 'أنظمة ذكية')),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 4: Media & Gallery
                  _ManageSectionCard(
                    icon: Icons.photo_library_outlined,
                    title: tr(
                      'Media & Gallery (4 High-Res Photos)',
                      'الوسائط والمعرض (4 صور عالية الدقة)',
                    ),
                    actionLabel: tr('Manage', 'إدارة'),
                    onAction: () => _toast(
                      tr(
                        'Managing 4 property photos...',
                        'جارٍ إدارة 4 صور للعقار...',
                      ),
                    ),
                    child: Row(
                      children: List.generate(4, (i) {
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i < 3 ? 8 : 0),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    AqariPropertyImage(
                                      unit: i == 0
                                          ? AqariAppState.instance.selectedUnit
                                          : null,
                                      unitId: AqariAppState
                                              .instance.selectedUnit.unitId +
                                          i,
                                      unitType: i.isOdd
                                          ? 'interior'
                                          : AqariAppState.instance.selectedUnit
                                              .unitType,
                                      title:
                                          '${AqariAppState.instance.selectedUnit.title} $i',
                                      imageUrl: i <
                                              AqariAppState
                                                  .instance
                                                  .selectedUnit
                                                  .galleryUrls
                                                  .length
                                          ? AqariAppState.instance.selectedUnit
                                              .galleryUrls[i]
                                          : null,
                                      fit: BoxFit.cover,
                                    ),
                                    if (i == 0)
                                      Positioned(
                                        bottom: 4,
                                        left: 4,
                                        right: 4,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 2,
                                          ),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AqariColors.primaryContainer
                                                .withValues(alpha: 0.9),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            tr('Cover', 'رئيسية'),
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Section 5: Price & Payment
                  _ManageSectionCard(
                    icon: Icons.account_balance_wallet_outlined,
                    title: tr('Price & Payment', 'السعر وطرق الدفع'),
                    actionLabel: tr('Edit', 'تعديل'),
                    onAction: _openEditPriceDialog,
                    child: Column(
                      children: [
                        _KvLine(
                          k: tr('Base Price', 'السعر الأساسي'),
                          v: '${_fmtNum(_listedPrice)} ${tr('EGP', 'ج.م')}',
                        ),
                        _KvLine(
                          k: tr('Payment Mode', 'طريقة الدفع'),
                          v: _unit.monthlyInstallment > 0
                              ? tr('Installments Plan', 'نظام التقسيط')
                              : tr('Cash Only', 'كاش فقط'),
                        ),
                        if (_unit.downPayment > 0)
                          _KvLine(
                            k: tr('Down Payment', 'المقدم'),
                            v: '${_fmtNum(_unit.downPayment)} ${tr('EGP', 'ج.م')}',
                          ),
                        if (_unit.monthlyInstallment > 0)
                          _KvLine(
                            k: tr('Installment Plan', 'خطة التقسيط'),
                            v: '${_fmtNum(_unit.monthlyInstallment)} ${tr('EGP/mo', 'ج.م/شهر')} (${_unit.durationMonths} ${tr('mos', 'شهر')})',
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Cancel / Save Changes Footer
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            color: AqariColors.surface.withValues(alpha: 0.96),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        tr('Cancel', 'إلغاء'),
                        style: AqariTypography.labelLg.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primaryContainer,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _saving
                            ? null
                            : () async {
                                setState(() => _saving = true);
                                try {
                                  final targetStatus = _editedDetails
                                      ? 'pending'
                                      : (_isAvailable ? 'published' : 'draft');
                                  final updated = await AqariSupabaseService
                                      .instance
                                      .updateOwnerUnitDetails(
                                    unit: _unit,
                                    areaSqm: _areaSqm,
                                    bedrooms: _bedrooms,
                                    bathrooms: _bathrooms,
                                    listedPrice: _listedPrice,
                                    finishing: _finishing,
                                    title: _title,
                                    titleAr: _titleAr,
                                    status: targetStatus,
                                  );
                                  if (!mounted) return;
                                  setState(() {
                                    _unit = updated;
                                    _saving = false;
                                    _editedDetails = false;
                                  });
                                  _toast(
                                    targetStatus == 'pending'
                                        ? tr(
                                            'Saved to Supabase and sent for Admin review.',
                                            'تم الحفظ في قاعدة البيانات وإرسال التعديل لمراجعة الإدارة.',
                                          )
                                        : tr(
                                            'Property changes saved & synced to Supabase.',
                                            'تم حفظ ومزامنة تعديلات العقار في قاعدة البيانات.',
                                          ),
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  setState(() => _saving = false);
                                  _toast('$e', isError: true);
                                }
                              },
                        child: Text(
                          _saving
                              ? tr('Saving...', 'جارٍ الحفظ...')
                              : tr('Save Changes', 'حفظ التعديلات'),
                          style: AqariTypography.labelLg.copyWith(
                            color: Colors.white,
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

class _SpecBadge extends StatelessWidget {
  final String label;
  const _SpecBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AqariTypography.labelMd.copyWith(color: AqariColors.onSurface),
      ),
    );
  }
}

class _QuickActionIconBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool gold;
  final VoidCallback onTap;

  const _QuickActionIconBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.gold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AqariColors.surfaceContainer,
                child: Icon(
                  icon,
                  size: 18,
                  color: gold
                      ? AqariColors.secondary
                      : AqariColors.primaryContainer,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManageSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;
  final Widget child;

  const _ManageSectionCard({
    required this.icon,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: AqariColors.primaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.onSurface,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onAction,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    actionLabel,
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.primaryContainer,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _KvLine extends StatelessWidget {
  final String k;
  final String v;
  const _KvLine({required this.k, required this.v});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            k,
            style: AqariTypography.bodySm.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          Text(
            v,
            style: AqariTypography.labelMd.copyWith(color: AqariColors.onSurface),
          ),
        ],
      ),
    );
  }
}

class _SpecTileBox extends StatelessWidget {
  final String label;
  final String val;
  const _SpecTileBox({required this.label, required this.val});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: AqariTypography.bodySm.copyWith(
              color: AqariColors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          Text(
            val,
            style: AqariTypography.labelMd.copyWith(color: AqariColors.onSurface),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AmenityChip extends StatelessWidget {
  final String text;
  const _AmenityChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: AqariTypography.labelSm.copyWith(color: AqariColors.onSurface),
      ),
    );
  }
}
