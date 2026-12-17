import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class InvestmentAnalysisComparisonScreen extends StatefulWidget {
  const InvestmentAnalysisComparisonScreen({super.key});

  @override
  State<InvestmentAnalysisComparisonScreen> createState() =>
      _InvestmentAnalysisComparisonScreenState();
}

class _InvestmentAnalysisComparisonScreenState
    extends State<InvestmentAnalysisComparisonScreen> {
  String _focusedCol = 'all'; // 'all', 'cairo', 'marassi', 'iconic'
  bool _bookmarked = false;

  void _exportDossier() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AqariColors.primaryContainer,
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              const Icon(
                Icons.file_download_done,
                color: AqariColors.secondaryFixed,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(
                    'Dossier generated. Ready for download (.PDF).',
                    'تم إنشاء الملف. جاهز للتنزيل (.PDF).',
                  ),
                  style: AqariTypography.bodySm.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header + Add Unit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AqariColors.emeraldText,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tr(
                            'INVESTOR INTELLIGENCE ENGINE',
                            'محرك ذكاء المستثمر',
                          ),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr('Investment Comparison', 'المقارنة الاستثمارية'),
                      style: AqariTypography.headlineMd.copyWith(
                        color: AqariColors.primaryContainer,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          tr(
                            'Select a 4th property from Mivida or Zamalek to expand model.',
                            'اختر عقاراً رابعاً من ميفيدا أو الزمالك لتوسيع المقارنة.',
                          ),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.surfaceContainerHigh,
                    foregroundColor: AqariColors.primaryContainer,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add_circle_outline, size: 17),
                  label: Text(tr('Add Unit', 'إضافة وحدة')),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Side-by-side algorithmic feasibility & yield benchmark across Egypt\'s high-liquidity corridors.',
                'مقارنة خوارزمية جنباً إلى جنب للجدوى والعائد عبر أكثر المناطق العقارية سيولة في مصر.',
              ),
              style: AqariTypography.bodySm.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),

            // Quick Switcher Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _ColTab(
                    label: tr('Compare All (3)', 'مقارنة الكل (3)'),
                    active: _focusedCol == 'all',
                    onTap: () => setState(() => _focusedCol = 'all'),
                  ),
                  const SizedBox(width: 8),
                  _ColTab(
                    label: tr('Cairo Gate', 'كايرو جيت'),
                    active: _focusedCol == 'cairo',
                    onTap: () => setState(() => _focusedCol = 'cairo'),
                  ),
                  const SizedBox(width: 8),
                  _ColTab(
                    label: tr('Marassi Marina', 'مراسي مارينا'),
                    active: _focusedCol == 'marassi',
                    onTap: () => setState(() => _focusedCol = 'marassi'),
                  ),
                  const SizedBox(width: 8),
                  _ColTab(
                    label: tr('Iconic Tower', 'البرج الأيقوني'),
                    active: _focusedCol == 'iconic',
                    onTap: () => setState(() => _focusedCol = 'iconic'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Neutral Synthesis Verdict Card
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
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.insights,
                      size: 20,
                      color: AqariColors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'NEUTRAL SYNTHESIS • Algorithmic Verdict',
                            'الخلاصة المحايدة • التوصية الخوارزمية',
                          ),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            'Iconic Tower leads on net yield stability (12.8% leaseback), Cairo Gate provides highest absolute capital gain (+12.10M EGP) in West Cairo, and Marassi captures peak Mediterranean summer premiums.',
                            'يتصدر البرج الأيقوني في استقرار العائد الصافي (12.8% إعادة تأجير)، ويحقق كايرو جيت أعلى ربح رأسمالي مطلق (+12.10 مليون ج.م) بغرب القاهرة، بينما يحصد مراسي ذروة عوائد الصيف.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.primary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3-Way Horizontal Comparative Matrix
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ComparisonUnitColumn(
                    dimmed: _focusedCol != 'all' && _focusedCol != 'cairo',
                    regionPill: tr('West Cairo', 'غرب القاهرة'),
                    verified: tr('Verified 94%', 'موثّق 94%'),
                    developer: tr('EMAAR MISR', 'إعمار مصر'),
                    title: tr('Cairo Gate Penthouse', 'بنتهاوس كايرو جيت'),
                    sub: tr('Unit P802 • Sheikh Zayed', 'وحدة P802 • الشيخ زايد'),
                    price: tr('16.80M', '16.80 مليون'),
                    type: tr('Penthouse', 'بنتهاوس'),
                    area: tr('285 m²', '285 م²'),
                    ppm: tr('58,947 EGP', '58,947 ج.م'),
                    aiEst: tr('18.25M EGP', '18.25 مليون ج.م'),
                    spread: tr('-7.95% vs Comps', '-7.95% مقابل المقارنات'),
                    monthlyRent: tr('140,000 EGP', '140,000 ج.م'),
                    grossYield: '10.00%',
                    netYield: '8.75%',
                    stability: tr('Prime Res.', 'سكني فاخر'),
                    initCapital: tr('18.02M EGP', '18.02 مليون ج.م'),
                    netGain: tr('+12.10M EGP', '+12.10 مليون ج.م'),
                    roi5y: '+67.18%',
                    annualized: tr('13.44% p.a.', '13.44% سنوياً'),
                    compsPool: tr('42 Comps', '42 مقارنة'),
                    liquidity: 0.88,
                    liquidityScore: '8.8',
                    highlightWinner: false,
                  ),
                  const SizedBox(width: 12),
                  _ComparisonUnitColumn(
                    dimmed: _focusedCol != 'all' && _focusedCol != 'marassi',
                    regionPill: tr('North Coast', 'الساحل الشمالي'),
                    verified: tr('Verified 91%', 'موثّق 91%'),
                    developer: tr('EMAAR MISR', 'إعمار مصر'),
                    title: tr('Marassi Marina Suite', 'جناح مراسي مارينا'),
                    sub: tr('Marina West • Sidi Abdel Rahman', 'مارينا ويست • سيدي عبد الرحمن'),
                    price: tr('13.50M', '13.50 مليون'),
                    type: tr('Chalet Suite', 'جناح شاليه'),
                    area: tr('142 m²', '142 م²'),
                    ppm: tr('95,070 EGP', '95,070 ج.م'),
                    aiEst: tr('14.80M EGP', '14.80 مليون ج.م'),
                    spread: tr('-8.78% vs Comps', '-8.78% مقابل المقارنات'),
                    monthlyRent: tr('125,000 EGP*', '125,000 ج.م*'),
                    grossYield: '11.11%',
                    netYield: '11.20%',
                    stability: tr('Seasonal Peak', 'ذروة موسمية'),
                    initCapital: tr('14.45M EGP', '14.45 مليون ج.م'),
                    netGain: tr('+9.32M EGP', '+9.32 مليون ج.م'),
                    roi5y: '+64.50%',
                    annualized: tr('12.90% p.a.', '12.90% سنوياً'),
                    compsPool: tr('18 Comps', '18 مقارنة'),
                    liquidity: 0.74,
                    liquidityScore: '7.4',
                    highlightWinner: false,
                  ),
                  const SizedBox(width: 12),
                  _ComparisonUnitColumn(
                    dimmed: _focusedCol != 'all' && _focusedCol != 'iconic',
                    regionPill: tr('New Capital CBD', 'حي المال بالعاصمة'),
                    verified: tr('Verified 98%', 'موثّق 98%'),
                    developer: 'CSCEC / NUCA',
                    title: tr('Iconic Tower Office', 'مكتب البرج الأيقوني'),
                    sub: tr('Floor 44 • Central Business District', 'الطابق 44 • حي الأعمال المركزي'),
                    price: tr('9.20M', '9.20 مليون'),
                    type: tr('Grade-A Office', 'مكتب إداري فئة A'),
                    area: tr('95 m²', '95 م²'),
                    ppm: tr('96,842 EGP', '96,842 ج.م'),
                    aiEst: tr('9.90M EGP', '9.90 مليون ج.م'),
                    spread: tr('-7.07% vs Comps', '-7.07% مقابل المقارنات'),
                    monthlyRent: tr('98,000 EGP', '98,000 ج.م'),
                    grossYield: '12.80%',
                    netYield: tr('12.80% (Gtd)', '12.80% (مضمون)'),
                    stability: tr('9-Yr Corp.', 'عقد شركات 9 سنوات'),
                    initCapital: tr('9.85M EGP', '9.85 مليون ج.م'),
                    netGain: tr('+7.68M EGP', '+7.68 مليون ج.م'),
                    roi5y: '+78.00%',
                    annualized: tr('15.60% p.a.', '15.60% سنوياً'),
                    compsPool: tr('29 CBD Comps', '29 مقارنة بالحي'),
                    liquidity: 0.82,
                    liquidityScore: '8.2',
                    highlightWinner: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 5-Year Cumulative Yield Trajectory Chart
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
                      Row(
                        children: [
                          const Icon(
                            Icons.show_chart,
                            color: AqariColors.secondary,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tr(
                              '5-Year Cumulative Yield Trajectory',
                              'مسار العائد التراكمي لـ 5 سنوات',
                            ),
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.primaryContainer,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        tr('EGP Nominal', 'بالجنيه المصري'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 110,
                    width: double.infinity,
                    child: CustomPaint(painter: _YieldTrajectoryPainter()),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ChartLegend(
                        color: AqariColors.secondary,
                        label: tr('Iconic (+78.0%)', 'الأيقوني (+78.0%)'),
                      ),
                      _ChartLegend(
                        color: AqariColors.primaryContainer,
                        label: tr('Cairo Gate (+67.2%)', 'كايرو جيت (+67.2%)'),
                      ),
                      _ChartLegend(
                        color: AqariColors.onPrimaryContainer,
                        label: tr('Marassi (+64.5%)', 'مراسي (+64.5%)'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Registry Verification Note
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified,
                    color: AqariColors.secondary,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'Real Estate Registry Verified',
                            'موثّق بالسجل العقاري',
                          ),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.primaryContainer,
                          ),
                        ),
                        Text(
                          tr(
                            '42 Sheikh Zayed + 29 CBD deeds cross-indexed',
                            '42 عقداً بالشيخ زايد + 29 عقداً بالعاصمة مفهرسة ومقارنة',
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
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tr('Q3 2024 Index', 'مؤشر ر3 2024'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.primaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Export PDF CTA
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
                onPressed: _exportDossier,
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
                label: Text(
                  tr(
                    'Export Comparative Feasibility Dossier (.PDF)',
                    'تصدير ملف دراسة الجدوى المقارن (.PDF)',
                  ),
                  style: AqariTypography.labelLg,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 13,
                  color: AqariColors.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Text(
                  tr(
                    'Includes stamped algorithmic valuation report & exit tax models',
                    'يشمل تقرير التقييم الخوارزمي المعتمد ونماذج ضرائب التخارج',
                  ),
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                    fontSize: 11,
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

class _ColTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ColTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AqariColors.primaryContainer
              : AqariColors.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AqariTypography.labelSm.copyWith(
            color: active ? Colors.white : AqariColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ComparisonUnitColumn extends StatelessWidget {
  final bool dimmed;
  final String regionPill;
  final String verified;
  final String developer;
  final String title;
  final String sub;
  final String price;
  final String type;
  final String area;
  final String ppm;
  final String aiEst;
  final String spread;
  final String monthlyRent;
  final String grossYield;
  final String netYield;
  final String stability;
  final String initCapital;
  final String netGain;
  final String roi5y;
  final String annualized;
  final String compsPool;
  final double liquidity;
  final String liquidityScore;
  final bool highlightWinner;

  const _ComparisonUnitColumn({
    required this.dimmed,
    required this.regionPill,
    required this.verified,
    required this.developer,
    required this.title,
    required this.sub,
    required this.price,
    required this.type,
    required this.area,
    required this.ppm,
    required this.aiEst,
    required this.spread,
    required this.monthlyRent,
    required this.grossYield,
    required this.netYield,
    required this.stability,
    required this.initCapital,
    required this.netGain,
    required this.roi5y,
    required this.annualized,
    required this.compsPool,
    required this.liquidity,
    required this.liquidityScore,
    required this.highlightWinner,
  });

  @override
  Widget build(BuildContext context) {
    final Color sectionTint = highlightWinner
        ? AqariColors.secondaryContainer.withValues(alpha: 0.35)
        : AqariColors.surfaceContainerLow;

    return Opacity(
      opacity: dimmed ? 0.35 : 1.0,
      child: Container(
        width: 245,
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: highlightWinner
              ? Border.all(color: AqariColors.secondary, width: 1.2)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (highlightWinner)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: const BoxDecoration(
                  color: AqariColors.secondary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, size: 12, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      tr('HIGHEST YIELD', 'الأعلى عائداً'),
                      style: AqariTypography.labelSm.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: AqariPropertyImage(
                          unitId: title.hashCode,
                          unitType: type,
                          title: '$title $regionPill',
                          width: double.infinity,
                          height: 112,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.primaryContainer.withValues(
                              alpha: 0.88,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            regionPill,
                            style: AqariTypography.labelSm.copyWith(
                              color: Colors.white,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest
                                .withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            verified,
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.primaryContainer,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    developer,
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.secondary,
                    ),
                  ),
                  Text(
                    title,
                    style: AqariTypography.headlineSm.copyWith(
                      color: AqariColors.primaryContainer,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    sub,
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        price,
                        style: AqariTypography.headlineSm.copyWith(
                          color: AqariColors.primaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tr('EGP', 'ج.م'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _SectionBar(title: tr('BASELINE SPECS', 'المواصفات الأساسية'), bg: sectionTint),
            _MetricLine(k: tr('Type', 'النوع'), v: type),
            _MetricLine(k: tr('Built Area', 'المساحة البنائية'), v: area),
            _MetricLine(k: tr('Price / m²', 'السعر / م²'), v: ppm),
            _SectionBar(title: tr('AI BENCHMARK', 'مرجع الذكاء الاصطناعي'), bg: sectionTint),
            _MetricLine(k: tr('AI Est. Value', 'التقييم التقديري'), v: aiEst),
            _MetricLine(
              k: tr('Entry Spread', 'فارق الدخول'),
              v: spread,
              vColor: AqariColors.emeraldText,
            ),
            _MetricLine(
              k: tr('Buffer Tier', 'مستوى الأمان'),
              v: tr('Strong Buffer', 'هامش أمان قوي'),
              vColor: AqariColors.secondary,
            ),
            _SectionBar(title: tr('RENTAL YIELD', 'العائد الإيجاري'), bg: sectionTint),
            _MetricLine(k: tr('Monthly Rent', 'الإيجار الشهري'), v: monthlyRent),
            _MetricLine(k: tr('Gross Yield', 'العائد الإجمالي'), v: grossYield),
            _MetricLine(
              k: tr('Net Yield', 'صافي العائد'),
              v: netYield,
              vColor: AqariColors.emeraldText,
            ),
            _MetricLine(k: tr('Stability', 'الاستقرار'), v: stability),
            _SectionBar(title: tr('5-YR HORIZON', 'أفق 5 سنوات'), bg: sectionTint),
            _MetricLine(k: tr('Initial Capital', 'رأس المال الأولي'), v: initCapital),
            _MetricLine(k: tr('Net 5Y Gain', 'صافي ربح 5 سنوات'), v: netGain),
            _MetricLine(k: tr('5Y ROI', 'عائد 5 سنوات'), v: roi5y, vColor: AqariColors.secondary),
            _MetricLine(k: tr('Annualized', 'السنوي'), v: annualized),
            _SectionBar(title: tr('LIQUIDITY', 'السيولة'), bg: sectionTint),
            _MetricLine(k: tr('Comps Pool', 'مجموعة المقارنات'), v: compsPool),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('Liquidity Score', 'مؤشر السيولة'),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                  Row(
                    children: [
                      SizedBox(
                        width: 46,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: liquidity,
                            minHeight: 6,
                            backgroundColor: AqariColors.surfaceContainer,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              highlightWinner
                                  ? AqariColors.primaryContainer
                                  : AqariColors.secondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        liquidityScore,
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: highlightWinner
                        ? AqariColors.primaryContainer
                        : AqariColors.surfaceContainer,
                    foregroundColor: highlightWinner
                        ? Colors.white
                        : AqariColors.primaryContainer,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pushNamed(
                    AqariRouteNames.investmentPropertyAnalysis,
                  ),
                  child: Text(tr('Full Analysis', 'التحليل الكامل')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionBar extends StatelessWidget {
  final String title;
  final Color bg;
  const _SectionBar({required this.title, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: bg,
      child: Text(
        title,
        style: AqariTypography.labelSm.copyWith(
          color: AqariColors.primaryContainer,
        ),
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  final String k;
  final String v;
  final Color? vColor;

  const _MetricLine({required this.k, required this.v, this.vColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            style: AqariTypography.labelMd.copyWith(
              color: vColor ?? AqariColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;
  const _ChartLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AqariTypography.labelSm.copyWith(
            color: AqariColors.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _YieldTrajectoryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AqariColors.surfaceContainerHigh
      ..strokeWidth = 1;
    for (final factor in [0.2, 0.5, 0.8]) {
      final y = size.height * factor;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Iconic Tower (Gold)
    final p1 = Path()
      ..moveTo(0, size.height * 0.90)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.65,
        size.width * 0.55,
        size.height * 0.38,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.16,
        size.width,
        size.height * 0.08,
      );
    canvas.drawPath(
      p1,
      Paint()
        ..color = AqariColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // Cairo Gate (Navy)
    final p2 = Path()
      ..moveTo(0, size.height * 0.95)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.76,
        size.width * 0.55,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.30,
        size.width,
        size.height * 0.22,
      );
    canvas.drawPath(
      p2,
      Paint()
        ..color = AqariColors.primaryContainer
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Marassi (Slate)
    final p3 = Path()
      ..moveTo(0, size.height * 0.96)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.82,
        size.width * 0.65,
        size.height * 0.55,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.44,
        size.width,
        size.height * 0.34,
      );
    canvas.drawPath(
      p3,
      Paint()
        ..color = AqariColors.onPrimaryContainer
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      Offset(size.width, size.height * 0.08),
      3.5,
      Paint()..color = AqariColors.secondary,
    );
    canvas.drawCircle(
      Offset(size.width, size.height * 0.22),
      3.5,
      Paint()..color = AqariColors.primaryContainer,
    );
    canvas.drawCircle(
      Offset(size.width, size.height * 0.34),
      3.0,
      Paint()..color = AqariColors.onPrimaryContainer,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
