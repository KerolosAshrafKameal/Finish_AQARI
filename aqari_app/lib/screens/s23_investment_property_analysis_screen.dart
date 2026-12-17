import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class InvestmentPropertyAnalysisScreen extends StatefulWidget {
  const InvestmentPropertyAnalysisScreen({super.key});

  @override
  State<InvestmentPropertyAnalysisScreen> createState() =>
      _InvestmentPropertyAnalysisScreenState();
}

class _InvestmentPropertyAnalysisScreenState
    extends State<InvestmentPropertyAnalysisScreen> {
  double _occupancy = 95;
  bool _bookmarked = false;

  Future<void> _openInvestModal() async {
    final unit = AqariAppState.instance.selectedUnit;
    final defaultAmt = unit.downPayment > 0
        ? unit.downPayment.round()
        : (unit.listedPrice * 0.2).round();
    final amtCtrl = TextEditingController(text: '$defaultAmt');
    String? err;
    bool submitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AqariColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
              Text(
                tr('Submit Investment Request', 'تقديم طلب استثمار'),
                style: AqariTypography.headlineSm.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                unit.localizedTitle,
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) {
                  setModalState(() {
                    err = AqariNumericValidator.validateNumberText(
                      v,
                      allowDecimal: false,
                      min: 50000,
                    );
                  });
                },
                decoration: InputDecoration(
                  labelText: tr('Investment Amount (EGP)', 'مبلغ الاستثمار (ج.م)'),
                  errorText: err,
                  filled: true,
                  fillColor: AqariColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: submitting
                      ? null
                      : () async {
                          final vErr = AqariNumericValidator.validateNumberText(
                            amtCtrl.text,
                            allowDecimal: false,
                            min: 50000,
                          );
                          if (vErr != null) {
                            setModalState(() => err = vErr);
                            return;
                          }
                          final parsed = AqariNumericValidator.parseStrictDouble(
                                amtCtrl.text,
                              ) ??
                              defaultAmt.toDouble();
                          setModalState(() => submitting = true);
                          try {
                            await AqariSupabaseService.instance
                                .submitInvestmentRequest(
                              unit: unit,
                              amountEgp: parsed,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    tr(
                                      'Investment request sent to Admin for review!',
                                      'تم إرسال طلب الاستثمار للأدمن للمراجعة!',
                                    ),
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            setModalState(() {
                              submitting = false;
                              err = e.toString();
                            });
                          }
                        },
                  child: submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          tr('Confirm Investment Request', 'تأكيد طلب الاستثمار'),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    amtCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int days = ((_occupancy / 100) * 365).round();

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.primary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AqariColors.primaryContainer,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    tr('A', 'ع'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.secondaryFixed,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  tr('AQARI LUXURY', 'عقاري الفاخرة'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            Text(
              tr('Investment Property Analysis', 'تحليل العقار الاستثماري'),
              style: AqariTypography.labelLg.copyWith(
                color: AqariColors.primaryContainer,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => _bookmarked = !_bookmarked),
            icon: Icon(
              _bookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: _bookmarked
                  ? AqariColors.secondary
                  : AqariColors.onSurfaceVariant,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AqariProfileAvatar(radius: 15),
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
                  // Eyebrow Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer.withValues(
                            alpha: 0.65,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome,
                              size: 14,
                              color: AqariColors.secondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              tr(
                                'AI VALUATION & FEASIBILITY • Q4 2024 MODEL',
                                'تقييم ودراسة جدوى بالذكاء الاصطناعي • نموذج ر4 2024',
                              ),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AqariColors.emeraldText,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Hero Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        AqariPropertyImage(
                          unit: AqariAppState.instance.selectedUnit,
                          width: double.infinity,
                          height: 200,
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
                                  AqariColors.primary.withValues(alpha: 0.8),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AqariColors.primaryContainer
                                      .withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr('ACTIVE LISTING', 'إعلان نشط'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AqariColors.tertiaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr('✓ Verified Deed', '✓ صك موثّق'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.tertiaryFixed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 14,
                          right: 14,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('EMAAR MISR • SHEIKH ZAYED', 'إعمار مصر • الشيخ زايد'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondaryFixed,
                                ),
                              ),
                              Text(
                                tr(
                                  'Cairo Gate Luxury Penthouse P802',
                                  'بنتهاوس فاخر كايرو جيت P802',
                                ),
                                style: AqariTypography.headlineMd.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Specs Row
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _IconSpec(
                          icon: Icons.bed_outlined,
                          label: tr('3 Beds', '3 غرف'),
                        ),
                        _IconSpec(
                          icon: Icons.bathtub_outlined,
                          label: tr('4 Baths', '4 حمامات'),
                        ),
                        _IconSpec(
                          icon: Icons.square_foot,
                          label: tr('285 m²', '285 م²'),
                        ),
                        _IconSpec(
                          icon: Icons.chair_outlined,
                          label: tr('Semi-Furn.', 'نصف مفروش'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Asking Price Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('ASKING PRICE', 'السعر المطلوب'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              tr('16,800,000 EGP', '16,800,000 ج.م'),
                              style: AqariTypography.headlineMd.copyWith(
                                color: AqariColors.primaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('Subject to Negotiation', 'قابل للتفاوض'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tr('Listed by Private Owner', 'معروض من مالك مباشر'),
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Key Investment Metrics 4-Card Grid
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Key Investment Metrics', 'مؤشرات الاستثمار الرئيسية'),
                        style: AqariTypography.headlineSm.copyWith(
                          color: AqariColors.primaryContainer,
                        ),
                      ),
                      Text(
                        tr('Updated Today', 'محدّث اليوم'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _MetricBox(
                            title: tr('AI EST.', 'التقييم'),
                            value: tr('18.25M', '18.25م'),
                            footerLeft: tr('+8.6%', '+8.6%'),
                            footerRight: '',
                            icon: Icons.psychology_outlined,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _MetricBox(
                            title: tr('GROSS', 'الإجمالي'),
                            value: '10.0%',
                            footerLeft: tr('Top 10%', 'الأعلى'),
                            footerRight: '',
                            icon: Icons.percent,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _MetricBox(
                            title: tr('NET YIELD', 'الصافي'),
                            value: '8.75%',
                            footerLeft: tr('1.47M/yr', '1.47م/سنة'),
                            footerRight: '',
                            icon: Icons.account_balance_wallet_outlined,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _MetricBox(
                            title: tr('5Y ROI', 'عائد 5س'),
                            value: '+67.2%',
                            footerLeft: tr('13.4%/yr', '13.4%/سنة'),
                            footerRight: '',
                            icon: Icons.trending_up,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Valuation Delta Module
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Valuation Delta', 'فجوة التقييم'),
                                    style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.primaryContainer,
                                    ),
                                  ),
                                  Text(
                                    tr(
                                      'Market asking price vs. verified registry algorithm',
                                      'السعر المطلوب مقابل خوارزمية السجل العقاري الموثّق',
                                    ),
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.secondaryFixed.withValues(
                                  alpha: 0.65,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('-7.95% Below', 'أقل بـ 7.95%'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSecondaryFixed,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    tr('Asking Price', 'السعر المطلوب'),
                                    style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    tr('16.80M EGP', '16.80 مليون ج.م'),
                                    style: AqariTypography.labelLg.copyWith(
                                      color: AqariColors.primaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: const LinearProgressIndicator(
                                  value: 0.82,
                                  minHeight: 10,
                                  backgroundColor: AqariColors.surfaceVariant,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AqariColors.primaryContainer,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    tr('AI Benchmark Value', 'القيمة المرجعية بالذكاء الاصطناعي'),
                                    style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    tr('18.25M EGP', '18.25 مليون ج.م'),
                                    style: AqariTypography.labelLg.copyWith(
                                      color: AqariColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: const LinearProgressIndicator(
                                  value: 0.92,
                                  minHeight: 10,
                                  backgroundColor: AqariColors.surfaceVariant,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AqariColors.secondaryFixedDim,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AqariColors.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      tr(
                                        'Algorithmic Discount Buffer',
                                        'هامش الخصم الخوارزمي',
                                      ),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      tr('-1,450,000 EGP', '-1,450,000 ج.م'),
                                      style: AqariTypography.labelMd.copyWith(
                                        color: AqariColors.emeraldText,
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
                  const SizedBox(height: 18),

                  // Rental Income Model + Slider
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
                            Text(
                              tr('Rental Income Model', 'نموذج الدخل الإيجاري'),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primaryContainer,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('Long-Term Lease', 'إيجار طويل الأمد'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _RowStrip(
                          label: tr('Est. Monthly Rent', 'الإيجار الشهري المتوقع'),
                          value: tr('140,000 EGP', '140,000 ج.م'),
                        ),
                        const SizedBox(height: 8),
                        _RowStrip(
                          label: tr('Est. Annual Gross Rent', 'الإيجار السنوي الإجمالي'),
                          value: tr('1,680,000 EGP', '1,680,000 ج.م'),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryContainer.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Net Annual Cashflow', 'صافي التدفق النقدي السنوي'),
                                    style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.onSecondaryContainer,
                                    ),
                                  ),
                                  Text(
                                    tr(
                                      'After 12.5% OPEX & Asset Management',
                                      'بعد خصم 12.5% مصروفات تشغيلية وإدارة أصول',
                                    ),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSecondaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                tr('1,470,000 EGP', '1,470,000 ج.م'),
                                style: AqariTypography.labelLg.copyWith(
                                  color: AqariColors.primaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    tr('OCCUPANCY ASSUMPTION', 'افتراض نسبة الإشغال'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '${_occupancy.round()}% ($days ${tr('days', 'يوم')})',
                                    style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.primaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                              Slider(
                                value: _occupancy,
                                min: 70,
                                max: 100,
                                activeColor: AqariColors.primaryContainer,
                                onChanged: (v) =>
                                    setState(() => _occupancy = v),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    tr('70% Conservative', '70% متحفظ'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    tr('85% Base', '85% أساسي'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    tr('95% Prime', '95% ممتاز'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AqariColors.primaryContainer,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pushNamed(
                              AqariRouteNames.rentalYieldCalculator,
                            ),
                            icon: const Icon(Icons.calculate_outlined, size: 18),
                            label: Text(
                              tr(
                                'Open Rental Yield Calculator',
                                'فتح حاسبة العائد الإيجاري',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 5-Year Growth Trajectory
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
                            Text(
                              tr('5-Year Growth Trajectory', 'مسار النمو لـ 5 سنوات'),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primaryContainer,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.secondaryFixed.withValues(
                                  alpha: 0.6,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('5-Yr Horizon', 'أفق 5 سنوات'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSecondaryFixed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _RowStrip(
                          label: tr(
                            'Initial Capital Outlay (Price + Reg.)',
                            'رأس المال الأولي (السعر + التسجيل)',
                          ),
                          value: tr('18,020,000 EGP', '18,020,000 ج.م'),
                        ),
                        const SizedBox(height: 8),
                        _RowStrip(
                          label: tr(
                            '5-Yr Accumulated Net Rent',
                            'صافي الإيجار المتراكم لـ 5 سنوات',
                          ),
                          value: tr('+7,350,000 EGP', '+7,350,000 ج.م'),
                          valueColor: AqariColors.emeraldText,
                        ),
                        const SizedBox(height: 8),
                        _RowStrip(
                          label: tr(
                            'Estimated Resale (Exit at Yr 5)',
                            'إعادة البيع المقدّرة (التخارج بالعام 5)',
                          ),
                          value: tr('22,500,000 EGP', '22,500,000 ج.م'),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Total Projected ROI', 'إجمالي العائد المتوقع'),
                                    style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.primaryContainer,
                                    ),
                                  ),
                                  Text(
                                    tr(
                                      'Compounded 13.44% Annualized',
                                      'مركّب بمعدل 13.44% سنوياً',
                                    ),
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '+67.18%',
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.emeraldText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Risk & Feasibility Matrix
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr('Risk & Feasibility Matrix', 'مصفوفة المخاطر والجدوى'),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primaryContainer,
                              ),
                            ),
                            Text(
                              tr('Audit Score: 92/100', 'درجة التدقيق: 92/100'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _RiskLine(
                          title: tr('Asking Price Spread', 'فارق السعر المطلوب'),
                          sub: tr(
                            'Priced attractively against comps',
                            'سعر جذاب مقارنة بالوحدات المماثلة',
                          ),
                          badge: tr('Low Concern', 'مخاطر منخفضة'),
                          isEmerald: true,
                        ),
                        const SizedBox(height: 8),
                        _RiskLine(
                          title: tr('Documentation & Deed', 'المستندات وعقد الملكية'),
                          sub: tr(
                            'CBE Escrow & Title clear & verified',
                            'حساب ضمان بنكي وسند ملكية موثّق وسليم',
                          ),
                          badge: tr('Low Concern', 'مخاطر منخفضة'),
                          isEmerald: true,
                        ),
                        const SizedBox(height: 8),
                        _RiskLine(
                          title: tr('Rental Demand Volatility', 'تذبذب الطلب الإيجاري'),
                          sub: tr(
                            'Luxury rentals face summer seasonality',
                            'الإيجارات الفاخرة تتأثر بالموسمية الصيفية',
                          ),
                          badge: tr('Moderate', 'متوسط'),
                          isEmerald: false,
                        ),
                        const SizedBox(height: 8),
                        _RiskLine(
                          title: tr('Data Completeness', 'اكتمال البيانات'),
                          sub: tr(
                            'Registry comps confidence score',
                            'درجة موثوقية بيانات السجل العقاري',
                          ),
                          badge: tr('94% Reliable', '94% موثوقية'),
                          isEmerald: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // AI Investment Thesis
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AqariColors.primaryContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('AI Investment Thesis', 'الأطروحة الاستثمارية بالذكاء الاصطناعي'),
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.secondaryFixed,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            'Why This Property May Be Worth Considering',
                            'لماذا يستحق هذا العقار الدراسة الاستثمارية؟',
                          ),
                          style: AqariTypography.headlineSm.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ThesisBullet(
                          title: tr('Instant Equity Buffer: ', 'هامش أمان فوري: '),
                          body: tr(
                            'Asking price is 1.45M EGP below compound transaction medians, providing immediate downside protection.',
                            'السعر المطلوب أقل بـ 1.45 مليون ج.م من متوسط الصفقات بالكمبوند، مما يوفر حماية فورية لرأس المال.',
                          ),
                        ),
                        const SizedBox(height: 8),
                        _ThesisBullet(
                          title: tr('Double-Digit Yield: ', 'عائد بعشرات النسب: '),
                          body: tr(
                            '10% Gross yield is above the West Cairo prime residential baseline (7.8% – 8.5%).',
                            'عائد إجمالي 10% يتفوق على متوسط العقارات الفاخرة بغرب القاهرة (7.8% – 8.5%).',
                          ),
                        ),
                        const SizedBox(height: 8),
                        _ThesisBullet(
                          title: tr('High Developer Liquidity: ', 'سيولة مرتفعة للمطور: '),
                          body: tr(
                            'Emaar Misr\'s Cairo Gate continues to exhibit strong resale liquidity and tenant retention.',
                            'يحافظ مشروع كايرو جيت لإعمار مصر على سيولة إعادة بيع قوية ومعدل احتفاظ عالٍ بالمستأجرين.',
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AqariColors.secondaryFixed,
                              foregroundColor: AqariColors.onSecondaryFixed,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => Navigator.of(
                              context,
                            ).pushNamed(AqariRouteNames.aqariAiChatbot),
                            icon: const Icon(Icons.forum_outlined, size: 18),
                            label: Text(
                              tr(
                                'Ask AQARI AI About This Property',
                                'اسأل الشات بوت عن هذا العقار',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Action Dock
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            color: AqariColors.surface.withValues(alpha: 0.96),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  InkWell(
                    onTap: () => setState(() => _bookmarked = !_bookmarked),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 50,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _bookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: AqariColors.primaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.secondary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _openInvestModal,
                        icon: const Icon(Icons.trending_up, size: 17),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tr('Invest Now', 'طلب استثمار'),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primaryContainer,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pushNamed(
                          AqariRouteNames.schedulePropertyViewing,
                        ),
                        icon: const Icon(Icons.calendar_month, size: 17),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tr(
                              'Book VIP Viewing',
                              'حجز معاينة',
                            ),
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

class _IconSpec extends StatelessWidget {
  final IconData icon;
  final String label;
  const _IconSpec({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AqariColors.secondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: AqariTypography.labelMd.copyWith(
            color: AqariColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String title;
  final String value;
  final String footerLeft;
  final String footerRight;
  final IconData icon;

  const _MetricBox({
    required this.title,
    required this.value,
    required this.footerLeft,
    required this.footerRight,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                    fontSize: 9,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 16, color: AqariColors.secondary),
            ],
          ),
          Text(
            value,
            style: AqariTypography.headlineSm.copyWith(
              color: AqariColors.primaryContainer,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  footerLeft,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.emeraldText,
                    fontSize: 9,
                  ),
                ),
                Text(
                  footerRight,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RowStrip extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _RowStrip({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AqariTypography.bodySm.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: AqariTypography.labelLg.copyWith(
              color: valueColor ?? AqariColors.primaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskLine extends StatelessWidget {
  final String title;
  final String sub;
  final String badge;
  final bool isEmerald;

  const _RiskLine({
    required this.title,
    required this.sub,
    required this.badge,
    required this.isEmerald,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isEmerald
                  ? AqariColors.emeraldText
                  : AqariColors.secondary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.primaryContainer,
                  ),
                ),
                Text(
                  sub,
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isEmerald
                  ? AqariColors.tertiaryContainer
                  : AqariColors.secondaryContainer,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badge,
              style: AqariTypography.labelSm.copyWith(
                color: isEmerald
                    ? AqariColors.tertiaryFixed
                    : AqariColors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThesisBullet extends StatelessWidget {
  final String title;
  final String body;
  const _ThesisBullet({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check,
          size: 16,
          color: AqariColors.secondaryFixed,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AqariTypography.bodySm.copyWith(
                color: Colors.white.withValues(alpha: 0.88),
              ),
              children: [
                TextSpan(
                  text: title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                TextSpan(text: body),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
