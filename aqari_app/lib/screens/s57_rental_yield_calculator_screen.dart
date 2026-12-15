import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';

class RentalYieldCalculatorScreen extends StatefulWidget {
  const RentalYieldCalculatorScreen({super.key});

  @override
  State<RentalYieldCalculatorScreen> createState() =>
      _RentalYieldCalculatorScreenState();
}

class _RentalYieldCalculatorScreenState
    extends State<RentalYieldCalculatorScreen> {
  final TextEditingController _nameCtrl =
      TextEditingController(text: 'Swan Lake Townhouse V14');
  final TextEditingController _locationCtrl =
      TextEditingController(text: 'New Cairo');
  final TextEditingController _valueCtrl =
      TextEditingController(text: '14200000');
  final TextEditingController _rentCtrl = TextEditingController(text: '115000');
  final TextEditingController _otherRentCtrl = TextEditingController(text: '0');
  final TextEditingController _maintCtrl = TextEditingController(text: '40000');
  final TextEditingController _mgmtCtrl = TextEditingController(text: '35000');
  final TextEditingController _serviceCtrl =
      TextEditingController(text: '55000');
  final TextEditingController _otherExpCtrl = TextEditingController(text: '0');

  int _propTypeIdx = 0; // Townhouse
  int _basisIdx = 0; // Purchase Price
  bool _occEnabled = true;
  double _occupancy = 95;

  final List<String> _propTypes = const [
    'Townhouse',
    'Villa',
    'Apartment',
    'Commercial',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _valueCtrl.dispose();
    _rentCtrl.dispose();
    _otherRentCtrl.dispose();
    _maintCtrl.dispose();
    _mgmtCtrl.dispose();
    _serviceCtrl.dispose();
    _otherExpCtrl.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) =>
      AqariNumericValidator.parseStrictDouble(c.text) ?? 0;

  bool get _hasNumericErrors => [
        _valueCtrl,
        _rentCtrl,
        _otherRentCtrl,
        _maintCtrl,
        _mgmtCtrl,
        _serviceCtrl,
        _otherExpCtrl,
      ].any((c) => AqariNumericValidator.validateNumberText(c.text, min: 0) != null);

  String _fmt(double v) {
    final s = v.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  void _openFormulaDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AqariColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Formula Details', 'تفاصيل المعادلة'),
                  style: AqariTypography.headlineSm
                      .copyWith(color: AqariColors.onSurface),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _formulaBox(
              tr('Gross Rental Yield', 'إجمالي عائد الإيجار'),
              tr(
                '(Effective Gross Annual Income ÷ Property Value) × 100',
                '(إجمالي الدخل السنوي الفعلي ÷ قيمة العقار) × 100',
              ),
            ),
            const SizedBox(height: 8),
            _formulaBox(
              tr('Net Rental Yield', 'صافي عائد الإيجار'),
              tr(
                '((Effective Gross Annual Income − Total Operating Expenses) ÷ Property Value) × 100',
                '((إجمالي الدخل السنوي − إجمالي مصروفات التشغيل) ÷ قيمة العقار) × 100',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final propVal = _num(_valueCtrl).clamp(1, double.infinity).toDouble();
    final monthlyRent = _num(_rentCtrl);
    final annualBaseRent = monthlyRent * 12;
    final grossPotential = annualBaseRent + _num(_otherRentCtrl);
    final effectiveGross =
        grossPotential * (_occEnabled ? (_occupancy / 100) : 1.0);
    final totalExp = _num(_maintCtrl) +
        _num(_mgmtCtrl) +
        _num(_serviceCtrl) +
        _num(_otherExpCtrl);
    final netAnnual = effectiveGross - totalExp;
    final monthlyNet = netAnnual / 12;
    final grossYield = (effectiveGross / propVal) * 100;
    final netYield = (netAnnual / propVal) * 100;
    final maxYield = (grossYield > netYield ? grossYield : netYield).clamp(10, 100);
    final maxCash = (effectiveGross > totalExp ? effectiveGross : totalExp).clamp(1, double.infinity);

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
        centerTitle: true,
        title: Text(
          tr('Rental Yield Calculator', 'حاسبة عائد الإيجار'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset('assets/images/logo.png', height: 28),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome,
                          size: 14, color: AqariColors.onSecondaryContainer),
                      const SizedBox(width: 4),
                      Text(
                        tr('Illustrative Estimate', 'تقدير استرشادي'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.onSecondaryContainer),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // A. Property Information
            _sectionCard(
              badge: tr('A', 'أ'),
              title: tr('Property Information', 'بيانات العقار'),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tr('EGP', 'ج.م'),
                  style: AqariTypography.labelMd
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Property Name (optional)', 'اسم العقار (اختياري)'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  _inputField(_nameCtrl),
                  const SizedBox(height: 12),
                  Text(tr('Property Type', 'نوع العقار'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 4,
                    children: List.generate(_propTypes.length, (i) {
                      final active = _propTypeIdx == i;
                      final pt = _propTypes[i] == 'Villa'
                          ? tr('Villa', 'فيلا')
                          : _propTypes[i] == 'Apartment'
                              ? tr('Apartment', 'شقة')
                              : _propTypes[i] == 'Commercial'
                                  ? tr('Commercial', 'تجاري')
                                  : tr('Townhouse', 'تاون هاوس');
                      return InkWell(
                        onTap: () => setState(() => _propTypeIdx = i),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          decoration: BoxDecoration(
                            color: active
                                ? AqariColors.primary
                                : AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            pt,
                            style: AqariTypography.labelMd.copyWith(
                              color: active
                                  ? AqariColors.onPrimary
                                  : AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Text(
                      tr('Property Location (optional)',
                          'موقع العقار (اختياري)'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  _inputField(_locationCtrl, prefixIcon: Icons.location_on),
                  const SizedBox(height: 12),
                  Text(tr('Value Basis', 'أساس التقييم'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        tr('Purchase Price', 'سعر الشراء'),
                        tr('Current Est. Value', 'القيمة السوقية الحالية'),
                      ].asMap().entries.map((e) {
                        final active = _basisIdx == e.key;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _basisIdx = e.key),
                            child: Container(
                              height: 36,
                              decoration: BoxDecoration(
                                color: active
                                    ? AqariColors.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                e.value,
                                style: AqariTypography.labelMd.copyWith(
                                  color: active
                                      ? AqariColors.onPrimary
                                      : AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _inputField(_valueCtrl,
                      suffix: tr('EGP', 'ج.م'), isNumber: true),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // B. Rental Income Inputs
            _sectionCard(
              badge: tr('B', 'ب'),
              title: tr('Rental Income Inputs', 'بيانات دخل الإيجار'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          tr('Expected Monthly Rent', 'الإيجار الشهري المتوقع'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.onSurfaceVariant)),
                      Text(
                          tr(
                            'Annual: ${_fmt(annualBaseRent)} EGP',
                            'سنوياً: ${_fmt(annualBaseRent)} ج.م',
                          ),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.secondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _inputField(_rentCtrl,
                      suffix: tr('EGP', 'ج.م'), isNumber: true),
                  const SizedBox(height: 12),
                  Text(
                      tr('Other Annual Rental Income (optional)',
                          'دخل إيجاري سنوي إضافي (اختياري)'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  _inputField(_otherRentCtrl,
                      suffix: tr('EGP', 'ج.م'), isNumber: true),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    tr('Occupancy Rate Adjustment',
                                        'تعديل نسبة الإشغال'),
                                    style: AqariTypography.labelMd.copyWith(
                                        color: AqariColors.onSurface)),
                                Text(
                                    tr('User-controlled, not assumed',
                                        'نسبة يحددها المستخدم'),
                                    style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.onSurfaceVariant)),
                              ],
                            ),
                            Switch.adaptive(
                              value: _occEnabled,
                              activeTrackColor: AqariColors.primary,
                              onChanged: (v) => setState(() => _occEnabled = v),
                            ),
                          ],
                        ),
                        if (_occEnabled) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(tr('Occupancy Rate', 'نسبة الإشغال'),
                                  style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant)),
                              Text('${_occupancy.round()}%',
                                  style: AqariTypography.labelLg
                                      .copyWith(color: AqariColors.primary)),
                            ],
                          ),
                          Slider(
                            value: _occupancy,
                            min: 50,
                            max: 100,
                            activeColor: AqariColors.primary,
                            onChanged: (v) => setState(() => _occupancy = v),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                  tr('Effective Gross Annual Income',
                                      'إجمالي الدخل السنوي الفعلي'),
                                  style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant)),
                              Text(
                                  '${_fmt(effectiveGross)} ${tr('EGP', 'ج.م')}',
                                  style: AqariTypography.labelMd
                                      .copyWith(color: AqariColors.onSurface)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // C. Annual Operating Expenses
            _sectionCard(
              badge: tr('C', 'ج'),
              title: tr('Annual Operating Expenses', 'مصروفات التشغيل السنوية'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'Optional. Enter 0 for zero cost, or leave blank if unknown.',
                      'اختياري. أدخل 0 إذا لم توجد تكلفة أو اتركه فارغاً.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  _expenseRow(
                    tr('Annual Maintenance Costs', 'تكاليف الصيانة السنوية'),
                    _maintCtrl,
                  ),
                  _expenseRow(
                    tr('Annual Property Management Costs', 'تكاليف إدارة العقار السنوية'),
                    _mgmtCtrl,
                  ),
                  _expenseRow(
                    tr('Annual Service / Operating Charges', 'رسوم الخدمات والتشغيل السنوية'),
                    _serviceCtrl,
                  ),
                  _expenseRow(
                    tr('Other Annual Expenses', 'مصروفات سنوية أخرى'),
                    _otherExpCtrl,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                              tr('Total Annual Operating Expenses',
                                  'إجمالي مصروفات التشغيل السنوية'),
                              style: AqariTypography.labelMd.copyWith(
                                  color: AqariColors.onSurfaceVariant)),
                        ),
                        Text('${_fmt(totalExp)} ${tr('EGP', 'ج.م')}',
                            style: AqariTypography.headlineSm
                                .copyWith(color: AqariColors.onSurface)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // D. Results
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AqariColors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(tr('D', 'د'),
                      style: AqariTypography.labelSm
                          .copyWith(color: AqariColors.onPrimary)),
                ),
                const SizedBox(width: 8),
                Text(tr('Rental Yield Results', 'نتائج عائد الإيجار'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.onSurface)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('Gross Rental Yield', 'إجمالي عائد الإيجار'),
                            style: AqariTypography.labelMd
                                .copyWith(color: AqariColors.onSurfaceVariant)),
                        const SizedBox(height: 4),
                        Text('${grossYield.toStringAsFixed(2)}%',
                            style: AqariTypography.headlineXl
                                .copyWith(color: AqariColors.primary)),
                        Text(
                            tr('Effective Gross / Value',
                                'إجمالي الدخل / القيمة'),
                            style: AqariTypography.bodySm
                                .copyWith(color: AqariColors.outline)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.tertiaryFixed,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tr('Net Rental Yield', 'صافي عائد الإيجار'),
                                style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.emeraldText)),
                            const Icon(Icons.verified,
                                size: 17, color: AqariColors.emeraldText),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${netYield.toStringAsFixed(2)}%',
                            style: AqariTypography.headlineXl
                                .copyWith(color: AqariColors.tertiary)),
                        Text(tr('Net Income / Value', 'صافي الدخل / القيمة'),
                            style: AqariTypography.bodySm
                                .copyWith(color: AqariColors.emeraldText)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 4-metric Grid
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.9,
                children: [
                  _metricCell(
                    tr('Effective Annual Income', 'الدخل السنوي الفعلي'),
                    '${_fmt(effectiveGross)} ${tr('EGP', 'ج.م')}',
                    AqariColors.onSurface,
                  ),
                  _metricCell(
                    tr('Annual Operating Expenses', 'مصروفات التشغيل السنوية'),
                    '${_fmt(totalExp)} ${tr('EGP', 'ج.م')}',
                    AqariColors.onSurface,
                  ),
                  _metricCell(
                    tr('Est. Monthly Net Income', 'صافي الدخل الشهري المتوقع'),
                    '${_fmt(monthlyNet)} ${tr('EGP', 'ج.م')}',
                    AqariColors.emeraldText,
                  ),
                  _metricCell(
                    tr('Property Value Used', 'قيمة العقار المستخدمة'),
                    '${_fmt(propVal)} ${tr('EGP', 'ج.م')}',
                    AqariColors.onSurface,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Bars
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      tr('Yield & Cashflow Comparison',
                          'مقارنة العائد والتدفق النقدي'),
                      style: AqariTypography.labelLg
                          .copyWith(color: AqariColors.onSurface)),
                  const SizedBox(height: 10),
                  _progressBar(
                    tr('Gross Yield', 'إجمالي العائد'),
                    '${grossYield.toStringAsFixed(2)}%',
                    (grossYield / maxYield).clamp(0, 1),
                    AqariColors.primary,
                  ),
                  const SizedBox(height: 8),
                  _progressBar(
                    tr('Net Yield', 'صافي العائد'),
                    '${netYield.toStringAsFixed(2)}%',
                    (netYield / maxYield).clamp(0, 1),
                    AqariColors.emeraldText,
                  ),
                  const SizedBox(height: 12),
                  _progressBar(
                    tr('Effective Annual Income', 'الدخل السنوي الفعلي'),
                    '${_fmt(effectiveGross)} ${tr('EGP', 'ج.م')}',
                    (effectiveGross / maxCash).clamp(0, 1),
                    AqariColors.secondary,
                  ),
                  const SizedBox(height: 8),
                  _progressBar(
                    tr('Annual Operating Expenses', 'المصروفات السنوية'),
                    '${_fmt(totalExp)} ${tr('EGP', 'ج.م')}',
                    (totalExp / maxCash).clamp(0, 1),
                    AqariColors.error,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Actions
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primary,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _hasNumericErrors ? null : () => setState(() {}),
                icon: const Icon(Icons.calculate, size: 19),
                label: Text(tr('Calculate Rental Yield', 'احسب عائد الإيجار')),
              ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3.6,
              children: [
                _actionChip(Icons.bookmark_border,
                    tr('Save Calculation', 'حفظ الحسبة'), () {
                  if (_hasNumericErrors) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AqariColors.error,
                        content: Text(
                          tr(
                            'Numbers only — fix invalid fields before saving.',
                            'أرقام فقط — يرجى تصحيح الحقول غير الصالحة قبل الحفظ.',
                          ),
                        ),
                      ),
                    );
                    return;
                  }
                  AqariAppState.instance.saveCalculation(
                    AqariSavedCalculation(
                      id: 'yield-${DateTime.now().millisecondsSinceEpoch}',
                      kind: 'rental_yield',
                      title: _nameCtrl.text.trim().isNotEmpty
                          ? _nameCtrl.text.trim()
                          : tr('Rental Yield Analysis', 'تحليل العائد الإيجاري'),
                      titleAr: _nameCtrl.text.trim().isNotEmpty
                          ? _nameCtrl.text.trim()
                          : 'تحليل العائد الإيجاري',
                      summary:
                          'Net ${_fmt(netAnnual)} EGP / yr • ${_occupancy.round()}% Occ',
                      summaryAr:
                          'صافي ${_fmt(netAnnual)} ج.م/سنة • إشغال ${_occupancy.round()}%',
                      primaryValue: '${netYield.toStringAsFixed(2)}% / yr',
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr(
                          'Rental yield calculation saved.',
                          'تم حفظ حسبة العائد الإيجاري.',
                        ),
                      ),
                    ),
                  );
                }),
                _actionChip(Icons.restart_alt,
                    tr('Reset', 'إعادة ضبط'), () {
                  setState(() {
                    _valueCtrl.text = '14200000';
                    _rentCtrl.text = '115000';
                    _maintCtrl.text = '40000';
                    _mgmtCtrl.text = '35000';
                    _serviceCtrl.text = '55000';
                    _occupancy = 95;
                  });
                }),
                _actionChip(Icons.functions,
                    tr('View Formula Details', 'عرض تفاصيل المعادلة'),
                    _openFormulaDialog),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String badge,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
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
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AqariColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(badge,
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.onPrimary)),
                  ),
                  const SizedBox(width: 8),
                  Text(title,
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.onSurface, fontSize: 16)),
                ],
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _inputField(
    TextEditingController ctrl, {
    String? suffix,
    IconData? prefixIcon,
    bool isNumber = false,
  }) {
    final err = isNumber
        ? AqariNumericValidator.validateNumberText(ctrl.text, min: 0)
        : null;
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        errorText: err,
        prefixIcon:
            prefixIcon != null ? Icon(prefixIcon, size: 18) : null,
        suffixText: suffix,
        filled: true,
        fillColor: AqariColors.surfaceContainerLow,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: err != null
              ? const BorderSide(color: AqariColors.error, width: 1.5)
              : BorderSide.none,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _expenseRow(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.onSurfaceVariant)),
          const SizedBox(height: 4),
          _inputField(ctrl, suffix: tr('EGP', 'ج.م'), isNumber: true),
        ],
      ),
    );
  }

  Widget _metricCell(String label, String val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: AqariTypography.bodySm
              .copyWith(color: AqariColors.onSurfaceVariant),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(val, style: AqariTypography.labelLg.copyWith(color: color)),
      ],
    );
  }

  Widget _progressBar(
      String label, String valueLabel, double pct, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: AqariTypography.bodySm
                    .copyWith(color: AqariColors.onSurfaceVariant)),
            Text(valueLabel,
                style: AqariTypography.labelMd.copyWith(color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: AqariColors.surfaceContainerLow,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }

  Widget _actionChip(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: AqariColors.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: AqariTypography.labelMd
                    .copyWith(color: AqariColors.primary, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formulaBox(String title, String eq) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  AqariTypography.labelMd.copyWith(color: AqariColors.onSurface)),
          const SizedBox(height: 3),
          Text(eq,
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant)),
        ],
      ),
    );
  }
}
