import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class PortfolioFinancialHistoryScreen extends StatefulWidget {
  const PortfolioFinancialHistoryScreen({super.key});

  @override
  State<PortfolioFinancialHistoryScreen> createState() =>
      _PortfolioFinancialHistoryScreenState();
}

class _PortfolioFinancialHistoryScreenState
    extends State<PortfolioFinancialHistoryScreen> {
  String _selectedCat = 'All Categories';

  final List<String> _cats = const [
    'All Categories',
    'Rental Income',
    'Expenses',
    'Valuation',
    'Acquisition',
  ];

  @override
  Widget build(BuildContext context) {
    final entries = [
      {
        'cat': 'Rental Income',
        'icon': Icons.payments,
        'iconBg': const Color(0xFFE6F6F0),
        'iconFg': AqariColors.emeraldText,
        'title': tr(
          'Monthly Corporate Rent — Cairo Gate P802',
          'إيجار شهري للشركات — كايرو جيت P802',
        ),
        'sub': tr('Dec 01, 2024 • Rental Inflow', '01 ديسمبر 2024 • تدفق إيجاري'),
        'amt': '+140,000',
        'amtSub': tr('EGP', 'ج.م'),
        'amtColor': AqariColors.emeraldText,
        'badge': tr(
          'Verified Bank Deposit (CIB #TRX-99412)',
          'إيداع بنكي موثق (CIB #TRX-99412)',
        ),
        'note': tr(
          'Month 23 of corporate expat lease. 100% on-time payment.',
          'الشهر 23 من عقد إيجار الشركات. سداد منتظم 100%.',
        ),
      },
      {
        'cat': 'Rental Income',
        'icon': Icons.payments,
        'iconBg': const Color(0xFFE6F6F0),
        'iconFg': AqariColors.emeraldText,
        'title': tr(
          'Monthly Residential Rent — Swan Lake V14',
          'إيجار سكني شهري — سوان ليك V14',
        ),
        'sub': tr('Nov 28, 2024 • Rental Inflow', '28 نوفمبر 2024 • تدفق إيجاري'),
        'amt': '+115,000',
        'amtSub': tr('EGP', 'ج.م'),
        'amtColor': AqariColors.emeraldText,
        'badge': tr('Verified Bank Deposit', 'إيداع بنكي موثق'),
        'note': tr(
          'Tenant direct transfer. Zero arrears.',
          'تحويل مباشر من المستأجر بدون أي متأخرات.',
        ),
      },
      {
        'cat': 'Valuation',
        'icon': Icons.trending_up,
        'iconBg': const Color(0xFFFEEDD6),
        'iconFg': AqariColors.secondary,
        'title': tr('Annual Algorithm Re-Valuation', 'إعادة التقييم الذكي السنوي'),
        'sub': tr('Nov 15, 2024 • Cairo Gate P802', '15 نوفمبر 2024 • كايرو جيت P802'),
        'amt': '+1,150,000',
        'amtSub': tr('+6.3% Accrued', '+6.3% نمو تراكمي'),
        'amtColor': AqariColors.secondary,
        'badge': tr('Algorithmic Index Comps', 'مؤشر المقارنات الذكي'),
        'note': tr(
          'Updated from 18.25M to 19.40M EGP based on Q4 2024 Sheikh Zayed registry comps.',
          'تم التحديث من 18.25م إلى 19.40م ج.م بناءً على مقارنات الشيخ زايد للربع الرابع 2024.',
        ),
      },
      {
        'cat': 'Expenses',
        'icon': Icons.shield_outlined,
        'iconBg': AqariColors.errorContainer,
        'iconFg': AqariColors.error,
        'title': tr(
          'Annual HOA & Security Maintenance',
          'صيانة وأمن الكمبوند السنوية',
        ),
        'sub': tr('Oct 20, 2024 • Swan Lake V14', '20 أكتوبر 2024 • سوان ليك V14'),
        'amt': '-45,000',
        'amtSub': tr('EGP', 'ج.م'),
        'amtColor': AqariColors.error,
        'badge': tr('Paid & Receipt Attached', 'مدفوع ومرفق الإيصال'),
        'note': tr(
          'Annual compound community maintenance dues for FY2024.',
          'مصروفات الصيانة السنوية للمجمع للعام المالي 2024.',
        ),
      },
      {
        'cat': 'Expenses',
        'icon': Icons.ac_unit,
        'iconBg': AqariColors.errorContainer,
        'iconFg': AqariColors.error,
        'title': tr(
          'HVAC Servicing & Filter Replacement',
          'صيانة التكييف المركزي وتغيير الفلاتر',
        ),
        'sub': tr('Sep 12, 2024 • Cairo Gate P802', '12 سبتمبر 2024 • كايرو جيت P802'),
        'amt': '-18,500',
        'amtSub': tr('EGP', 'ج.م'),
        'amtColor': AqariColors.error,
        'badge': tr('Paid via Property Manager', 'مدفوع عبر مدير العقار'),
        'note': tr(
          'Semi-annual carrier smart VRV air-conditioning service.',
          'صيانة نصف سنوية لأنظمة التكييف الذكية.',
        ),
      },
      {
        'cat': 'Acquisition',
        'icon': Icons.foundation,
        'iconBg': AqariColors.primaryContainer,
        'iconFg': Colors.white,
        'title': tr('Milestone Installment 4/8', 'قسط مرحلة البناء 4/8'),
        'sub': tr('Aug 15, 2024 • Mivida Twin House', '15 أغسطس 2024 • توين هاوس ميفيدا'),
        'amt': '-1,250,000',
        'amtSub': tr('EGP', 'ج.م'),
        'amtColor': AqariColors.onSurface,
        'badge': tr('Verified Escrow Receipt (#ES-88219)', 'إيصال ضمان موثق (#ES-88219)'),
        'note': tr(
          'Milestone payment (60% construction reached). Emaar Misr receipt confirmed.',
          'دفعة مرحلة 60% من الإنشاء. تم تأكيد إيصال إعمار مصر.',
        ),
      },
      {
        'cat': 'Valuation',
        'icon': Icons.calculate_outlined,
        'iconBg': AqariColors.surfaceContainerHighest,
        'iconFg': AqariColors.primary,
        'title': tr(
          '5-Year Feasibility & Exit Simulation',
          'محاكاة الجدوى والتخارج لمدة 5 سنوات',
        ),
        'sub': tr('Jul 04, 2024 • Portfolio Model', '04 يوليو 2024 • نموذج المحفظة'),
        'amt': tr('67.18% ROI', '67.18% عائد'),
        'amtSub': tr('13.44% Ann.', '13.44% سنوياً'),
        'amtColor': AqariColors.secondary,
        'badge': tr('Stored Calculation', 'حسبة محفوظة'),
        'note': tr('Open Saved Simulation ↗', 'فتح المحاكاة المحفوظة ↗'),
      },
    ];

    String catLabel(String c) {
      switch (c) {
        case 'Rental Income':
          return tr('Rental Income', 'دخل الإيجار');
        case 'Expenses':
          return tr('Expenses', 'المصروفات');
        case 'Valuation':
          return tr('Valuation', 'التقييم');
        case 'Acquisition':
          return tr('Acquisition', 'الاستحواذ');
        default:
          return tr('All Categories', 'كل التصنيفات');
      }
    }

    final visible = entries
        .where(
          (e) => _selectedCat == 'All Categories' || e['cat'] == _selectedCat,
        )
        .toList();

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
          tr('Financial Ledger', 'السجل المالي للأصول'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.onSurface,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.more_vert,
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AqariProfileAvatar(radius: 15),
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
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 26,
                        height: 26,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AqariColors.secondaryFixed.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tr('INSTITUTIONAL VAULT', 'خزينة المؤسسات'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.file_download_outlined, size: 15),
                      const SizedBox(width: 4),
                      Text(
                        tr('Export', 'تصدير'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Treasury Ledger Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      size: 18,
                      color: AqariColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Portfolio Treasury Ledger', 'سجل خزينة المحفظة'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr(
                            'Aggregates recorded escrow purchases, monthly rental deposits, operating expenses, capital renovations, and periodic valuation updates across all portfolio assets.',
                            'يجمع عمليات الشراء وإيداعات الإيجار الشهرية ومصروفات التشغيل والتحديثات الدورية للتقييم عبر جميع أصول المحفظة.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Aggregate Financial Summary Dark Navy Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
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
                            tr('NET CASHFLOW REALIZED', 'صافي التدفق النقدي المحقق'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.primaryFixedDim,
                            ),
                          ),
                          Text(
                            tr('+5,260,000 EGP', '+5,260,000 ج.م'),
                            style: AqariTypography.headlineMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            tr('VALUATION GAIN', 'أرباح التقييم'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondaryFixed,
                            ),
                          ),
                          Text(
                            tr('+9.75M EGP', '+9.75م ج.م'),
                            style: AqariTypography.headlineSm.copyWith(
                              color: AqariColors.secondaryFixed,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('↓ Total Inflows', '↓ إجمالي التدفقات الداخلة'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.tertiaryFixed,
                                ),
                              ),
                              Text(
                                tr('+6,240,000 EGP', '+6,240,000 ج.م'),
                                style: AqariTypography.labelLg.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                tr('Rents & Dividends', 'الإيجارات والعوائد'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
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
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('↑ Total Outflows', '↑ إجمالي التدفقات الخارجة'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondaryFixed,
                                ),
                              ),
                              Text(
                                tr('-980,000 EGP', '-980,000 ج.م'),
                                style: AqariTypography.labelLg.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                tr('OPEX, HOA & Tax', 'تشغيل وصيانة وضرائب'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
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
            const SizedBox(height: 14),

            // Filter Dropdown Row + Category Pills
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.apartment,
                        size: 16,
                        color: AqariColors.secondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tr('All Properties (3) ▾', 'كل العقارات (3) ▾'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 15,
                        color: AqariColors.secondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tr('2024 YTD ▾', 'منذ بداية 2024 ▾'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _cats.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final c = _cats[i];
                  final active = c == _selectedCat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCat = c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active
                            ? AqariColors.primaryContainer
                            : AqariColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        catLabel(c),
                        style: AqariTypography.labelMd.copyWith(
                          color: active ? Colors.white : AqariColors.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Audit Trail & Ledger', 'سجل المراجعة والعمليات'),
                  style: AqariTypography.headlineSm.copyWith(
                    color: AqariColors.onSurface,
                  ),
                ),
                Text(
                  tr(
                    '${visible.length} Transactions',
                    '${visible.length} معاملات',
                  ),
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ...visible.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: e['iconBg'] as Color,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                e['icon'] as IconData,
                                size: 19,
                                color: e['iconFg'] as Color,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e['title'] as String,
                                    style: AqariTypography.labelLg.copyWith(
                                      color: AqariColors.onSurface,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    e['sub'] as String,
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  e['amt'] as String,
                                  style: AqariTypography.headlineSm.copyWith(
                                    color: e['amtColor'] as Color,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  e['amtSub'] as String,
                                  style: AqariTypography.labelSm.copyWith(
                                    color: e['amtColor'] as Color,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e['badge'] as String,
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                e['note'] as String,
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),

            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified,
                    color: AqariColors.emeraldText,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tr(
                        'Entries marked with green badge are backed by verified bank statements or AQARI escrow receipts. Manually recorded entries are indicated with an audit tag.',
                        'المعاملات المميزة بالشارة الخضراء موثقة بكشوف حسابات بنكية أو إيصالات ضمان عقاري.',
                      ),
                      style: AqariTypography.bodySm.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 52,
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
                icon: const Icon(Icons.add),
                label: Text(tr('Log Financial Entry', 'تسجيل معاملة مالية')),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AqariColors.surfaceContainerHigh,
                      foregroundColor: AqariColors.onSurface,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pushNamed(
                      AqariRouteNames.savedInvestmentCalculations,
                    ),
                    icon: const Icon(
                      Icons.download,
                      size: 17,
                      color: AqariColors.secondary,
                    ),
                    label: Text(tr('Export Statement', 'تصدير كشف الحساب')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AqariColors.surfaceContainer,
                      foregroundColor: AqariColors.onSurfaceVariant,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: null,
                    icon: const Icon(Icons.sync, size: 17),
                    label: Text(tr('Bank Feed (Soon)', 'ربط بنكي (قريباً)')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
