import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';

class PropertySpecificationsScreen extends StatefulWidget {
  const PropertySpecificationsScreen({super.key});

  @override
  State<PropertySpecificationsScreen> createState() =>
      _PropertySpecificationsScreenState();
}

class _PropertySpecificationsScreenState
    extends State<PropertySpecificationsScreen> {
  final TextEditingController _areaCtrl = TextEditingController();
  final TextEditingController _floorLevelCtrl = TextEditingController();
  final TextEditingController _totalFloorsCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  int _bedroomsIdx = 2; // '3'
  int _bathroomsIdx = 1; // '2'
  int _finishingIdx = 0; // 'Fully Finished'
  int _furnishingIdx = 1; // 'Unfurnished'
  final Set<int> _selectedAmenities = {1, 2}; // Private Garden, Dedicated Parking
  bool _attemptedContinue = false;

  @override
  void initState() {
    super.initState();
    final draft = AqariAppState.instance.ownerDraft;
    if (draft.editingUnitId != null) {
      if (draft.areaSqm > 0) {
        _areaCtrl.text = draft.areaSqm.round().toString();
      }
      if (draft.bedrooms > 0) {
        _bedroomsIdx = (draft.bedrooms - 1).clamp(0, 5);
      }
      if (draft.bathrooms > 0) {
        _bathroomsIdx = (draft.bathrooms - 1).clamp(0, 4);
      }
      if (draft.description.trim().isNotEmpty) {
        _descCtrl.text = draft.description.trim();
      }
    }
  }

  static String _normalizeDigits(String raw) =>
      AqariNumericValidator.normalizeDigits(raw);

  String? get _areaInlineError {
    final text = _areaCtrl.text.trim();
    if (text.isEmpty) {
      return _attemptedContinue
          ? tr('Required — numbers only.', 'مطلوب — أرقام فقط.')
          : null;
    }
    return AqariNumericValidator.validateNumberText(text, min: 1);
  }

  String? get _totalFloorsInlineError => AqariNumericValidator.validateNumberText(
        _totalFloorsCtrl.text,
        allowDecimal: false,
        required: false,
        min: 1,
      );

  @override
  void dispose() {
    _areaCtrl.dispose();
    _floorLevelCtrl.dispose();
    _totalFloorsCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final finishingOptions = [
      _FinishingOption(
        tr('Fully Finished', 'تشطيب كامل'),
        tr('Super Lux standards', 'معايير سوبر لوكس'),
      ),
      _FinishingOption(
        tr('Semi Finished', 'نصف تشطيب'),
        tr('Plaster & wiring ready', 'محارة وتأسيس كهرباء'),
      ),
      _FinishingOption(
        tr('Core & Shell', 'على الطوب'),
        tr('Raw concrete skeleton', 'هيكل خرساني'),
      ),
      _FinishingOption(
        tr('Other', 'أخرى'),
        tr('Custom bespoke state', 'حالة خاصة مخصصة'),
      ),
    ];

    final amenities = [
      _AmenityOption(tr('Balcony / Terrace', 'بلكونة / تراس'), Icons.deck),
      _AmenityOption(tr('Private Garden', 'حديقة خاصة'), Icons.yard),
      _AmenityOption(
          tr('Dedicated Parking', 'موقف سيارات خاص'), Icons.local_parking),
      _AmenityOption(tr('Elevator', 'مصعد'), Icons.elevator),
      _AmenityOption(tr('24/7 Security', 'أمن 24/7'), Icons.shield),
      _AmenityOption(tr('Swimming Pool', 'حمام سباحة'), Icons.pool),
      _AmenityOption(tr('Central A/C', 'تكييف مركزي'), Icons.ac_unit),
      _AmenityOption(tr('Storage Room', 'غرفة تخزين'), Icons.inventory_2),
    ];

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.primaryContainer),
          onPressed: () => Navigator.maybePop(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('STEP 3 OF 5', 'الخطوة 3 من 5'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 1.2,
                fontSize: 9,
              ),
            ),
            Text(
              tr('Property Specifications', 'مواصفات العقار'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primaryContainer,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              tr('AQARI', 'عقاري'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.onSurfaceVariant,
                fontSize: 9,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14, left: 8),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo & Listing Studio Pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset('assets/images/logo.png', height: 34),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AqariColors.secondaryContainer
                            .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified,
                              size: 13, color: AqariColors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            tr('LISTING STUDIO', 'استوديو الإدراج'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSecondaryContainer,
                              letterSpacing: 1.1,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr('STEP 3 OF 5', 'الخطوة 3 من 5'),
                      style: AqariTypography.labelSm
                          .copyWith(color: AqariColors.secondary),
                    ),
                    Text(
                      tr('60% Complete', 'مكتمل 60%'),
                      style: AqariTypography.labelSm
                          .copyWith(color: AqariColors.primaryContainer),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const LinearProgressIndicator(
                    value: 0.6,
                    minHeight: 6,
                    backgroundColor: AqariColors.surfaceContainerHighest,
                    valueColor:
                        AlwaysStoppedAnimation(AqariColors.primaryContainer),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr('Property Specifications', 'مواصفات العقار'),
                  style: AqariTypography.headlineLg
                      .copyWith(color: AqariColors.primaryContainer),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Tell discerning buyers more about your residence\'s architecture and layout.',
                    'أخبر المشترين بمواصفات العقار وتصميمه الداخلي بدقة.',
                  ),
                  style: AqariTypography.bodyMd
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),

                // Card 1: Core Dimensions & Floor
                _sectionCard(
                  icon: Icons.square_foot,
                  title: tr('Core Dimensions & Floor', 'المساحة والدور'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: tr('Total Covered Area ', 'المساحة الإجمالية '),
                                style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.primaryContainer),
                                children: [
                                  const TextSpan(
                                    text: '*',
                                    style: TextStyle(color: AqariColors.error),
                                  ),
                                  if (_attemptedContinue &&
                                      ((double.tryParse(_normalizeDigits(_areaCtrl.text).trim()) ?? 0) <=
                                          0))
                                    TextSpan(
                                      text: tr(' (Required)', ' (مطلوب)'),
                                      style: const TextStyle(
                                        color: AqariColors.error,
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              tr('Gross square meters', 'المساحة بالمتر المربع'),
                              textAlign: TextAlign.end,
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _areaCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: tr('e.g., 220', 'مثال: 220'),
                          errorText: _areaInlineError,
                          suffixText: tr('m²', 'م²'),
                          suffixStyle: AqariTypography.labelLg
                              .copyWith(color: AqariColors.secondary),
                          filled: true,
                          fillColor: AqariColors.surfaceContainerLow,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: _areaInlineError != null
                                ? const BorderSide(
                                    color: AqariColors.error,
                                    width: 1.5,
                                  )
                                : BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _areaInlineError != null
                                  ? AqariColors.error
                                  : AqariColors.primaryContainer,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tr('Bedrooms', 'غرف النوم'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primaryContainer),
                      ),
                      const SizedBox(height: 6),
                      _pillSelector(
                        options: const ['1', '2', '3', '4', '5', '6+'],
                        selected: _bedroomsIdx,
                        onSelect: (v) => setState(() => _bedroomsIdx = v),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tr('Bathrooms', 'الحمامات'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primaryContainer),
                      ),
                      const SizedBox(height: 6),
                      _pillSelector(
                        options: const ['1', '2', '3', '4', '5+'],
                        selected: _bathroomsIdx,
                        onSelect: (v) => setState(() => _bathroomsIdx = v),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr('Floor Level', 'الدور'),
                                  style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.primaryContainer),
                                ),
                                const SizedBox(height: 5),
                                TextField(
                                  controller: _floorLevelCtrl,
                                  decoration: InputDecoration(
                                    hintText: tr(
                                      'e.g., 3rd Floor',
                                      'مثال: الدور الثالث',
                                    ),
                                    filled: true,
                                    fillColor: AqariColors.surfaceContainerLow,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr('Total Floors (Opt.)', 'إجمالي الأدوار (اختياري)'),
                                  style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.primaryContainer),
                                ),
                                const SizedBox(height: 5),
                                TextField(
                                  controller: _totalFloorsCtrl,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    hintText: tr(
                                      'e.g., 6',
                                      'مثال: 6',
                                    ),
                                    errorText: _totalFloorsInlineError,
                                    filled: true,
                                    fillColor: AqariColors.surfaceContainerLow,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: _totalFloorsInlineError != null
                                          ? const BorderSide(
                                              color: AqariColors.error,
                                              width: 1.5,
                                            )
                                          : BorderSide.none,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Card 2: Finishing & Furnishing
                _sectionCard(
                  icon: Icons.format_paint,
                  title: tr('Finishing & Furnishing', 'التشطيب والفرش'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('Finishing Type', 'نوع التشطيب'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primaryContainer),
                      ),
                      const SizedBox(height: 8),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: List.generate(finishingOptions.length, (i) {
                            final active = _finishingIdx == i;
                            final item = finishingOptions[i];
                            const icons = [
                              Icons.auto_awesome,
                              Icons.format_paint_outlined,
                              Icons.foundation,
                              Icons.tune,
                            ];
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  end: i < finishingOptions.length - 1 ? 6 : 0,
                                ),
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _finishingIdx = i),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AqariColors.primaryContainer
                                          : AqariColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: active
                                            ? AqariColors.primaryContainer
                                            : AqariColors.outlineVariant
                                                .withValues(alpha: 0.4),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        CircleAvatar(
                                          radius: 14,
                                          backgroundColor: active
                                              ? Colors.white
                                                  .withValues(alpha: 0.16)
                                              : AqariColors.surfaceContainer,
                                          child: Icon(
                                            icons[i],
                                            size: 15,
                                            color: active
                                                ? AqariColors.secondaryFixed
                                                : AqariColors.secondary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item.title,
                                          style: AqariTypography.labelSm
                                              .copyWith(
                                            color: active
                                                ? AqariColors.onPrimary
                                                : AqariColors.primaryContainer,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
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
                      Text(
                        tr('Furnishing Status', 'حالة الفرش'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primaryContainer),
                      ),
                      const SizedBox(height: 6),
                      _pillSelector(
                        options: [
                          tr('Furnished', 'مفروش'),
                          tr('Unfurnished', 'غير مفروش'),
                          tr('Not Specified', 'غير محدد'),
                        ],
                        selected: _furnishingIdx,
                        onSelect: (v) => setState(() => _furnishingIdx = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Card 3: Features & Amenities
                _sectionCard(
                  icon: Icons.star_outline,
                  title: tr('Features & Amenities', 'المزايا والمرافق'),
                  subtitle: tr(
                    'Select all features available in your property (Optional)',
                    'اختر جميع المرافق المتوفرة في عقارك (اختياري)',
                  ),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 3.1,
                    children: List.generate(amenities.length, (i) {
                      final active = _selectedAmenities.contains(i);
                      final item = amenities[i];
                      return InkWell(
                        onTap: () {
                          setState(() {
                            if (active) {
                              _selectedAmenities.remove(i);
                            } else {
                              _selectedAmenities.add(i);
                            }
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: active
                                ? AqariColors.secondaryContainer
                                    .withValues(alpha: 0.35)
                                : AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(item.icon,
                                  size: 16, color: AqariColors.secondary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.primaryContainer,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 11,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                active
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                size: 15,
                                color: active
                                    ? AqariColors.secondary
                                    : AqariColors.outlineVariant,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),

                // Card 4: Additional Details
                Container(
                  padding: const EdgeInsets.all(16),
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
                          Expanded(
                            child: Text(
                              tr(
                                'Additional Details (Optional)',
                                'تفاصيل إضافية (اختياري)',
                              ),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primaryContainer,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_descCtrl.text.length} / 500',
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _descCtrl,
                        maxLines: 4,
                        maxLength: 500,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: tr(
                            'Add any unique details or features (e.g., smart home system, panoramic skyline view, recent renovations)...',
                            'أضف أي مميزات خاصة مثل نظام المنزل الذكي أو إطلالة بانورامية أو تجديدات حديثة...',
                          ),
                          hintStyle: AqariTypography.bodySm
                              .copyWith(color: AqariColors.outlineVariant),
                          filled: true,
                          fillColor: AqariColors.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky Navigation Bar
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
              child: Row(
                children: [
                  SizedBox(
                    width: 105,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.surfaceContainerHigh,
                        foregroundColor: AqariColors.primaryContainer,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back, size: 17),
                      label: Text(tr('Back', 'السابق')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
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
                          final areaErr = AqariNumericValidator.validateNumberText(
                            _areaCtrl.text,
                            min: 1,
                          );
                          final floorsErr = _totalFloorsInlineError;
                          final areaParsed = AqariNumericValidator.parseStrictDouble(
                            _areaCtrl.text,
                          );
                          if (areaErr != null ||
                              floorsErr != null ||
                              areaParsed == null ||
                              areaParsed <= 0) {
                            setState(() => _attemptedContinue = true);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  backgroundColor: AqariColors.error,
                                  content: Text(
                                    areaErr ??
                                        floorsErr ??
                                        tr(
                                          'Please enter valid numbers only for area before continuing.',
                                          'يرجى إدخال أرقام صحيحة فقط في المساحة قبل المتابعة.',
                                        ),
                                  ),
                                ),
                              );
                            return;
                          }
                          final draft = AqariAppState.instance.ownerDraft;
                          draft.areaSqm = areaParsed;
                          draft.bedrooms = _bedroomsIdx + 1;
                          draft.bathrooms = _bathroomsIdx + 1;
                          draft.finishing = finishingOptions[_finishingIdx].title;
                          draft.furnishing = _furnishingIdx == 0
                              ? 'Furnished'
                              : (_furnishingIdx == 1
                                  ? 'Unfurnished'
                                  : 'Not Specified');
                          draft.amenities = _selectedAmenities
                              .map((idx) => amenities[idx].label)
                              .toList();
                          if (_descCtrl.text.trim().isNotEmpty) {
                            draft.description = _descCtrl.text.trim();
                          }
                          Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.propertyPhotosMedia);
                        },
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: Text(
                          tr('Continue to Photos', 'المتابعة للصور'),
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

  Widget _sectionCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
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
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    Icon(icon, size: 18, color: AqariColors.primaryContainer),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AqariTypography.headlineSm.copyWith(
                    color: AqariColors.primaryContainer,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _pillSelector({
    required List<String> options,
    required int selected,
    required ValueChanged<int> onSelect,
  }) {
    return Row(
      children: List.generate(options.length, (i) {
        final active = selected == i;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < options.length - 1 ? 6 : 0),
            child: InkWell(
              onTap: () => onSelect(i),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: active
                      ? AqariColors.primaryContainer
                      : AqariColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  options[i],
                  style: AqariTypography.labelMd.copyWith(
                    color: active
                        ? AqariColors.onPrimary
                        : AqariColors.primaryContainer,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _FinishingOption {
  final String title;
  final String subtitle;

  const _FinishingOption(this.title, this.subtitle);
}

class _AmenityOption {
  final String label;
  final IconData icon;

  const _AmenityOption(this.label, this.icon);
}
