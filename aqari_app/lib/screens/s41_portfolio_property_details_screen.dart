import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PortfolioPropertyDetailsScreen extends StatefulWidget {
  const PortfolioPropertyDetailsScreen({super.key});

  @override
  State<PortfolioPropertyDetailsScreen> createState() =>
      _PortfolioPropertyDetailsScreenState();
}

class _PortfolioPropertyDetailsScreenState
    extends State<PortfolioPropertyDetailsScreen> {
  double _currentValuation = 19400000;
  final double _costBasis = 16800000;
  final double _annualRent = 1680000;
  final double _annualOpex = 210000;

  String _formatNumber(double val) {
    final s = val.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  void _openReappraisalModal() {
    final controller =
        TextEditingController(text: _currentValuation.round().toString());
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AqariColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('Manual Re-Appraisal', 'إعادة تقييم يدوية'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.primary),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close,
                        color: AqariColors.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  'Update the estimated fair market value (EGP) for Cairo Gate Penthouse based on recent comparable deeds.',
                  'حدّث القيمة السوقية العادلة المقدّرة (ج.م) لبنتهاوس كايرو جيت بناءً على أحدث الصفقات المماثلة.',
                ),
                style: AqariTypography.bodySm
                    .copyWith(color: AqariColors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              StatefulBuilder(
                builder: (ctx, setModalState) {
                  final err = AqariNumericValidator.validateNumberText(
                    controller.text,
                    min: 1,
                  );
                  return Column(
                    children: [
                      TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setModalState(() {}),
                        decoration: InputDecoration(
                          labelText: tr(
                            'Estimated Market Valuation (EGP)',
                            'التقييم السوقي المقدّر (ج.م)',
                          ),
                          errorText: err,
                          filled: true,
                          fillColor: AqariColors.surfaceContainerLow,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: err != null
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
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.primaryContainer,
                            foregroundColor: AqariColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: err != null
                              ? null
                              : () {
                                  final parsed = AqariNumericValidator
                                      .parseStrictDouble(controller.text);
                                  if (parsed != null && parsed > 0) {
                                    setState(() => _currentValuation = parsed);
                                  }
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        tr(
                                          'Portfolio valuation updated.',
                                          'تم تحديث تقييم المحفظة.',
                                        ),
                                      ),
                                    ),
                                  );
                                },
                          child: Text(tr('Save Appraisal', 'حفظ التقييم')),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showActionMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final gain = _currentValuation - _costBasis;
    final gainPct = (gain / _costBasis) * 100;
    final netNoi = _annualRent - _annualOpex;
    final noiYield = (netNoi / _costBasis) * 100;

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
        title: Text(
          tr('Asset Details', 'تفاصيل الأصل العقاري'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert,
                size: 21, color: AqariColors.primary),
            onPressed: () => _showActionMessage(
              tr('Asset options opened.', 'تم فتح خيارات الأصل.'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14, left: 4),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Private Ledger & Active Status Row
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
                      tr('PRIVATE LEDGER', 'السجل الخاص'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondary,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AqariColors.emeraldBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AqariColors.emeraldText,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tr('ASSET ACTIVE', 'أصل نشط'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.emeraldText,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Hero Property Card
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 192,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const AqariPropertyImage(
                          unitId: 12,
                          unitType: 'Apartment',
                          title: 'Portfolio Property Egypt',
                          fit: BoxFit.cover,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AqariColors.primary.withValues(alpha: 0.35),
                                Colors.transparent,
                                AqariColors.primary.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          right: 12,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    _pillBadge(
                                      tr(
                                        'Asset P802 • Emaar Misr',
                                        'أصل P802 • إعمار مصر',
                                      ),
                                      AqariColors.primaryContainer
                                          .withValues(alpha: 0.85),
                                      AqariColors.onPrimary,
                                    ),
                                    _pillBadge(
                                      tr(
                                        'AQARI Escrow Verified',
                                        'موثّق عبر ضمان عقاري',
                                      ),
                                      AqariColors.emeraldBg,
                                      AqariColors.emeraldText,
                                      icon: Icons.verified_user,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              _pillBadge(
                                tr(
                                  'Active Lease: 140k/mo',
                                  'إيجار نشط: 140أ/شهر',
                                ),
                                AqariColors.secondaryContainer,
                                AqariColors.onSecondaryContainer,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 14,
                          right: 14,
                          bottom: 12,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'Cairo Gate Penthouse',
                                  'بنتهاوس كايرو جيت',
                                ),
                                style: AqariTypography.headlineMd.copyWith(
                                  color: AqariColors.onPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.location_on,
                                      size: 14,
                                      color: AqariColors.secondaryFixed),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      tr(
                                        'Sheikh Zayed • 3 Beds • 4 Baths • 285 m² • Semi-Furnished',
                                        'الشيخ زايد • 3 غرف • 4 حمامات • 285 م² • نصف مفروش',
                                      ),
                                      style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.onPrimary
                                            .withValues(alpha: 0.9),
                                      ),
                                      overflow: TextOverflow.ellipsis,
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
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Valuation & Unrealized Gain Card
            Container(
              padding: const EdgeInsets.all(16),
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
                  Text(
                    tr('CURRENT EST. VALUATION', 'التقييم التقديري الحالي'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.outline,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        _formatNumber(_currentValuation),
                        style: AqariTypography.headlineXl
                            .copyWith(color: AqariColors.primary),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tr('EGP', 'ج.م'),
                        style: AqariTypography.labelLg
                            .copyWith(color: AqariColors.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AqariColors.emeraldBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('Unrealized Gain', 'الربح غير المحقَّق'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.emeraldText),
                        ),
                        Text(
                          '+${gainPct.toStringAsFixed(2)}% / +${_formatNumber(gain)} ${tr('EGP', 'ج.م')}',
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.emeraldText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Original Cost Basis:', 'التكلفة الأساسية الأصلية:'),
                        style: AqariTypography.bodySm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                      Text(
                        '${_formatNumber(_costBasis)} ${tr('EGP', 'ج.م')}',
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AqariColors.primary,
                        side: BorderSide(
                            color: AqariColors.outlineVariant
                                .withValues(alpha: 0.6)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _openReappraisalModal,
                      icon: const Icon(Icons.edit_note,
                          size: 18, color: AqariColors.secondary),
                      label: Text(
                        tr(
                          'Update Estimated Value',
                          'تحديث القيمة التقديرية',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Capital Outlay Breakdown
            _sectionCard(
              title: tr('Capital Outlay Breakdown', 'تفاصيل التكلفة الرأسمالية'),
              trailing: Text(
                tr('Total Invested', 'إجمالي المستثمر'),
                style: AqariTypography.labelSm
                    .copyWith(color: AqariColors.secondary),
              ),
              child: Column(
                children: [
                  _kvRow(
                    tr('Purchase Deed Price', 'سعر عقد الشراء'),
                    tr('16,800,000 EGP', '16,800,000 ج.م'),
                  ),
                  const Divider(height: 18),
                  _kvRow(
                    tr(
                      'Legal, Brokerage & Closing Fees',
                      'الرسوم القانونية والوساطة والإغلاق',
                    ),
                    tr('420,000 EGP', '420,000 ج.م'),
                  ),
                  const Divider(height: 18),
                  _kvRow(
                    tr(
                      'Bespoke Interiors & Appliances',
                      'التشطيبات الداخلية والأجهزة',
                    ),
                    tr('800,000 EGP', '800,000 ج.م'),
                  ),
                  const Divider(height: 18),
                  _kvRow(
                    tr('Total Capital Outlay', 'إجمالي الإنفاق الرأسمالي'),
                    tr('18,020,000 EGP', '18,020,000 ج.م'),
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Operational Yield & Income
            _sectionCard(
              title: tr('Operational Yield & Income', 'العائد والدخل التشغيلي'),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AqariColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${tr('NOI YIELD', 'عائد صافي الدخل')}: ${noiYield.toStringAsFixed(2)}%',
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.onSecondaryContainer),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('Active Lease Status', 'حالة الإيجار النشط'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.outline),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tr(
                                'Corporate Tenant • Exp. Dec 2025',
                                'مستأجر شركة • ينتهي ديسمبر 2025',
                              ),
                              style: AqariTypography.labelMd
                                  .copyWith(color: AqariColors.primary),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '140,000',
                              style: AqariTypography.headlineSm
                                  .copyWith(color: AqariColors.primary),
                            ),
                            Text(
                              tr('EGP / month', 'ج.م / شهر'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.secondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _metricBox(
                          tr('Annual Gross', 'الإجمالي السنوي'),
                          _formatNumber(_annualRent),
                          AqariColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _metricBox(
                          tr('Annual OPEX', 'المصروفات السنوية'),
                          '-${_formatNumber(_annualOpex)}',
                          AqariColors.error,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _metricBox(
                          tr('Net Annual NOI', 'صافي الدخل التشغيلي'),
                          _formatNumber(netNoi),
                          AqariColors.emeraldText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.primaryContainer,
                            foregroundColor: AqariColors.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => _showActionMessage(
                            tr('Rent receipt logged.', 'تم تسجيل إيصال الإيجار.'),
                          ),
                          icon: const Icon(Icons.add_circle_outline, size: 16),
                          label: Text(
                            tr('Log Rent Receipt', 'تسجيل دفعة إيجار'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AqariColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            side: BorderSide(
                              color: AqariColors.outlineVariant
                                  .withValues(alpha: 0.6),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => _showActionMessage(
                            tr('OPEX entry opened.', 'تم فتح قيد المصروفات التشغيلية.'),
                          ),
                          icon: const Icon(Icons.receipt_long, size: 16),
                          label: Text(
                            tr('Log OPEX Entry', 'تسجيل مصروف تشغيلي'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Navy Investment Performance Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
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
                        tr('Investment Performance', 'الأداء الاستثماري'),
                        style: AqariTypography.headlineSm
                            .copyWith(color: AqariColors.onPrimary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryFixed
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('Total Return: +31.52%', 'إجمالي العائد: +31.52%'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.secondaryFixed),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _darkPerfRow(
                    tr('Annualized IRR', 'معدل العائد الداخلي السنوي'),
                    tr('14.8% p.a.', '14.8% سنوياً'),
                  ),
                  const SizedBox(height: 8),
                  _darkPerfRow(
                    tr('Cumulative Rent (22 Mo.)', 'الإيجار التراكمي (22 شهراً)'),
                    tr('3,080,000 EGP', '3,080,000 ج.م'),
                  ),
                  const SizedBox(height: 8),
                  _darkPerfRow(
                    tr('Net Lifetime Wealth Created', 'صافي الثروة المتحققة'),
                    tr('5,680,000 EGP', '5,680,000 ج.م'),
                    goldValue: true,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AqariColors.secondaryFixed,
                            side: BorderSide(
                              color: AqariColors.secondaryFixed
                                  .withValues(alpha: 0.45),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.roiCalculator),
                          child: Text(
                            tr('ROI Calculator', 'حاسبة العائد'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AqariColors.onPrimary,
                            side: BorderSide(
                              color: AqariColors.onPrimary
                                  .withValues(alpha: 0.35),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.rentalYieldCalculator),
                          child: Text(
                            tr('Rental Yield Studio', 'حاسبة العائد الإيجاري'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Asset Ledger & Event History
            _sectionCard(
              title: tr('Asset Ledger & Event History', 'سجل الأصل وتاريخ الأحداث'),
              child: Column(
                children: [
                  _TimelineEventRow(
                    date: tr('Nov 2024', 'نوفمبر 2024'),
                    title: tr('Algorithmic Re-Appraisal', 'إعادة تقييم خوارزمية'),
                    subtitle: tr(
                      'Updated benchmark to 19.40M EGP (+15.48%)',
                      'تحديث المرجع إلى 19.40 مليون ج.م (+15.48%)',
                    ),
                    isLast: false,
                  ),
                  _TimelineEventRow(
                    date: tr('Dec 2023', 'ديسمبر 2023'),
                    title: tr('Corporate Tenant Renewal', 'تجديد عقد المستأجر'),
                    subtitle: tr(
                      '24-month corporate lease at 140,000 EGP/mo',
                      'عقد إيجار مؤسسي لمدة 24 شهراً بقيمة 140,000 ج.م/شهر',
                    ),
                    isLast: false,
                  ),
                  _TimelineEventRow(
                    date: tr('Jun 2023', 'يونيو 2023'),
                    title: tr(
                      'Snagging & Handover Protocol',
                      'محضر الفحص الهندسي والاستلام',
                    ),
                    subtitle: tr(
                      'Zero critical defects • Handover approved',
                      'صفر عيوب جوهرية • تم اعتماد الاستلام',
                    ),
                    isLast: false,
                  ),
                  _TimelineEventRow(
                    date: tr('Jan 2023', 'يناير 2023'),
                    title: tr('Deed of Purchase Executed', 'توثيق عقد الشراء'),
                    subtitle: tr(
                      'Recorded cost basis 16,800,000 EGP',
                      'تكلفة الشراء المسجّلة 16,800,000 ج.م',
                    ),
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Document Vault
            _sectionCard(
              title: tr('Document Vault', 'خزينة المستندات'),
              trailing: Text(
                tr('3 Certified Files', '3 ملفات موثّقة'),
                style: AqariTypography.labelSm
                    .copyWith(color: AqariColors.secondary),
              ),
              child: Column(
                children: [
                  _docRow(
                    tr('Notarized Sales Contract', 'عقد البيع الموثّق'),
                    tr('4.2 MB', '4.2 م.ب'),
                    Icons.gavel,
                  ),
                  const Divider(height: 16),
                  _docRow(
                    tr('Lease Agreement 2024–2025', 'عقد الإيجار 2024–2025'),
                    tr('2.1 MB', '2.1 م.ب'),
                    Icons.description_outlined,
                  ),
                  const Divider(height: 16),
                  _docRow(
                    tr('Snagging & Handover Audit', 'تقرير الفحص والاستلام'),
                    tr('6.8 MB', '6.8 م.ب'),
                    Icons.verified_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Bottom Actions
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _showActionMessage(
                  tr('Editing portfolio record...', 'جارٍ تعديل سجل المحفظة...'),
                ),
                icon: const Icon(Icons.edit, size: 18),
                label: Text(
                  tr('Edit Portfolio Record', 'تعديل سجل المحفظة'),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AqariColors.primary,
                  side: BorderSide(
                      color: AqariColors.outlineVariant.withValues(alpha: 0.6)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(context).pushNamed(
                  AqariRouteNames.investmentAnalysisComparison,
                ),
                icon: const Icon(Icons.analytics_outlined, size: 18),
                label: Text(
                  tr(
                    'Comparative Investment Analysis',
                    'التحليل الاستثماري المقارن',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainerLow,
                  foregroundColor: AqariColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _showActionMessage(
                  tr(
                    'Exporting Tax & Financial Dossier...',
                    'جارٍ تصدير الملف الضريبي والمالي...',
                  ),
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined,
                    size: 18, color: AqariColors.secondary),
                label: Text(
                  tr(
                    'Export Tax & Financial Dossier (.PDF)',
                    'تصدير الملف الضريبي والمالي (.PDF)',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => _showActionMessage(
                  tr(
                    'Remove confirmation dialog requested.',
                    'تم طلب نافذة تأكيد الإزالة.',
                  ),
                ),
                child: Text(
                  tr('Remove from Portfolio', 'إزالة من المحفظة'),
                  style: AqariTypography.labelMd
                      .copyWith(color: AqariColors.error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillBadge(String text, Color bg, Color fg, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: AqariTypography.labelSm.copyWith(color: fg, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                    .copyWith(color: AqariColors.primary, fontSize: 16),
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

  Widget _kvRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: highlight
                ? AqariTypography.labelLg.copyWith(color: AqariColors.primary)
                : AqariTypography.bodySm
                    .copyWith(color: AqariColors.onSurfaceVariant),
          ),
        ),
        Text(
          value,
          style: highlight
              ? AqariTypography.labelLg.copyWith(
                  color: AqariColors.primary, fontWeight: FontWeight.w700)
              : AqariTypography.labelMd.copyWith(color: AqariColors.primary),
        ),
      ],
    );
  }

  Widget _metricBox(String label, String val, Color valColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.outline, fontSize: 9),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            val,
            style: AqariTypography.labelMd
                .copyWith(color: valColor, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _darkPerfRow(String label, String value, {bool goldValue = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AqariTypography.bodySm
              .copyWith(color: AqariColors.onPrimary.withValues(alpha: 0.78)),
        ),
        Text(
          value,
          style: AqariTypography.labelLg.copyWith(
            color: goldValue
                ? AqariColors.secondaryFixed
                : AqariColors.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _docRow(String name, String size, IconData icon) {
    return InkWell(
      onTap: () => _showActionMessage(
        tr('Opening $name ($size)...', 'جارٍ فتح $name ($size)...'),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AqariColors.secondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AqariTypography.labelMd
                      .copyWith(color: AqariColors.primary),
                ),
                Text(
                  tr('Certified PDF • $size', 'ملف PDF موثّق • $size'),
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const Icon(Icons.download_outlined,
              size: 20, color: AqariColors.primary),
        ],
      ),
    );
  }
}

class _TimelineEventRow extends StatelessWidget {
  final String date;
  final String title;
  final String subtitle;
  final bool isLast;

  const _TimelineEventRow({
    required this.date,
    required this.title,
    required this.subtitle,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: AqariColors.secondary,
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: AqariColors.secondaryFixed, width: 2),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: AqariColors.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary),
                      ),
                      Text(
                        date,
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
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
