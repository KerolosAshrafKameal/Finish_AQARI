import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class InvestorDashboardScreen extends StatefulWidget {
  const InvestorDashboardScreen({super.key});

  @override
  State<InvestorDashboardScreen> createState() =>
      _InvestorDashboardScreenState();
}

class _InvestorDashboardScreenState extends State<InvestorDashboardScreen> {
  String _timeFilter = '1Y';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    AqariAppState.instance.addListener(_onStateChanged);
    Future.microtask(() => AqariSupabaseService.instance.loadCatalogAndUserData());
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AqariAppState.instance.removeListener(_onStateChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _runSearch() {
    AqariAppState.instance.setSearchQuery(_searchCtrl.text);
    Navigator.of(context).pushNamed(AqariRouteNames.searchResults);
  }

  (String val, String gain) get _chartSummary => switch (_timeFilter) {
    '1M' => (tr('48.25M EGP', '48.25م ج.م'), tr('+2.1% Monthly', '+2.1% شهرياً')),
    '3M' => (tr('48.25M EGP', '48.25م ج.م'), tr('+6.4% 3M Gain', '+6.4% ربح 3 شهور')),
    '6M' => (tr('48.25M EGP', '48.25م ج.م'), tr('+13.8% 6M Gain', '+13.8% ربح 6 شهور')),
    'All' => (tr('48.25M EGP', '48.25م ج.م'), tr('+41.6% All-Time', '+41.6% إجمالي تاريخي')),
    _ => (tr('48.25M EGP', '48.25م ج.م'), tr('+25.3% Total Gain', '+25.3% إجمالي الربح')),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: Column(
        children: [
          // Top Header Shell
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
            color: AqariColors.surface.withValues(alpha: 0.94),
            child: SafeArea(
              bottom: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                tr('AQARI', 'عقاري'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tr('INVESTOR', 'مستثمر'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Flexible(
                              child: Builder(
                                builder: (_) {
                                  final fn = AqariAppState.instance.firstName;
                                  return Text(
                                    fn.isNotEmpty
                                        ? tr('Welcome, $fn', 'مرحباً، $fn')
                                        : tr('Welcome', 'مرحباً'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AqariColors.secondaryContainer
                                      .withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr('INVESTOR ▾', 'مستثمر ▾'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.secondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const AqariProfileAvatar(radius: 15),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                tr('Investor Dashboard', 'لوحة المستثمر'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.verified,
                              size: 18,
                              color: AqariColors.secondary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 24,
                          height: 24,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Persona Switch Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundColor: AqariColors.primaryContainer,
                              child: const Icon(
                                Icons.account_balance,
                                size: 17,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(
                                      'REGISTERED ROLE • ${AqariAppState.instance.roleDisplayTitle.toUpperCase()}',
                                      'الدور المسجل • ${AqariAppState.instance.roleDisplayTitle}',
                                    ),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.secondary,
                                    ),
                                  ),
                                  Text(
                                    tr(
                                      '${AqariAppState.instance.displayName} (Private Portfolio)',
                                      '${AqariAppState.instance.displayName} (محفظة خاصة)',
                                    ),
                                    style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.lock_outline,
                                    size: 14,
                                    color: AqariColors.secondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    tr('Locked', 'مقفل'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.primary,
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

                  // Search + Filter + AI Prediction Bar
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _runSearch,
                                child: const Icon(
                                  Icons.search,
                                  size: 18,
                                  color: AqariColors.primaryContainer,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: TextField(
                                  controller: _searchCtrl,
                                  onSubmitted: (_) => _runSearch(),
                                  textInputAction: TextInputAction.search,
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    hintText: tr(
                                      'Search deals, ROI...',
                                      'ابحث عن فرص...',
                                    ),
                                    hintStyle: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.outline,
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: _runSearch,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AqariColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    tr('Search', 'بحث'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.advancedFilters),
                        child: Container(
                          width: 44,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AqariColors.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.tune,
                            color: AqariColors.secondaryFixed,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.aiPricePrediction),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: AqariColors.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 16,
                                color: AqariColors.secondaryFixed,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                tr('AI Prediction', 'توقع السعر'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 2x2 Financial KPI Grid
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tr(
                            'PORTFOLIO VALUATION & YIELD',
                            'تقييم المحفظة والعوائد',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tr('Demonstration Ledger', 'سجل تجريبي'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 4 : 2;
                      return GridView.builder(
                        itemCount: 4,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 86,
                        ),
                        itemBuilder: (_, i) => [
                          _InvKpiCard(
                            icon: Icons.domain,
                            badge: '+12.4%',
                            label: tr('Portfolio Value', 'قيمة المحفظة'),
                            value: tr('48.25M EGP', '48.25م ج.م'),
                            darkIcon: true,
                          ),
                          _InvKpiCard(
                            icon: Icons.account_balance_wallet_outlined,
                            badge: AqariAppState.instance.myInvestments.isNotEmpty
                                ? tr(
                                    '${AqariAppState.instance.myInvestments.length} DB Requests',
                                    '${AqariAppState.instance.myInvestments.length} طلبات مسجلة',
                                  )
                                : tr('Cost Basis', 'تكلفة الشراء'),
                            label: tr('Capital Invested', 'رأس المال المستثمر'),
                            value: () {
                              final liveActiveSum = AqariAppState
                                  .instance
                                  .myInvestments
                                  .where((iv) =>
                                      iv['status'] == 'active' ||
                                      iv['status'] == 'completed')
                                  .fold<double>(
                                    0,
                                    (sum, iv) =>
                                        sum +
                                        ((iv['amount_invested'] as num?)
                                                ?.toDouble() ??
                                            0),
                                  );
                              final totalM = 38.50 + (liveActiveSum / 1000000);
                              return tr(
                                '${totalM.toStringAsFixed(2)}M EGP',
                                '${totalM.toStringAsFixed(2)}م ج.م',
                              );
                            }(),
                          ),
                          _InvKpiCard(
                            icon: Icons.payments_outlined,
                            badge: tr('8.52% Yield', '8.52% عائد'),
                            label: tr('Annual Gross Rent', 'الإيجار السنوي'),
                            value: tr('3.28M EGP/yr', '3.28م ج.م/سنة'),
                          ),
                          _InvKpiCard(
                            icon: Icons.vpn_key_outlined,
                            badge: tr('3 Units', '3 وحدات'),
                            label: tr('Asset Status', 'حالة الأصول'),
                            value: tr(
                              '2 Leased • 1 Delivery',
                              '2 مؤجرة • 1 قيد التسليم',
                            ),
                          ),
                        ][i],
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Portfolio Performance Chart Card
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Portfolio Performance', 'أداء المحفظة'),
                                    style: AqariTypography.labelLg.copyWith(
                                      color: AqariColors.primary,
                                    ),
                                  ),
                                  Text(
                                    tr(
                                      'Historical market value vs. cost baseline',
                                      'القيمة السوقية التاريخية مقابل التكلفة',
                                    ),
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                children: ['1M', '3M', '6M', '1Y', 'All']
                                    .map(
                                      (t) => GestureDetector(
                                        onTap: () =>
                                            setState(() => _timeFilter = t),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _timeFilter == t
                                                ? AqariColors.primary
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            t,
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color: _timeFilter == t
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
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  tr(
                                    'Nov 2024 Valuation: ${_chartSummary.$1}',
                                    'تقييم نوفمبر 2024: ${_chartSummary.$1}',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _chartSummary.$2,
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.emeraldText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 110,
                          width: double.infinity,
                          child: CustomPaint(painter: _PerformancePainter()),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                tr(
                                  '— Market Value   --- Invested Capital',
                                  '— القيمة السوقية   --- رأس المال المستثمر',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              tr('Updated Today', 'محدّث اليوم'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tr(
                            'Values represent automated valuations based on recent compound registry transactions. Past appreciation does not guarantee future capital yield.',
                            'تمثل القيم تقييمات آلية مبنية على أحدث معاملات الكمبوندات الموثقة، والأداء السابق لا يضمن عوائد مستقبلية.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.outline,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // My Assets Horizontal Carousel
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                tr('My Assets', 'أصولي'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.secondaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('3 Active', '3 نشطة'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushNamed(
                          AqariRouteNames.myInvestmentPortfolio,
                        ),
                        child: Text(
                          tr('Manage Portfolio →', 'إدارة المحفظة ←'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 292,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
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
                            final statusLabel = switch (st) {
                              'active' => tr('Active & Approved ✓', 'نشط ومعتمد ✓'),
                              'completed' => tr('Completed ✓', 'مكتمل ✓'),
                              'cancelled' || 'rejected' => tr('Declined', 'مرفوض'),
                              _ => tr('Pending Admin', 'بانتظار الأدمن'),
                            };
                            return _AssetCard(
                              region: tr('AQARI Live DB', 'قاعدة بيانات عقاري'),
                              status: statusLabel,
                              title: tr(titleEn, titleAr),
                              sub: tr(
                                '${uMap?['unit_type'] ?? 'Property'} • Request #${iv['investment_id'] ?? ''}',
                                '${uMap?['unit_type'] ?? 'عقار'} • طلب #${iv['investment_id'] ?? ''}',
                              ),
                              invested: tr(
                                '${amt.round()} EGP',
                                '${amt.round()} ج.م',
                              ),
                              current: tr(
                                '${cur.round()} EGP',
                                '${cur.round()} ج.م',
                              ),
                              yieldTxt: tr('12.0% Est. ROI', '12.0% عائد متوقع'),
                            );
                          }(),
                          const SizedBox(width: 12),
                        ],
                        _AssetCard(
                          region: tr('Sheikh Zayed, Giza', 'الشيخ زايد، الجيزة'),
                          status: tr('Leased (140k/mo)', 'مؤجرة (140ألف/شهر)'),
                          title: tr(
                            'Cairo Gate Penthouse P802',
                            'بنتهاوس كايرو جيت P802',
                          ),
                          sub: tr(
                            'Penthouse • 285 m² • Emaar Misr',
                            'بنتهاوس • 285 م² • إعمار مصر',
                          ),
                          invested: tr('16.80M EGP', '16.80م ج.م'),
                          current: tr(
                            '19.40M EGP (+15.5%)',
                            '19.40م ج.م (+15.5%)',
                          ),
                          yieldTxt: tr('8.7% / Year', '8.7% / سنة'),
                        ),
                        const SizedBox(width: 12),
                        _AssetCard(
                          region: tr(
                            'First Settlement, New Cairo',
                            'التجمع الأول، القاهرة الجديدة',
                          ),
                          status: tr('Leased (115k/mo)', 'مؤجرة (115ألف/شهر)'),
                          title: tr(
                            'Swan Lake Townhouse V14',
                            'تاون هاوس سوان ليك V14',
                          ),
                          sub: tr(
                            'Townhouse • 220 m² • Hassan Allam',
                            'تاون هاوس • 220 م² • حسن علام',
                          ),
                          invested: tr('14.20M EGP', '14.20م ج.م'),
                          current: tr(
                            '16.90M EGP (+19.0%)',
                            '16.90م ج.م (+19.0%)',
                          ),
                          yieldTxt: tr('8.1% / Year', '8.1% / سنة'),
                        ),
                        const SizedBox(width: 12),
                        _AssetCard(
                          region: tr(
                            'Golden Square, New Cairo',
                            'المربع الذهبي، القاهرة الجديدة',
                          ),
                          status: tr('Handover Q2 2025', 'تسليم الربع 2 2025'),
                          title: tr(
                            'Mivida Executive Twin House',
                            'توين هاوس ميفيدا التنفيذي',
                          ),
                          sub: tr(
                            'Twin House • 290 m² • 60% Paid',
                            'توين هاوس • 290 م² • مدفوع 60%',
                          ),
                          invested: tr('7.50M EGP', '7.50م ج.م'),
                          current: tr('11.95M EGP', '11.95م ج.م'),
                          yieldTxt: tr('9.2% Post-Delivery', '9.2% بعد الاستلام'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // AI Deal Sourcing
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tr('AI Deal Sourcing', 'فرص الذكاء الاصطناعي'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushNamed(
                          AqariRouteNames.explore,
                        ),
                        child: Text(
                          tr('Explore 24 Deals →', 'استكشف 24 فرصة ←'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _DealOpportunityCard(
                    tag: tr('8.8% Below Market Comps', 'أقل بـ 8.8% من السوق'),
                    loc: tr('Sidi Abdel Rahman', 'سيدي عبد الرحمن'),
                    title: tr(
                      'Marassi Marina Waterfront Suite',
                      'جناح مراسي مارينا البحري',
                    ),
                    sub: tr(
                      '142 m² • 2 Bed • Prime Short-Term Rental Demand',
                      '142 م² • غرفتين • طلب إيجار سياحي مرتفع',
                    ),
                    price: tr('13,500,000 EGP', '13,500,000 ج.م'),
                    valNote: tr(
                      'Algorithmic Valuation: 14.80M EGP',
                      'التقييم الذكي: 14.80م ج.م',
                    ),
                    equityNote: tr('+1.3M Instant Equity', '+1.3م ربح فوري'),
                    yieldVal: tr('11.2% / yr', '11.2% / سنة'),
                    roiVal: '+64.5%',
                  ),
                  const SizedBox(height: 12),
                  _DealOpportunityCard(
                    tag: tr('Commercial Inflation Hedge', 'تحوط تجاري ضد التضخم'),
                    loc: tr('New Administrative Capital', 'العاصمة الإدارية الجديدة'),
                    title: tr(
                      'Iconic Tower Serviced Executive Office',
                      'مكتب تنفيذي مخدوم بالبرج الأيقوني',
                    ),
                    sub: tr(
                      '95 m² • Grade-A CBD Commercial • 9-Yr Corporate Lease',
                      '95 م² • تجاري فئة A • عقد إيجار شركات 9 سنوات',
                    ),
                    price: tr('9,200,000 EGP', '9,200,000 ج.م'),
                    valNote: tr(
                      'Comps Reference: 9.90M EGP',
                      'مرجع السوق: 9.90م ج.م',
                    ),
                    equityNote: tr('Guaranteed Leaseback', 'عائد إيجاري مضمون'),
                    yieldVal: tr('12.8% Fixed', '12.8% ثابت'),
                    roiVal: '+78.0%',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'AI valuations and yield projections are algorithmic models derived from CBE baseline inflation rates and compound transaction registries.',
                      'تعتمد التقييمات وتوقعات العائد بالذكاء الاصطناعي على نماذج تحليلية مستمدة من معدلات التضخم وسجلات معاملات الكمبوندات.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.outline,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Investor Toolset (6 compact icon+label tiles)
                  Text(
                    tr('Investor Toolset', 'أدوات المستثمر'),
                    style: AqariTypography.headlineSm.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 3 : 2;
                      final tiles = [
                        _ToolsetTile(
                          icon: Icons.calculate_outlined,
                          label: tr('Calculate ROI', 'حساب العائد ROI'),
                          onTap: () => Navigator.of(context).pushNamed(
                            AqariRouteNames.roiCalculator,
                          ),
                        ),
                        _ToolsetTile(
                          icon: Icons.percent,
                          label: tr('Rental Yield', 'عائد الإيجار'),
                          onTap: () => Navigator.of(context).pushNamed(
                            AqariRouteNames.rentalYieldCalculator,
                          ),
                        ),
                        _ToolsetTile(
                          icon: Icons.explore_outlined,
                          label: tr('Off-Plan Hub', 'مركز المشروعات'),
                          onTap: () => Navigator.of(context).pushNamed(
                            AqariRouteNames.explore,
                          ),
                        ),
                        _ToolsetTile(
                          icon: Icons.folder_special_outlined,
                          label: tr('Full Ledger', 'السجل الكامل'),
                          onTap: () => Navigator.of(context).pushNamed(
                            AqariRouteNames.portfolioFinancialHistory,
                          ),
                        ),
                        _ToolsetTile(
                          icon: Icons.balance_outlined,
                          label: tr('Compare Comps', 'مقارنة الفرص'),
                          onTap: () => Navigator.of(context).pushNamed(
                            AqariRouteNames.investmentAnalysisComparison,
                          ),
                        ),
                        _ToolsetTile(
                          icon: Icons.psychology_outlined,
                          label: tr('AI Advisor', 'المستشار الذكي'),
                          dark: true,
                          onTap: () => Navigator.of(context).pushNamed(
                            AqariRouteNames.aqariAiChatbot,
                          ),
                        ),
                      ];
                      return GridView.builder(
                        itemCount: tiles.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          mainAxisExtent: 54,
                        ),
                        itemBuilder: (_, i) => tiles[i],
                      );
                    },
                  ),
                  const SizedBox(height: 18),

                  // Market Telemetry
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tr('Market Telemetry', 'مؤشرات السوق'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tr('Q4 2024', 'الربع 4 2024'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _TelemetryItem(
                    icon: Icons.query_stats,
                    title: tr(
                      'West Cairo Valuation Spread',
                      'فارق تقييمات غرب القاهرة',
                    ),
                    body: tr(
                      'Asking prices in Sheikh Zayed expansion compounds currently trail projected completion comps by 6.2%.',
                      'الأسعار المعروضة في توسعات الشيخ زايد أقل حالياً بنسبة 6.2% عن القيمة المتوقعة عند التسليم.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _TelemetryItem(
                    icon: Icons.waves,
                    title: tr(
                      'Coastal Short-Term Rental Surge',
                      'طفرة الإيجارات الساحلية',
                    ),
                    body: tr(
                      'North Coast luxury chalets recorded a +18.4% YoY yield rise driven by extended summer booking windows.',
                      'سجلت شاليهات الساحل الشمالي ارتفاعاً في العائد بنسبة +18.4% سنوياً مع امتداد موسم الحجز الصيفي.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _TelemetryItem(
                    icon: Icons.track_changes,
                    title: tr(
                      'Capital Allocation Alert',
                      'تنبيه توزيع رأس المال',
                    ),
                    body: tr(
                      '4 newly registered commercial launches in New Cairo match your 10M–15M EGP ticket size.',
                      '4 مشروعات تجارية جديدة في القاهرة الجديدة تطابق ميزانيتك من 10م إلى 15م ج.م.',
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Recent Activity Feed
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tr('Recent Activity', 'النشاط الأخير'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushNamed(
                          AqariRouteNames.portfolioFinancialHistory,
                        ),
                        child: Text(
                          tr('View History →', 'عرض السجل ←'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        _ActivityRow(
                          icon: Icons.calculate_outlined,
                          goldBg: true,
                          title: tr(
                            'Analyzed Marassi Marina Waterfront Suite',
                            'تحليل جدوى جناح مراسي مارينا البحري',
                          ),
                          subtitle: tr(
                            'Feasibility result: 11.2% Net Rental Yield • 2h ago',
                            'نتيجة الدراسة: صافي عائد إيجار 11.2% • منذ ساعتين',
                          ),
                        ),
                        const SizedBox(height: 12),
                        _ActivityRow(
                          icon: Icons.add_home_work_outlined,
                          title: tr(
                            'Appraised Cairo Gate Penthouse P802',
                            'تحديث تقييم بنتهاوس كايرو جيت P802',
                          ),
                          subtitle: tr(
                            'Automated valuation jumped to 19.4M EGP • Yesterday',
                            'ارتفع التقييم الآلي إلى 19.4م ج.م • أمس',
                          ),
                        ),
                        const SizedBox(height: 12),
                        _ActivityRow(
                          icon: Icons.compare_arrows,
                          title: tr(
                            'Compared East vs West Cairo Luxury Indices',
                            'مقارنة مؤشرات شرق وغرب القاهرة الفاخرة',
                          ),
                          subtitle: tr(
                            'New Cairo 5-Yr Growth outpaced Zayed by 3.2% • 3d ago',
                            'نمو القاهرة الجديدة خلال 5 سنوات سبق زايد بنسبة 3.2% • منذ 3 أيام',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Investor Bottom Nav (Dashboard active = 1)
          const AqariBottomNav(currentIndex: 1, investorMode: true),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool goldBg;

  const _ActivityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.goldBg = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: goldBg
              ? AqariColors.secondaryContainer.withValues(alpha: 0.55)
              : AqariColors.surfaceContainerHigh,
          child: Icon(
            icon,
            size: 16,
            color: goldBg ? AqariColors.secondary : AqariColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AqariTypography.labelMd.copyWith(
                  color: AqariColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InvKpiCard extends StatelessWidget {
  final IconData icon;
  final String badge;
  final String label;
  final String value;
  final bool darkIcon;

  const _InvKpiCard({
    required this.icon,
    required this.badge,
    required this.label,
    required this.value,
    this.darkIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: darkIcon
                      ? AqariColors.primaryContainer
                      : AqariColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  icon,
                  size: 14,
                  color: darkIcon ? Colors.white : AqariColors.secondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: badge.contains('+') ||
                            badge.contains('Yield') ||
                            badge.contains('عائد')
                        ? AqariColors.emeraldBg
                        : AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AqariTypography.labelSm.copyWith(
                      color: badge.contains('+') ||
                              badge.contains('Yield') ||
                              badge.contains('عائد')
                          ? AqariColors.emeraldText
                          : AqariColors.onSurfaceVariant,
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AqariTypography.labelLg.copyWith(
              color: AqariColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  final String region;
  final String status;
  final String title;
  final String sub;
  final String invested;
  final String current;
  final String yieldTxt;

  const _AssetCard({
    required this.region,
    required this.status,
    required this.title,
    required this.sub,
    required this.invested,
    required this.current,
    required this.yieldTxt,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(
        AqariRouteNames.portfolioPropertyDetails,
      ),
      child: Container(
        width: 270,
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AqariPropertyImage(
                unitId: title.hashCode,
                unitType: title,
                title: '$title $region',
                width: 270,
                height: 120,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    region,
                    style: AqariTypography.labelSm.copyWith(
                      color: Colors.white,
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLowest.withValues(
                      alpha: 0.92,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.emeraldText,
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  sub,
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              tr('Original Invested', 'رأس المال الأساسي'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              invested,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              tr('Current Valuation', 'التقييم الحالي'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              current,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.emeraldText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              tr('Net Annual Yield', 'صافي العائد السنوي'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              yieldTxt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tr('View Asset Ledger ›', 'عرض سجل الأصل ‹'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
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

class _DealOpportunityCard extends StatelessWidget {
  final String tag;
  final String loc;
  final String title;
  final String sub;
  final String price;
  final String valNote;
  final String equityNote;
  final String yieldVal;
  final String roiVal;

  const _DealOpportunityCard({
    required this.tag,
    required this.loc,
    required this.title,
    required this.sub,
    required this.price,
    required this.valNote,
    required this.equityNote,
    required this.yieldVal,
    required this.roiVal,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tag,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  loc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: AqariTypography.headlineSm.copyWith(
              color: AqariColors.primary,
            ),
          ),
          Text(
            sub,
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
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        tr('Asking Price', 'السعر المطلوب'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      price,
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const LinearProgressIndicator(
                    value: 0.85,
                    minHeight: 7,
                    backgroundColor: AqariColors.surfaceContainerHigh,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AqariColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        valNote,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.outline,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        equityNote,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.emeraldText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        tr('Est. Net Yield', 'صافي العائد المتوقع'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        yieldVal,
                        style: AqariTypography.labelLg.copyWith(
                          color: AqariColors.emeraldText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        tr('Projected 5-Yr ROI', 'العائد المتوقع خلال 5 سنوات'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        roiVal,
                        style: AqariTypography.labelLg.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AqariColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(context).pushNamed(
                AqariRouteNames.investmentPropertyAnalysis,
              ),
              icon: const Icon(Icons.calculate_outlined, size: 17),
              label: Text(
                tr('Run Investment Feasibility', 'تشغيل دراسة الجدوى الاستثمارية'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolsetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool dark;
  final VoidCallback? onTap;
  const _ToolsetTile({
    required this.icon,
    required this.label,
    this.dark = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: dark
                  ? AqariColors.primaryContainer
                  : AqariColors.secondaryContainer.withValues(alpha: 0.45),
              child: Icon(
                icon,
                size: 16,
                color: dark ? Colors.white : AqariColors.secondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _TelemetryItem({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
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
            child: Icon(icon, size: 17, color: AqariColors.secondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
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

class _PerformancePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AqariColors.surfaceContainerHigh
      ..strokeWidth = 1;
    for (final f in [0.15, 0.45, 0.78]) {
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        gridPaint,
      );
    }

    // Capital baseline
    canvas.drawLine(
      Offset(0, size.height * 0.7),
      Offset(size.width, size.height * 0.7),
      Paint()
        ..color = AqariColors.outline.withValues(alpha: 0.6)
        ..strokeWidth = 1.4,
    );

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.6,
        size.width * 0.55,
        size.height * 0.45,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.25,
        size.width,
        size.height * 0.14,
      );

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fill,
      Paint()..color = AqariColors.secondary.withValues(alpha: 0.14),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AqariColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(size.width, size.height * 0.14),
      4.5,
      Paint()..color = AqariColors.primaryContainer,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
