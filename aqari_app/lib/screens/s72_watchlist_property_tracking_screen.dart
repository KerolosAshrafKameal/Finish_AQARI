import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class WatchlistPropertyTrackingScreen extends StatefulWidget {
  const WatchlistPropertyTrackingScreen({super.key});

  @override
  State<WatchlistPropertyTrackingScreen> createState() =>
      _WatchlistPropertyTrackingScreenState();
}

class _WatchlistPropertyTrackingScreenState
    extends State<WatchlistPropertyTrackingScreen> {
  bool _confirmRemoval = false;
  bool _removed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AqariColors.primary,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          tr('Property Investment Detail', 'تفاصيل تتبّع الاستثمار العقاري'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 4),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderMetadata(),
            const SizedBox(height: 14),
            _buildHeroPhotoCard(),
            const SizedBox(height: 20),
            _buildPricingBenchmarks(),
            const SizedBox(height: 14),
            _buildDistinctionNotice(),
            const SizedBox(height: 22),
            _buildTrajectoryTimelineCard(),
            const SizedBox(height: 22),
            _buildChronologicalEventLog(),
            const SizedBox(height: 22),
            _buildStrategicActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderMetadata() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              tr(
                '• WATCHLIST INTELLIGENCE • ASSET TIMELINE',
                '• ذكاء قائمة المراقبة • الجدول الزمني للأصل',
              ),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.slateCustom,
                letterSpacing: 0.7,
                fontWeight: FontWeight.w700,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _removed
                    ? AqariColors.errorContainer
                    : AqariColors.emeraldBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _removed
                    ? tr('● Removed from Radar', '● تمت الإزالة من الرادار')
                    : tr('● Active Monitored Asset', '● أصل تحت المراقبة النشطة'),
                style: AqariTypography.labelSm.copyWith(
                  color: _removed
                      ? AqariColors.onErrorContainer
                      : AqariColors.emeraldText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          tr(
            'Cairo Gate Luxury Penthouse P802',
            'بنتهاوس فاخر كايرو جيت P802',
          ),
          style: AqariTypography.headlineMd.copyWith(
            color: AqariColors.primary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          tr(
            'Emaar Misr • Sheikh Zayed • 285 m² • 3 Beds, 4 Baths',
            'إعمار مصر • الشيخ زايد • 285 م² • 3 غرف نوم، 4 حمامات',
          ),
          style: AqariTypography.bodyMd.copyWith(
            color: AqariColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroPhotoCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 176,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const AqariPropertyImage(
              unitId: 4,
              unitType: 'Townhouse',
              title: 'Watchlist Tracked Property Sheikh Zayed',
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.1),
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tr('Added: Oct 12, 2024', 'أُضيف: 12 أكتوبر 2024'),
                  style: AqariTypography.labelSm.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.gold,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tr(
                        'DEED VERIFIED • READY TO MOVE',
                        'صك موثّق • جاهز للاستلام',
                      ),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    tr('Ref #CG-802-SZ', 'مرجع #CG-802-SZ'),
                    style: AqariTypography.labelMd.copyWith(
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
    );
  }

  Widget _buildPricingBenchmarks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Pricing & Valuation Benchmark', 'مقارنة الأسعار والتقييم'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            Text(
              tr('Current vs. Previous', 'الحالي مقابل السابق'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.slateCustom,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildBenchmarkCard(
          eyebrow: tr('LISTING PRICE HISTORY', 'سجل سعر الطرح'),
          title: tr('Seller Asking Price', 'السعر المطلوب من البائع'),
          badgeText: '↓ -3.45%',
          badgeBg: AqariColors.emeraldBg,
          badgeFg: AqariColors.emeraldText,
          currentValue: tr('16,800,000 EGP', '16,800,000 ج.م'),
          previousText: tr(
            'Previous: 17,400,000 EGP (Dec 12, 2024)',
            'السابق: 17,400,000 ج.م (12 ديسمبر 2024)',
          ),
          deltaNote: tr(
            '-600,000 EGP Seller Concession',
            '-600,000 ج.م تنازل من البائع',
          ),
        ),
        const SizedBox(height: 12),
        _buildBenchmarkCard(
          eyebrow: tr(
            'MACHINE LEARNING COMP MATRIX',
            'مصفوفة المقارنات بالذكاء الاصطناعي',
          ),
          title: tr('AI Estimated Value', 'القيمة المقدّرة بالذكاء الاصطناعي'),
          badgeText: '↑ +2.53%',
          badgeBg: AqariColors.secondaryContainer.withValues(alpha: 0.45),
          badgeFg: AqariColors.goldDark,
          currentValue: tr('18,250,000 EGP', '18,250,000 ج.م'),
          previousText: tr(
            'Previous: 17,800,000 EGP (Oct 2024 Index)',
            'السابق: 17,800,000 ج.م (مؤشر أكتوبر 2024)',
          ),
          deltaNote: tr(
            '+450,000 EGP Compound Registry Shift',
            '+450,000 ج.م تحسن مؤشر أسعار الكمبوند',
          ),
        ),
      ],
    );
  }

  Widget _buildBenchmarkCard({
    required String eyebrow,
    required String title,
    required String badgeText,
    required Color badgeBg,
    required Color badgeFg,
    required String currentValue,
    required String previousText,
    required String deltaNote,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AqariColors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                eyebrow,
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.slateCustom,
                  letterSpacing: 0.7,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: AqariTypography.labelSm.copyWith(
                    color: badgeFg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AqariTypography.labelLg.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            currentValue,
            style: AqariTypography.headlineMd.copyWith(
              color: AqariColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            previousText,
            style: AqariTypography.bodySm.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            deltaNote,
            style: AqariTypography.labelMd.copyWith(
              color: badgeFg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistinctionNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AqariColors.secondaryFixedDim.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 19,
            color: AqariColors.goldDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Important Distinction', 'ملاحظة تمييزية مهمة'),
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  tr(
                    'Seller asking price dropped while district AI fair value climbed — widening your entry discount to 7.95% below estimated market value.',
                    'انخفض السعر المطلوب من البائع بينما ارتفعت القيمة العادلة بالذكاء الاصطناعي — مما وسّع خصم الدخول إلى 7.95% أقل من القيمة السوقية المقدّرة.',
                  ),
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrajectoryTimelineCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Trajectory Timeline', 'المسار الزمني للسعر'),
                    style: AqariTypography.headlineSm.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  Text(
                    tr(
                      'Spread convergence over 90-day tracking',
                      'تقارب الفجوة السعرية خلال 90 يوماً من المتابعة',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                _buildLegendDot(AqariColors.primary, tr('Ask', 'المطلوب')),
                const SizedBox(width: 10),
                _buildLegendDot(
                  AqariColors.goldDark,
                  tr('AI Fair Value', 'تقييم الذكاء الاصطناعي'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AqariColors.outlineVariant.withValues(alpha: 0.55),
            ),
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
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AqariColors.emeraldText,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tr('Current Entry Spread', 'فارق الدخول الحالي'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    tr('1.45M EGP (-7.95%)', '1.45 مليون ج.م (-7.95%)'),
                    style: AqariTypography.labelLg.copyWith(
                      color: AqariColors.emeraldText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 155,
                width: double.infinity,
                child: Row(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '18.5M',
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.slateCustom,
                          ),
                        ),
                        Text(
                          '17.5M',
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.slateCustom,
                          ),
                        ),
                        Text(
                          '16.5M',
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.slateCustom,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _TrajectoryChartPainter(),
                            ),
                          ),
                          Positioned(
                            right: 6,
                            top: 52,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.emeraldBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AqariColors.emeraldText.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                               child: Text(
                                tr('-7.95% Delta', 'فرق -7.95%'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.emeraldText,
                                  fontWeight: FontWeight.w700,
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
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 42),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr('Oct 2024', 'أكتوبر 2024'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.slateCustom,
                      ),
                    ),
                    Text(
                      tr('Nov 2024', 'نوفمبر 2024'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.slateCustom,
                      ),
                    ),
                    Text(
                      tr('Today (Dec)', 'اليوم (ديسمبر)'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('Asking Trend Down', 'تراجع السعر المطلوب'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr('-600k EGP', '-600 ألف ج.م'),
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.emeraldText,
                              fontWeight: FontWeight.w800,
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
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('Comp Valuation Up', 'ارتفاع تقييم المقارنات'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr('+450k EGP', '+450 ألف ج.م'),
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.goldDark,
                              fontWeight: FontWeight.w800,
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
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AqariTypography.labelSm.copyWith(
            color: AqariColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildChronologicalEventLog() {
    final events = [
      (
        tag: tr('PRICE REDUCTION', 'خفض السعر'),
        date: tr('Dec 16, 2024', '16 ديسمبر 2024'),
        title: tr('Asking Price Decreased by Owner', 'خفض المالك السعر المطلوب'),
        detail: tr('17.40M -> 16.80M EGP', '17.40 مليون -> 16.80 مليون ج.م'),
        source: tr(
          'Direct Seller Broker • Verified via MLS Egypt',
          'وسيط البائع المباشر • موثّق عبر السجل العقاري',
        ),
        highlight: true,
      ),
      (
        tag: tr('ALGORITHMIC RE-INDEX', 'إعادة فهرسة خوارزمية'),
        date: tr('Nov 30, 2024', '30 نوفمبر 2024'),
        title: tr(
          'Quarterly AI Valuation Re-Index',
          'تحديث ربع سنوي لتقييم الذكاء الاصطناعي',
        ),
        detail: tr('18.25M EGP (+2.53%)', '18.25 مليون ج.م (+2.53%)'),
        source: tr('Zayed Luxury Index v4.2', 'مؤشر زايد الفاخر v4.2'),
        highlight: false,
      ),
      (
        tag: tr('PHYSICAL AUDIT', 'فحص ميداني'),
        date: tr('Nov 15, 2024', '15 نوفمبر 2024'),
        title: tr(
          'Property Availability Re-Confirmed',
          'إعادة تأكيد توافر العقار',
        ),
        detail: tr(
          'Unit vacant & deed inspection valid',
          'الوحدة شاغرة وفحص الملكية سارٍ',
        ),
        source: tr(
          'Aqari Field Verification Desk',
          'مكتب التحقق الميداني لعقاري',
        ),
        highlight: false,
      ),
      (
        tag: tr('ASSET BASELINE', 'خط أساس الأصل'),
        date: tr('Oct 12, 2024', '12 أكتوبر 2024'),
        title: tr('Saved to Investor Watchlist', 'حُفظ في قائمة مراقبة المستثمر'),
        detail: tr(
          'Initial Ask: 17.40M EGP • AI: 17.80M EGP',
          'السعر المبدئي: 17.40 مليون ج.م • التقييم: 17.80 مليون ج.م',
        ),
        source: tr('Investor Radar Baseline', 'نقطة أساس رادار المستثمر'),
        highlight: false,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Chronological Event Log', 'السجل الزمني للأحداث'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            Text(
              tr('4 Recorded Events', '4 أحداث مسجّلة'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.slateCustom,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(events.length, (i) {
          final e = events[i];
          final isLast = i == events.length - 1;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(top: 14),
                      decoration: BoxDecoration(
                        color: e.highlight
                            ? AqariColors.emeraldText
                            : AqariColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: AqariColors.outlineVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: e.highlight
                            ? AqariColors.emeraldText.withValues(alpha: 0.45)
                            : AqariColors.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              e.tag,
                              style: AqariTypography.labelSm.copyWith(
                                color: e.highlight
                                    ? AqariColors.emeraldText
                                    : AqariColors.goldDark,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                            Text(
                              e.date,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.slateCustom,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          e.title,
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          e.detail,
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          e.source,
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStrategicActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(
            'RECOMMENDED STRATEGIC ACTIONS',
            'الإجراءات الاستراتيجية الموصى بها',
          ),
          style: AqariTypography.labelSm.copyWith(
            color: AqariColors.slateCustom,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AqariColors.primary,
              foregroundColor: AqariColors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.of(context).pushNamed(
                AqariRouteNames.investmentPropertyAnalysis,
              );
            },
            icon: const Icon(Icons.calculate_outlined, size: 19),
            label: Text(
              tr(
                'Reanalyze Property Feasibility',
                'إعادة تحليل جدوى العقار',
              ),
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
              side: const BorderSide(color: AqariColors.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              Navigator.of(context).pushNamed(
                AqariRouteNames.investmentAnalysisComparison,
              );
            },
            icon: const Icon(Icons.compare_arrows_rounded, size: 19),
            label: Text(
              tr(
                'Compare with Other Opportunities',
                'مقارنة مع فرص أخرى',
              ),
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
              side: const BorderSide(color: AqariColors.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              Navigator.of(context).pushNamed(
                AqariRouteNames.aiPricePrediction,
              );
            },
            icon: const Icon(Icons.insights_outlined, size: 19),
            label: Text(
              tr(
                'View Full Investment Analysis',
                'عرض التحليل الاستثماري الكامل',
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (!_confirmRemoval)
          SizedBox(
            width: double.infinity,
            height: 44,
            child: TextButton.icon(
              onPressed: () => setState(() => _confirmRemoval = true),
              icon: Icon(
                _removed ? Icons.restore_rounded : Icons.delete_outline_rounded,
                size: 18,
                color: AqariColors.error,
              ),
              label: Text(
                _removed
                    ? tr('Restore to Watchlist', 'استعادة إلى قائمة المراقبة')
                    : tr('Remove from Watchlist', 'إزالة من قائمة المراقبة'),
                style: AqariTypography.labelLg.copyWith(
                  color: AqariColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AqariColors.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _removed
                      ? tr(
                          'Restore Cairo Gate P802 to active monitoring?',
                          'هل تريد استعادة كايرو جيت P802 إلى المراقبة النشطة؟',
                        )
                      : tr(
                          'Stop tracking Cairo Gate P802 and mute price alerts?',
                          'هل تريد إيقاف تتبّع كايرو جيت P802 وكتم تنبيهات السعر؟',
                        ),
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            setState(() => _confirmRemoval = false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AqariColors.onErrorContainer,
                          side: const BorderSide(
                            color: AqariColors.onErrorContainer,
                          ),
                        ),
                        child: Text(tr('Cancel', 'إلغاء')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() {
                          _removed = !_removed;
                          _confirmRemoval = false;
                        }),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.error,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: Text(
                          _removed
                              ? tr('Confirm Restore', 'تأكيد الاستعادة')
                              : tr('Confirm Remove', 'تأكيد الإزالة'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TrajectoryChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AqariColors.outlineVariant.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    for (final factor in [0.1, 0.5, 0.9]) {
      final y = size.height * factor;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // AI Fair Value rising path (17.80M -> 18.25M)
    final aiPoints = [
      Offset(0, size.height * 0.40),
      Offset(size.width * 0.35, size.height * 0.31),
      Offset(size.width * 0.70, size.height * 0.23),
      Offset(size.width, size.height * 0.16),
    ];

    final aiPaint = Paint()
      ..color = AqariColors.goldDark
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < aiPoints.length - 1; i++) {
      _drawDashedLine(canvas, aiPoints[i], aiPoints[i + 1], aiPaint);
    }

    // Asking Price falling path (17.40M -> 16.80M)
    final askPoints = [
      Offset(0, size.height * 0.54),
      Offset(size.width * 0.35, size.height * 0.54),
      Offset(size.width * 0.70, size.height * 0.64),
      Offset(size.width, size.height * 0.80),
    ];

    final askPaint = Paint()
      ..color = AqariColors.primary
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final askPath = Path()..moveTo(askPoints.first.dx, askPoints.first.dy);
    for (int i = 1; i < askPoints.length; i++) {
      askPath.lineTo(askPoints[i].dx, askPoints[i].dy);
    }
    canvas.drawPath(askPath, askPaint);

    // Endpoint markers
    final dotFillAi = Paint()..color = AqariColors.goldDark;
    final dotFillAsk = Paint()..color = AqariColors.primary;
    canvas.drawCircle(aiPoints.last, 4.5, dotFillAi);
    canvas.drawCircle(askPoints.last, 4.5, dotFillAsk);
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final total = (p2 - p1).distance;
    final dir = (p2 - p1) / total;
    double progress = 0;
    while (progress < total) {
      final start = p1 + dir * progress;
      final end = p1 + dir * ((progress + dashWidth).clamp(0.0, total));
      canvas.drawLine(start, end, paint);
      progress += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
