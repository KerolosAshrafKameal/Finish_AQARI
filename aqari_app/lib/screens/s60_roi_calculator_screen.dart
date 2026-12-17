import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';

class RoiCalculatorScreen extends StatefulWidget {
  const RoiCalculatorScreen({super.key});

  @override
  State<RoiCalculatorScreen> createState() => _RoiCalculatorScreenState();
}

class _RoiCalculatorScreenState extends State<RoiCalculatorScreen> {
  final TextEditingController _nameCtrl =
      TextEditingController(text: 'Cairo Gate Penthouse P802');
  final TextEditingController _locCtrl =
      TextEditingController(text: 'Sheikh Zayed, Giza');
  final TextEditingController _purchaseCtrl =
      TextEditingController(text: '16800000');
  final TextEditingController _acqCtrl = TextEditingController(text: '420000');
  final TextEditingController _renoCtrl = TextEditingController(text: '800000');
  final TextEditingController _otherInitCtrl = TextEditingController(text: '0');
  final TextEditingController _rentCtrl = TextEditingController(text: '140000');
  final TextEditingController _otherIncCtrl = TextEditingController(text: '0');
  final TextEditingController _opExpCtrl = TextEditingController(text: '60000');
  final TextEditingController _maintCtrl = TextEditingController(text: '45000');
  final TextEditingController _mgmtCtrl = TextEditingController(text: '50000');
  final TextEditingController _otherExpCtrl = TextEditingController(text: '0');
  final TextEditingController _yearsCtrl = TextEditingController(text: '5');
  final TextEditingController _resaleCtrl =
      TextEditingController(text: '22500000');

  int _propTypeIdx = 0; // Apartment
  String _currency = 'EGP';

  final List<String> _propTypes = const [
    'Apartment',
    'Villa',
    'Commercial',
    'Office',
    'Land',
    'Other',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locCtrl.dispose();
    _purchaseCtrl.dispose();
    _acqCtrl.dispose();
    _renoCtrl.dispose();
    _otherInitCtrl.dispose();
    _rentCtrl.dispose();
    _otherIncCtrl.dispose();
    _opExpCtrl.dispose();
    _maintCtrl.dispose();
    _mgmtCtrl.dispose();
    _otherExpCtrl.dispose();
    _yearsCtrl.dispose();
    _resaleCtrl.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) =>
      AqariNumericValidator.parseStrictDouble(c.text) ?? 0;

  bool get _hasNumericErrors => [
        _purchaseCtrl,
        _acqCtrl,
        _renoCtrl,
        _otherInitCtrl,
        _rentCtrl,
        _otherIncCtrl,
        _opExpCtrl,
        _maintCtrl,
        _mgmtCtrl,
        _otherExpCtrl,
        _yearsCtrl,
        _resaleCtrl,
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

  @override
  Widget build(BuildContext context) {
    final totalInitial = _num(_purchaseCtrl) +
        _num(_acqCtrl) +
        _num(_renoCtrl) +
        _num(_otherInitCtrl);
    final annualRent = _num(_rentCtrl) * 12;
    final grossAnnual = annualRent + _num(_otherIncCtrl);
    final totalExp = _num(_opExpCtrl) +
        _num(_maintCtrl) +
        _num(_mgmtCtrl) +
        _num(_otherExpCtrl);
    final annualNetRent = grossAnnual - totalExp;
    final years = _num(_yearsCtrl).clamp(1, 50).toDouble();
    final totalNetRent = annualNetRent * years;
    final resale = _num(_resaleCtrl);
    final capitalGain = resale > 0 ? resale - totalInitial : 0.0;
    final netProfit = totalNetRent + capitalGain;
    final totalRoi = totalInitial > 0 ? (netProfit / totalInitial) * 100 : 0.0;
    final rentalRoi =
        totalInitial > 0 ? (totalNetRent / totalInitial) * 100 : 0.0;
    final annualizedRoi = totalRoi / years;
    final expPct = grossAnnual > 0
        ? (totalExp / grossAnnual).clamp(0.0, 1.0)
        : 0.0;
    final posRent = totalNetRent.clamp(0.0, double.infinity);
    final posGain = capitalGain.clamp(0.0, double.infinity);
    final totalPos = posRent + posGain;
    final rentShare =
        totalPos > 0 ? ((posRent / totalPos) * 100).round() : 50;
    final gainShare = 100 - rentShare;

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
          tr('ROI Calculator', 'حاسبة العائد الاستثماري'),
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
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr('ILLUSTRATIVE ESTIMATE', 'تقدير استرشادي'),
                            style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSecondaryContainer,
                                fontSize: 9),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          tr(
                            'Model your Egyptian real estate yield & capital appreciation.',
                            'احسب العائد الاستثماري ونمو رأس المال لعقارك في مصر.',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Image.asset('assets/images/logo.png', height: 34),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // A. Property Information
            _card(
              title: tr('A. Property Information', 'أ. بيانات العقار'),
              icon: Icons.apartment,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Property Name (Optional)', 'اسم العقار (اختياري)'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 5),
                  _field(_nameCtrl),
                  const SizedBox(height: 10),
                  Text(tr('Property Type', 'نوع العقار'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(_propTypes.length, (i) {
                      final active = _propTypeIdx == i;
                      final pt = _propTypes[i] == 'Villa'
                          ? tr('Villa', 'فيلا')
                          : _propTypes[i] == 'Commercial'
                              ? tr('Commercial', 'تجاري')
                              : _propTypes[i] == 'Office'
                                  ? tr('Office', 'مكتب')
                                  : _propTypes[i] == 'Land'
                                      ? tr('Land', 'أرض')
                                      : _propTypes[i] == 'Other'
                                          ? tr('Other', 'أخرى')
                                          : tr('Apartment', 'شقة');
                      return ChoiceChip(
                        label: Text(pt),
                        selected: active,
                        selectedColor: AqariColors.primary,
                        backgroundColor: AqariColors.surfaceContainer,
                        labelStyle: AqariTypography.labelMd.copyWith(
                          color: active
                              ? AqariColors.onPrimary
                              : AqariColors.onSurfaceVariant,
                        ),
                        onSelected: (_) => setState(() => _propTypeIdx = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  Text(tr('Property Location (Optional)', 'موقع العقار (اختياري)'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 5),
                  _field(_locCtrl, prefix: Icons.location_on_outlined),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Currency', 'العملة'),
                                style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.onSurfaceVariant)),
                            const SizedBox(height: 5),
                            DropdownButtonFormField<String>(
                              value: _currency,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AqariColors.surfaceContainerLow,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: const ['EGP', 'USD', 'EUR', 'SAR']
                                  .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c == 'EGP'
                                          ? tr('EGP', 'ج.م')
                                          : c == 'USD'
                                              ? tr('USD', 'دولار')
                                              : c == 'EUR'
                                                  ? tr('EUR', 'يورو')
                                                  : tr('SAR', 'ريال'))))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _currency = v ?? 'EGP'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Purchase Date', 'تاريخ الشراء'),
                                style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.onSurfaceVariant)),
                            const SizedBox(height: 5),
                            Container(
                              height: 52,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(tr('mm/dd/yyyy', 'يوم/شهر/سنة'),
                                      style: AqariTypography.bodySm.copyWith(
                                          color: AqariColors.outline)),
                                  const Icon(Icons.calendar_today, size: 16),
                                ],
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
            const SizedBox(height: 14),

            // B. Initial Investment
            _card(
              title: tr('B. Initial Investment', 'ب. التكلفة الاستثمارية الأولية'),
              icon: Icons.account_balance_wallet,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _numRow(
                    tr(
                      'Property Purchase Price ($_currency)',
                      'سعر شراء العقار (${_currency == 'EGP' ? 'ج.م' : _currency})',
                    ),
                    _purchaseCtrl,
                  ),
                  _numRow(
                    tr(
                      'Additional Acquisition Costs ($_currency)',
                      'رسوم ومصاريف التعاقد (${_currency == 'EGP' ? 'ج.م' : _currency})',
                    ),
                    _acqCtrl,
                  ),
                  _numRow(
                    tr(
                      'Renovation / Furnishing Costs ($_currency)',
                      'تكاليف التشطيب والتأثيث (${_currency == 'EGP' ? 'ج.م' : _currency})',
                    ),
                    _renoCtrl,
                  ),
                  _numRow(
                    tr(
                      'Other Initial Investment Costs ($_currency)',
                      'تكاليف أولية أخرى (${_currency == 'EGP' ? 'ج.م' : _currency})',
                    ),
                    _otherInitCtrl,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                            tr('Total Initial Investment',
                                'إجمالي الاستثمار الأولي'),
                            style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.onSecondaryContainer)),
                        Text(
                            '${_fmt(totalInitial)} ${_currency == 'EGP' ? tr('EGP', 'ج.م') : _currency}',
                            style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.onSecondaryContainer)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // C. Income & Expenses
            _card(
              title: tr('C. Income & Expenses', 'ج. الدخل والمصروفات'),
              icon: Icons.payments,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          tr(
                            'Expected Monthly Rental Income ($_currency)',
                            'الإيجار الشهري المتوقع (${_currency == 'EGP' ? 'ج.م' : _currency})',
                          ),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                      ),
                      Text(
                        tr(
                          'Annual: ${_fmt(annualRent)} $_currency',
                          'سنوياً: ${_fmt(annualRent)} ${_currency == 'EGP' ? 'ج.م' : _currency}',
                        ),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  _field(_rentCtrl, isNumber: true),
                  const SizedBox(height: 10),
                  _numRow(
                    tr(
                      'Other Annual Property Income (Optional)',
                      'دخل سنوي إضافي (اختياري)',
                    ),
                    _otherIncCtrl,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: _numRow(
                              tr('Annual Operating', 'تشغيل سنوي'), _opExpCtrl)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _numRow(
                              tr('Annual Maintenance', 'صيانة سنوية'),
                              _maintCtrl)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: _numRow(
                              tr('Annual Management', 'إدارة سنوية'),
                              _mgmtCtrl)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _numRow(
                              tr('Other Annual Exp.', 'مصروفات أخرى'),
                              _otherExpCtrl)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // D. Investment Period
            _card(
              title: tr('D. Investment Period', 'د. فترة الاستثمار'),
              icon: Icons.calendar_month,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _numRow(
                      tr('Investment Duration (Years)', 'مدة الاستثمار (سنوات)'),
                      _yearsCtrl),
                  _numRow(
                    tr(
                      'Est. Property Resale Value ($_currency)',
                      'قيمة إعادة البيع المتوقعة (${_currency == 'EGP' ? 'ج.م' : _currency})',
                    ),
                    _resaleCtrl,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // E. Results Hero Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          tr('PROJECTED PERFORMANCE', 'الأداء المتوقع'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primaryFixedDim)),
                      const Icon(Icons.trending_up,
                          color: AqariColors.tertiaryFixedDim),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${totalRoi >= 0 ? '+' : ''}${totalRoi.toStringAsFixed(2)}%',
                    style: AqariTypography.headlineXl
                        .copyWith(color: AqariColors.tertiaryFixedDim),
                  ),
                  Text(tr('Total Investment ROI', 'إجمالي العائد على الاستثمار'),
                      style: AqariTypography.labelLg
                          .copyWith(color: AqariColors.onPrimary)),
                  Text(
                    tr(
                      '${rentalRoi.toStringAsFixed(2)}% Rental-Income-Based ROI',
                      '${rentalRoi.toStringAsFixed(2)}% عائد من الإيجار فقط',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.primaryFixedDim),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.primary.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(tr('Estimated Net Profit', 'صافي الربح المتوقع'),
                            style: AqariTypography.labelMd
                                .copyWith(color: AqariColors.primaryFixed)),
                        Text(
                          '${netProfit >= 0 ? '+' : ''}${_fmt(netProfit)} ${_currency == 'EGP' ? tr('EGP', 'ج.م') : _currency}',
                          style: AqariTypography.headlineSm
                              .copyWith(color: AqariColors.tertiaryFixedDim),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4 Metric Tiles
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.3,
              children: [
                _tile(
                  tr('TOTAL INITIAL INV.', 'إجمالي الاستثمار'),
                  '${_fmt(totalInitial)} ${_currency == 'EGP' ? tr('EGP', 'ج.م') : _currency}',
                ),
                _tile(
                  tr('ANNUAL NET RENT', 'صافي الإيجار السنوي'),
                  '${_fmt(annualNetRent)} ${_currency == 'EGP' ? tr('EGP', 'ج.م') : _currency}',
                ),
                _tile(
                  tr(
                    'TOTAL NET RENT (${years.round()} YRS)',
                    'صافي الإيجار (${years.round()} سنوات)',
                  ),
                  '${_fmt(totalNetRent)} ${_currency == 'EGP' ? tr('EGP', 'ج.م') : _currency}',
                ),
                _tile(
                  tr('EST. CAPITAL GAIN', 'الربح الرأسمالي المتوقع'),
                  '${_fmt(capitalGain)} ${_currency == 'EGP' ? tr('EGP', 'ج.م') : _currency}',
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Annualized ROI
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.speed, color: AqariColors.secondary),
                      const SizedBox(width: 8),
                      Text(tr('Annualized ROI', 'العائد السنوي'),
                          style: AqariTypography.labelLg
                              .copyWith(color: AqariColors.primary)),
                    ],
                  ),
                  Text('${annualizedRoi.toStringAsFixed(2)}%',
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.emeraldText)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Cashflow & Mix Visualization
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      tr(
                        'Annual Cashflow & Return Mix',
                        'التدفق النقدي السنوي وتوزيع العائد',
                      ),
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.primary, fontSize: 16)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('Annual Gross Income', 'إجمالي الدخل السنوي')),
                      Text(
                          '${_fmt(grossAnnual)} ${_currency == 'EGP' ? tr('EGP', 'ج.م') : _currency}',
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      value: 1,
                      minHeight: 8,
                      valueColor:
                          AlwaysStoppedAnimation(AqariColors.emeraldText),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('Annual Expenses', 'المصروفات السنوية')),
                      Text(
                          '${_fmt(totalExp)} ${_currency == 'EGP' ? tr('EGP', 'ج.م') : _currency}',
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.error)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: expPct,
                      minHeight: 8,
                      backgroundColor: AqariColors.surfaceContainer,
                      valueColor:
                          const AlwaysStoppedAnimation(AqariColors.error),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          tr('NET RENTAL VS. CAPITAL GAIN',
                              'صافي الإيجار مقابل النمو الرأسمالي'),
                          style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant, fontSize: 10)),
                      Text(
                          tr(
                            '$rentShare% Rent / $gainShare% Gain',
                            '$rentShare% إيجار / $gainShare% رأسمالي',
                          ),
                          style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.primary, fontSize: 10)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 12,
                      child: Row(
                        children: [
                          Expanded(
                            flex: rentShare.clamp(1, 99),
                            child: Container(color: AqariColors.primary),
                          ),
                          Expanded(
                            flex: gainShare.clamp(1, 99),
                            child: Container(color: AqariColors.secondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // CTA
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
                onPressed: _hasNumericErrors
                    ? null
                    : () {
                        AqariAppState.instance.saveCalculation(
                    AqariSavedCalculation(
                      id: 'roi-${DateTime.now().millisecondsSinceEpoch}',
                      kind: 'roi',
                      title: _nameCtrl.text.trim().isNotEmpty
                          ? _nameCtrl.text.trim()
                          : tr('ROI Analysis', 'تحليل العائد الاستثماري'),
                      titleAr: _nameCtrl.text.trim().isNotEmpty
                          ? _nameCtrl.text.trim()
                          : 'تحليل العائد الاستثماري',
                      summary:
                          'Initial ${_fmt(totalInitial)} EGP • ${years.round()}Y Exit',
                      summaryAr:
                          'رأس المال ${_fmt(totalInitial)} ج.م • ${years.round()} سنوات',
                      primaryValue: '${totalRoi.toStringAsFixed(1)}% ROI',
                    ),
                  );
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr(
                          'ROI calculation saved to your Investment Ledger.',
                          'تم حفظ حساب العائد في سجل الاستثمارات.',
                        ),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.calculate, size: 19),
                label: Text(tr('Calculate & Save ROI', 'احسب واحفظ العائد ROI')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: AqariTypography.headlineSm
                      .copyWith(color: AqariColors.primary, fontSize: 16)),
              Icon(icon, size: 19, color: AqariColors.secondary),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _field(TextEditingController c,
      {IconData? prefix, bool isNumber = false}) {
    final err = isNumber
        ? AqariNumericValidator.validateNumberText(c.text, min: 0)
        : null;
    return TextField(
      controller: c,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        errorText: err,
        prefixIcon: prefix != null ? Icon(prefix, size: 18) : null,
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

  Widget _numRow(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          _field(ctrl, isNumber: true),
        ],
      ),
    );
  }

  Widget _tile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: AqariTypography.labelSm
                  .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 9)),
          const SizedBox(height: 3),
          Text(value,
              style: AqariTypography.labelLg.copyWith(color: AqariColors.primary),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
