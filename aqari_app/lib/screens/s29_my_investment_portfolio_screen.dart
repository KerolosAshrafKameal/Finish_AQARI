import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class MyInvestmentPortfolioScreen extends StatefulWidget {
  const MyInvestmentPortfolioScreen({super.key});

  @override
  State<MyInvestmentPortfolioScreen> createState() =>
      _MyInvestmentPortfolioScreenState();
}

class _MyInvestmentPortfolioScreenState
    extends State<MyInvestmentPortfolioScreen> {
  String _selectedRange = '1Y';

  @override
  void initState() {
    super.initState();
    AqariAppState.instance.addListener(_onStateChanged);
    Future.microtask(
      () => AqariSupabaseService.instance.loadCatalogAndUserData(),
    );
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AqariAppState.instance.removeListener(_onStateChanged);
    super.dispose();
  }

  String _rangeLabel(String key) {
    switch (key) {
      case '1M':
        return tr('1M', '1ش');
      case '3M':
        return tr('3M', '3ش');
      case '6M':
        return tr('6M', '6ش');
      case '1Y':
        return tr('1Y', '1س');
      case 'All':
        return tr('All', 'الكل');
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: Row(
          children: [
            Text(
              tr('AQARI', 'عقاري'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '|',
              style: TextStyle(color: AqariColors.outlineVariant),
            ),
            const SizedBox(width: 8),
            Text(
              tr('Portfolio', 'المحفظة'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.onSurface,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AqariColors.secondaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tr('INVESTOR', 'مستثمر'),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onSecondaryFixed,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(
              AqariRouteNames.notificationsCenter,
            ),
            icon: const Icon(
              Icons.notifications_none,
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tr(
                            '● INVESTOR PORTFOLIO MANAGEMENT • ACTIVE HOLDINGS',
                            '● إدارة محفظة المستثمر • الأصول النشطة',
                          ),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      Text(
                        tr('EGP', 'ج.م'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.fact_check_outlined,
                          size: 16,
                          color: AqariColors.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tr(
                              'Audited Demonstration Ledger: Distinguishing recorded escrow statements from algorithmic market valuations.',
                              'سجل استعراضي مدقَّق: يفصل بين كشوف الضمان المسجّلة والتقييمات السوقية الخوارزمية.',
                            ),
                            style: AqariTypography.bodySm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Primary Portfolio Hero Card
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr('TOTAL PORTFOLIO VALUE', 'إجمالي قيمة المحفظة'),
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.onPrimaryContainer,
                              ),
                            ),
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
                                tr('↗ +12.4% YoY', '↗ +12.4% سنوياً'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.tertiaryFixed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              tr('48.25M', '48.25 مليون'),
                              style: AqariTypography.headlineXl.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              tr('EGP', 'ج.م'),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.secondaryFixed,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('INVESTED BASIS', 'رأس المال المستثمر'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onPrimaryContainer,
                                    ),
                                  ),
                                  Text(
                                    tr('38.50M EGP', '38.50 مليون ج.م'),
                                    style: AqariTypography.headlineSm.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('CAPITAL GROWTH', 'نمو رأس المال'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onPrimaryContainer,
                                    ),
                                  ),
                                  Text(
                                    tr('+9.75M (+25.3%)', '+9.75 مليون (+25.3%)'),
                                    style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.tertiaryFixed,
                                      fontSize: 16,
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
                  const SizedBox(height: 12),

                  // 2 Secondary Metric Cards
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('Annual Net Yield', 'صافي العائد السنوي'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                tr('3.06M EGP', '3.06 مليون ج.م'),
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                tr(
                                  'Gross: 3.48M • OPEX: 420K',
                                  'الإجمالي: 3.48م • المصروفات: 420أ',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('Assets Managed', 'الأصول المُدارة'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                tr('3 Properties', '3 عقارات'),
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                tr(
                                  '2 Leased • 1 In Build',
                                  '2 مؤجران • 1 قيد الإنشاء',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.secondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Value Trajectory Chart
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr('Value Trajectory', 'مسار نمو القيمة'),
                                  style: AqariTypography.headlineSm.copyWith(
                                    color: AqariColors.onSurface,
                                  ),
                                ),
                                Text(
                                  tr(
                                    'Nov 2024 Valuation: 48.25M EGP',
                                    'تقييم نوفمبر 2024: 48.25 مليون ج.م',
                                  ),
                                  style: AqariTypography.bodySm.copyWith(
                                    color: AqariColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                children: ['1M', '3M', '6M', '1Y', 'All']
                                    .map(
                                      (r) => GestureDetector(
                                        onTap: () =>
                                            setState(() => _selectedRange = r),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _selectedRange == r
                                                ? AqariColors.primaryContainer
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            _rangeLabel(r),
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color: _selectedRange == r
                                                      ? Colors.white
                                                      : AqariColors
                                                            .onSurfaceVariant,
                                                  fontSize: 9,
                                                ),
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 108,
                          width: double.infinity,
                          child: CustomPaint(painter: _TrajectoryPainter()),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(
                                '● Market Valuation (48.25M)',
                                '● التقييم السوقي (48.25م)',
                              ),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              tr(
                                '— Capital Basis (38.50M)',
                                '— أساس رأس المال (38.50م)',
                              ),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Allocation Spread
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr('Allocation Spread', 'توزيع المحفظة'),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.onSurface,
                              ),
                            ),
                            Text(
                              tr('Diversified', 'متنوعة'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 35,
                                child: Container(
                                  height: 10,
                                  color: AqariColors.primaryContainer,
                                ),
                              ),
                              Expanded(
                                flex: 29,
                                child: Container(
                                  height: 10,
                                  color: AqariColors.secondary,
                                ),
                              ),
                              Expanded(
                                flex: 20,
                                child: Container(
                                  height: 10,
                                  color: AqariColors.secondaryFixedDim,
                                ),
                              ),
                              Expanded(
                                flex: 16,
                                child: Container(
                                  height: 10,
                                  color: AqariColors.tertiaryFixedDim,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 2.5,
                          children: [
                            _AllocBox(
                              color: AqariColors.primaryContainer,
                              title: tr('Penthouses', 'بنتهاوس'),
                              sub: tr('34.8% • 16.80M', '34.8% • 16.80م'),
                            ),
                            _AllocBox(
                              color: AqariColors.secondary,
                              title: tr('Townhouses', 'تاون هاوس'),
                              sub: tr('29.4% • 14.20M', '29.4% • 14.20م'),
                            ),
                            _AllocBox(
                              color: AqariColors.secondaryFixedDim,
                              title: tr('Commercial', 'تجاري'),
                              sub: tr('20.3% • 9.75M', '20.3% • 9.75م'),
                            ),
                            _AllocBox(
                              color: AqariColors.tertiaryFixedDim,
                              title: tr('Off-Plan Build', 'تحت الإنشاء'),
                              sub: tr('15.5% • 7.50M', '15.5% • 7.50م'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _GeoChip(tr('New Cairo (45%)', 'القاهرة الجديدة (45%)')),
                            _GeoChip(tr('Sheikh Zayed (35%)', 'الشيخ زايد (35%)')),
                            _GeoChip(tr('NAC CBD (20%)', 'العاصمة الإدارية (20%)')),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Active Holdings (3)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr(
                          'Active Holdings (${3 + AqariAppState.instance.myInvestments.length})',
                          'الأصول النشطة (${3 + AqariAppState.instance.myInvestments.length})',
                        ),
                        style: AqariTypography.headlineSm.copyWith(
                          color: AqariColors.onSurface,
                        ),
                      ),
                      Text(
                        tr('Sort by Yield ▾', 'ترتيب حسب العائد ▾'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final iv in AqariAppState.instance.myInvestments) ...[
                    () {
                      final st = (iv['status'] ?? 'pending').toString();
                      final uMap = iv['units'] as Map?;
                      final titleEn = (uMap?['title'] ??
                              'Investment #${iv['investment_id'] ?? ''}')
                          .toString();
                      final titleAr = (uMap?['title_ar'] ??
                              uMap?['title'] ??
                              'استثمار #${iv['investment_id'] ?? ''}')
                          .toString();
                      final amt =
                          (iv['amount_invested'] as num?)?.toDouble() ?? 0;
                      final cur =
                          (iv['current_valuation'] as num?)?.toDouble() ??
                              (amt * 1.12);
                      final profit =
                          (iv['profit_amount'] as num?)?.toDouble() ?? 0;
                      final badgeTxt = switch (st) {
                        'active' => tr('✓ Admin Approved', '✓ معتمد من الأدمن'),
                        'completed' => tr('✓ Completed', '✓ مكتمل'),
                        'cancelled' || 'rejected' => tr('✕ Declined', '✕ مرفوض'),
                        _ => tr('⏳ Pending Admin Review', '⏳ بانتظار مراجعة الأدمن'),
                      };
                      final statusTxt = switch (st) {
                        'active' => tr('Active', 'نشط ومعتمد'),
                        'completed' => tr('Completed', 'مكتمل'),
                        'cancelled' || 'rejected' => tr('Declined', 'مرفوض'),
                        _ => tr('Pending', 'قيد المراجعة'),
                      };
                      return _HoldingCard(
                        badge: badgeTxt,
                        status: statusTxt,
                        loc: tr(
                          '${uMap?['unit_type'] ?? 'Property'} • Request #${iv['investment_id'] ?? ''}',
                          '${uMap?['unit_type'] ?? 'عقار'} • طلب #${iv['investment_id'] ?? ''}',
                        ),
                        title: tr(titleEn, titleAr),
                        purchasePrice: tr(
                          '${amt.round()} EGP',
                          '${amt.round()} ج.م',
                        ),
                        currentVal: tr(
                          '${cur.round()} EGP',
                          '${cur.round()} ج.م',
                        ),
                        rent: profit > 0
                            ? tr('${profit.round()} EGP profit', '${profit.round()} ج.م ربح')
                            : tr('Live DB Synced', 'متزامن مع قاعدة البيانات'),
                        yieldStr: tr('12.0% Est. Yield', '12.0% عائد متوقع'),
                        due: statusTxt,
                      );
                    }(),
                    const SizedBox(height: 12),
                  ],
                  _HoldingCard(
                    badge: tr('✓ AQARI Escrow Verified', '✓ موثّق عبر ضمان عقاري'),
                    status: tr('Leased', 'مؤجّر'),
                    loc: tr('Sheikh Zayed • 285 m²', 'الشيخ زايد • 285 م²'),
                    title: tr('Cairo Gate Luxury Penthouse P802', 'بنتهاوس فاخر كايرو جيت P802'),
                    purchasePrice: tr('16.80M EGP', '16.80 مليون ج.م'),
                    currentVal: tr('19.40M +15.5%', '19.40م +15.5%'),
                    rent: tr('140,000 EGP/mo', '140,000 ج.م/شهر'),
                    yieldStr: tr('8.75% Net Yield', '8.75% صافي العائد'),
                    due: tr('Next Due: Dec 01', 'الاستحقاق: 01 ديسمبر'),
                  ),
                  const SizedBox(height: 12),
                  _HoldingCard(
                    badge: tr('Unverified Deed', 'صك غير موثّق بعد'),
                    status: tr('Leased', 'مؤجّر'),
                    loc: tr('New Cairo • 220 m²', 'القاهرة الجديدة • 220 م²'),
                    title: tr('Swan Lake Lakefront Townhouse V14', 'تاون هاوس سوان ليك V14'),
                    purchasePrice: tr('14.20M EGP', '14.20 مليون ج.م'),
                    currentVal: tr('16.90M +19.0%', '16.90م +19.0%'),
                    rent: tr('115,000 EGP/mo', '115,000 ج.م/شهر'),
                    yieldStr: tr('8.32% Net Yield', '8.32% صافي العائد'),
                    due: tr('Exp: May 2026', 'ينتهي: مايو 2026'),
                  ),
                  const SizedBox(height: 12),
                  _HoldingCard(
                    badge: tr('✓ AQARI Escrow Verified', '✓ موثّق عبر ضمان عقاري'),
                    status: tr('Delivery Q2 2025', 'التسليم ر2 2025'),
                    loc: tr('New Cairo • 290 m²', 'القاهرة الجديدة • 290 م²'),
                    title: tr('Mivida Executive Twin House', 'توين هاوس تنفيذي بميفيدا'),
                    purchasePrice: tr('12.50M EGP', '12.50 مليون ج.م'),
                    currentVal: tr('11.95M Off-Plan', '11.95م تحت الإنشاء'),
                    rent: tr('Milestone 60%', 'نسبة الإنجاز 60%'),
                    yieldStr: tr('7.50M Paid / 5.00M Rem.', '7.50م مدفوع / 5.00م متبقي'),
                    due: tr('Due Jan 15, 2025', 'يستحق 15 يناير 2025'),
                  ),
                  const SizedBox(height: 16),

                  // Cashflow Realization
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Cashflow Realization', 'تحقيق التدفقات النقدية'),
                          style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.onSurface,
                          ),
                        ),
                        Text(
                          tr(
                            'Recorded Bank Deposits vs Projections',
                            'الإيداعات البنكية المسجّلة مقابل التوقعات',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AqariColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tr('Monthly Collection', 'التحصيل الشهري'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      tr('255,000 EGP', '255,000 ج.م'),
                                      style: AqariTypography.labelLg.copyWith(
                                        color: AqariColors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      tr('100% On-Time (Nov)', '100% في الموعد (نوفمبر)'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.emeraldText,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AqariColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tr('Annual Net Flow', 'صافي التدفق السنوي'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      tr('2.74M EGP', '2.74 مليون ج.م'),
                                      style: AqariTypography.labelLg.copyWith(
                                        color: AqariColors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      tr('After 320K OPEX/tax', 'بعد خصم 320أ مصروفات وضرائب'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                        fontSize: 9,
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

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.primaryContainer,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pushNamed(
                        AqariRouteNames.addPropertyToPortfolio,
                      ),
                      icon: const Icon(
                        Icons.add_home,
                        color: AqariColors.secondaryFixed,
                      ),
                      label: Text(
                        tr(
                          '+ Add Existing Property to Portfolio',
                          '+ إضافة عقار قائم إلى المحفظة',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Investor Bottom Nav
          const AqariBottomNav(currentIndex: 1, investorMode: true),
        ],
      ),
    );
  }
}

class _AllocBox extends StatelessWidget {
  final Color color;
  final String title;
  final String sub;
  const _AllocBox({
    required this.color,
    required this.title,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  sub,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                    fontSize: 10,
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

class _GeoChip extends StatelessWidget {
  final String label;
  const _GeoChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AqariTypography.labelSm.copyWith(color: AqariColors.onSurface),
      ),
    );
  }
}

class _HoldingCard extends StatelessWidget {
  final String badge;
  final String status;
  final String loc;
  final String title;
  final String purchasePrice;
  final String currentVal;
  final String rent;
  final String yieldStr;
  final String due;

  const _HoldingCard({
    required this.badge,
    required this.status,
    required this.loc,
    required this.title,
    required this.purchasePrice,
    required this.currentVal,
    required this.rent,
    required this.yieldStr,
    required this.due,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(
        AqariRouteNames.portfolioPropertyDetails,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
          Stack(
            children: [
              AqariPropertyImage(
                unitId: title.hashCode,
                unitType: title,
                title: title,
                width: double.infinity,
                height: 150,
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
                        AqariColors.primaryContainer.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLowest.withValues(
                      alpha: 0.92,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.primaryContainer,
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.tertiaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    status,
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.tertiaryFixed,
                      fontSize: 9,
                    ),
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
                      loc,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondaryFixed,
                      ),
                    ),
                    Text(
                      title,
                      style: AqariTypography.headlineSm.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('Purchase Price', 'سعر الشراء'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            purchasePrice,
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            tr('Est. Current Value', 'القيمة الحالية التقديرية'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            currentVal,
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.emeraldText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      rent,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      yieldStr,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.primary,
                      ),
                    ),
                    Text(
                      due,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondary,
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
    );
  }
}

class _TrajectoryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AqariColors.surfaceContainerHighest
      ..strokeWidth = 1;
    for (final f in [0.18, 0.5, 0.82]) {
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        gridPaint,
      );
    }

    final basis = Path()
      ..moveTo(0, size.height * 0.82)
      ..lineTo(size.width * 0.45, size.height * 0.72)
      ..lineTo(size.width, size.height * 0.72);
    canvas.drawPath(
      basis,
      Paint()
        ..color = AqariColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final curve = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.68,
        size.width * 0.52,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.28,
        size.width,
        size.height * 0.14,
      );
    canvas.drawPath(
      curve,
      Paint()
        ..color = AqariColors.primaryContainer
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(size.width, size.height * 0.14),
      4.5,
      Paint()..color = AqariColors.secondary,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
