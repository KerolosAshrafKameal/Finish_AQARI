import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class InvestmentWatchlistScreen extends StatefulWidget {
  const InvestmentWatchlistScreen({super.key});

  @override
  State<InvestmentWatchlistScreen> createState() =>
      _InvestmentWatchlistScreenState();
}

class _InvestmentWatchlistScreenState extends State<InvestmentWatchlistScreen> {
  String _selectedChip = 'All (4)';
  String _sortBy = 'Recently Updated';
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _chips = const [
    'All (4)',
    'Price Drop (2)',
    'High Yield >9% (2)',
    'Off-Plan (1)',
    'Sheikh Zayed',
    'New Cairo',
    'North Coast',
  ];

  String _chipLabel(String key) {
    switch (key) {
      case 'All (4)':
        return tr('All (4)', 'الكل (4)');
      case 'Price Drop (2)':
        return tr('Price Drop (2)', 'انخفاض السعر (2)');
      case 'High Yield >9% (2)':
        return tr('High Yield >9% (2)', 'عائد مرتفع >9% (2)');
      case 'Off-Plan (1)':
        return tr('Off-Plan (1)', 'تحت الإنشاء (1)');
      case 'Sheikh Zayed':
        return tr('Sheikh Zayed', 'الشيخ زايد');
      case 'New Cairo':
        return tr('New Cairo', 'القاهرة الجديدة');
      case 'North Coast':
        return tr('North Coast', 'الساحل الشمالي');
      default:
        return key;
    }
  }

  String _sortLabel(String key) {
    switch (key) {
      case 'Recently Updated':
        return tr('Recently Updated', 'المُحدَّثة مؤخراً');
      case 'Recently Added':
        return tr('Recently Added', 'المُضافة مؤخراً');
      case 'Lowest Asking Price':
        return tr('Lowest Asking Price', 'الأقل سعراً');
      case 'Highest Asking Price':
        return tr('Highest Asking Price', 'الأعلى سعراً');
      case 'Highest Est. Yield':
        return tr('Highest Est. Yield', 'الأعلى عائداً متوقعاً');
      case 'Highest Est. ROI':
        return tr('Highest Est. ROI', 'الأعلى عائداً على الاستثمار');
      default:
        return key;
    }
  }

  List<Map<String, dynamic>> get _cards => [
    {
      'badge': tr('Price Drop -600K EGP', 'انخفاض السعر -600 ألف ج.م'),
      'badgeBg': AqariColors.tertiaryContainer,
      'badgeFg': AqariColors.tertiaryFixed,
      'subBadge': tr('Emaar Misr • Sheikh Zayed', 'إعمار مصر • الشيخ زايد'),
      'title': tr('Cairo Gate Luxury Penthouse P802', 'بنتهاوس فاخر كايرو جيت P802'),
      'loc': tr('Rawda Zayed, Sheikh Zayed • 345 m²', 'روضة زايد، الشيخ زايد • 345 م²'),
      'region': 'Sheikh Zayed',
      'type': tr('Penthouse', 'بنتهاوس'),
      'asking': tr('16.80M', '16.80 مليون'),
      'askingSub': tr('17.40M EGP', '17.40 مليون ج.م'),
      'strike': true,
      'aiEst': tr('18.25M', '18.25 مليون'),
      'buffer': tr('+8.6% Discount Buffer', '+8.6% هامش خصم'),
      'yieldLabel': tr('Est. Net Rental Yield', 'صافي العائد الإيجاري المتوقع'),
      'yieldVal': tr('8.75% Net', '8.75% صافي'),
      'roi': '+67.18%',
      'timeline': tr('Added: Oct 12, 2024 • Price updated 3 days ago', 'أُضيف: 12 أكتوبر 2024 • تم تحديث السعر منذ 3 أيام'),
      'notice': tr(
        'Notice: Asking price decrease is a seller concession, not confirmed transaction equity.',
        'ملاحظة: خفض السعر المطلوب هو تنازل من البائع وليس قيمة صفقة مؤكدة بعد.',
      ),
    },
    {
      'badge': tr('High Demand Season', 'موسم طلب مرتفع'),
      'badgeBg': AqariColors.secondary,
      'badgeFg': Colors.white,
      'subBadge': tr('Sidi Abdel Rahman • North Coast', 'سيدي عبد الرحمن • الساحل الشمالي'),
      'title': tr('Marassi Marina Waterfront Suite #304', 'جناح مراسي مارينا على الواجهة البحرية #304'),
      'loc': tr('Marina Views, Sidi Abdel Rahman • 185 m²', 'إطلالات المارينا، سيدي عبد الرحمن • 185 م²'),
      'region': 'North Coast',
      'type': tr('Waterfront', 'واجهة بحرية'),
      'asking': tr('13.50M', '13.50 مليون'),
      'askingSub': tr('Unchanged (Firm)', 'ثابت (بدون تغيير)'),
      'strike': false,
      'aiEst': tr('14.80M', '14.80 مليون'),
      'buffer': tr('+8.8% Buffer', '+8.8% هامش أمان'),
      'yieldLabel': tr('Est. Rental Yield', 'العائد الإيجاري المتوقع'),
      'yieldVal': tr('11.20% Seasonal', '11.20% موسمي'),
      'roi': '+64.50%',
      'timeline': tr('Added: Nov 04, 2024 • Algorithm re-indexed yesterday', 'أُضيف: 04 نوفمبر 2024 • أُعيدت الفهرسة أمس'),
      'notice': null,
    },
    {
      'badge': tr('Guaranteed Leaseback 12.8%', 'عقد إعادة تأجير مضمون 12.8%'),
      'badgeBg': AqariColors.secondaryFixed,
      'badgeFg': AqariColors.onSecondaryFixed,
      'subBadge': tr('CBD • New Administrative Capital', 'منطقة الأعمال المركزية • العاصمة الإدارية'),
      'title': tr('Iconic Tower Serviced Office 14B', 'مكتب فندقي بالبرج الأيقوني 14B'),
      'loc': tr('Central Business District, New Capital • 140 m²', 'حي المال والأعمال، العاصمة الإدارية • 140 م²'),
      'region': 'New Capital',
      'type': tr('Commercial', 'تجاري'),
      'asking': tr('9.20M', '9.20 مليون'),
      'askingSub': tr('Includes fit-out', 'شامل التشطيب والتجهيز'),
      'strike': false,
      'aiEst': tr('9.90M', '9.90 مليون'),
      'buffer': tr('+7.6% Buffer', '+7.6% هامش أمان'),
      'yieldLabel': tr('Contractual Yield', 'العائد التعاقدي'),
      'yieldVal': tr('12.80% Fixed', '12.80% ثابت'),
      'roi': '+78.00%',
      'timeline': tr('Added: Nov 28, 2024 • Developer commercial promo', 'أُضيف: 28 نوفمبر 2024 • عرض تجاري من المطور'),
      'notice': null,
    },
    {
      'badge': tr('Reanalysis Due', 'يستلزم إعادة تحليل'),
      'badgeBg': AqariColors.secondaryFixedDim,
      'badgeFg': AqariColors.onSecondaryFixedVariant,
      'subBadge': tr('Hassan Allam • New Cairo', 'حسن علام • القاهرة الجديدة'),
      'title': tr('Swan Lake Lakefront Townhouse V14', 'تاون هاوس سوان ليك مطل على البحيرة V14'),
      'loc': tr('First Settlement, New Cairo • 270 m²', 'التجمع الأول، القاهرة الجديدة • 270 م²'),
      'region': 'New Cairo',
      'type': tr('Townhouse', 'تاون هاوس'),
      'asking': tr('14.20M', '14.20 مليون'),
      'askingSub': tr('14.50M (-300K)', '14.50 مليون (-300 ألف)'),
      'strike': true,
      'aiEst': tr('14.90M', '14.90 مليون'),
      'buffer': tr('+4.9% Buffer', '+4.9% هامش أمان'),
      'yieldLabel': tr('Est. Net Yield', 'صافي العائد المتوقع'),
      'yieldVal': '8.32%',
      'roi': '+52.10%',
      'timeline': tr('Added: Sep 18, 2024 • Area comp index increased +3.2%', 'أُضيف: 18 سبتمبر 2024 • ارتفع مؤشر المقارنات بالمنطقة +3.2%'),
      'notice': null,
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AqariColors.primaryContainer,
          behavior: SnackBarBehavior.floating,
          content: Text(
            msg,
            style: AqariTypography.bodySm.copyWith(color: Colors.white),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = _cards.where((c) {
      if (query.isNotEmpty) {
        final match = (c['title'] as String).toLowerCase().contains(query) ||
            (c['loc'] as String).toLowerCase().contains(query);
        if (!match) return false;
      }
      if (_selectedChip == 'Price Drop (2)') return c['strike'] == true;
      if (_selectedChip == 'High Yield >9% (2)') {
        return (c['yieldVal'] as String).contains('11.20') ||
            (c['yieldVal'] as String).contains('12.80');
      }
      if (_selectedChip == 'Sheikh Zayed') {
        return c['region'] == 'Sheikh Zayed';
      }
      if (_selectedChip == 'New Cairo') {
        return c['region'] == 'New Cairo';
      }
      if (_selectedChip == 'North Coast') {
        return c['region'] == 'North Coast';
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: Column(
        children: [
          // Header Shell
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
            color: AqariColors.surface.withValues(alpha: 0.94),
            child: SafeArea(
              bottom: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                tr('Investor Watchlist', 'قائمة مراقبة المستثمر'),
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primaryContainer,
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
                                      .withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr('INVESTOR', 'مستثمر'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSecondaryContainer,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            tr('AQARI LUXURY', 'عقاري الفاخرة'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ],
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
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryContainer.withValues(
                              alpha: 0.6,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr(
                              '• INVESTOR INTELLIGENCE • OPPORTUNITY RADAR',
                              '• ذكاء المستثمر • رادار الفرص',
                            ),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                              fontSize: 9,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          _MiniIconSquare(
                            icon: Icons.file_download_outlined,
                            onTap: () => _toast(
                              tr(
                                'Exporting watchlist radar CSV...',
                                'جارٍ تصدير بيانات رادار المراقبة CSV...',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr('Investment Watchlist', 'قائمة المراقبة الاستثمارية'),
                    style: AqariTypography.headlineMd.copyWith(
                      color: AqariColors.primaryContainer,
                    ),
                  ),
                  Text(
                    tr(
                      'Actively track monitored opportunities, asking price updates, and algorithmic valuation shifts.',
                      'تتبّع الفرص المرصودة وتحديثات الأسعار المطلوبة وتغيّرات التقييم الخوارزمي لحظياً.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4 KPI Cards Grid (compact rectangles side-by-side)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 4 : 2;
                      final cards = [
                        _WatchKpiCard(
                          title: tr('Saved Opportunities', 'الفرص المحفوظة'),
                          value: tr('4 Properties', '4 عقارات'),
                          sub: tr('Active monitoring', 'مراقبة نشطة'),
                          icon: Icons.visibility_outlined,
                        ),
                        _WatchKpiCard(
                          title: tr('Price Updates', 'تحديثات الأسعار'),
                          value: tr('2 Verified', '2 موثّق'),
                          sub: tr('Adjustments logged', 'تعديلات مسجّلة'),
                          icon: Icons.trending_down,
                        ),
                        _WatchKpiCard(
                          title: tr('AI Valuation Shifts', 'تحولات تقييم الذكاء الاصطناعي'),
                          value: tr('3 Accrued', '3 متراكمة'),
                          sub: tr('Quarterly comp revisions', 'مراجعات ربع سنوية'),
                          icon: Icons.insights,
                        ),
                        _WatchKpiCard(
                          title: tr('Reanalysis Recommended', 'موصى بإعادة التحليل'),
                          value: tr('1 Asset', 'أصل واحد'),
                          sub: tr('Comps shifted >5%', 'تغيّر المقارنات >5%'),
                          icon: Icons.sync_problem_outlined,
                        ),
                      ];
                      return GridView.builder(
                        itemCount: cards.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 90,
                        ),
                        itemBuilder: (_, i) => cards[i],
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'ⓘ Counts reflect actively tracked pipeline opportunities only.',
                      'ⓘ تعكس الأعداد الفرص قيد التتبّع النشط حالياً فقط.',
                    ),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.outline,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Search Bar
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search,
                          size: 19,
                          color: AqariColors.outline,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: tr(
                                'Search compound, developer, or unit code...',
                                'ابحث عن كمبوند أو مطور أو كود وحدة...',
                              ),
                              hintStyle: AqariTypography.bodySm.copyWith(
                                color: AqariColors.outline,
                              ),
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.tune,
                          size: 18,
                          color: AqariColors.outline,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Filter Chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _chips.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final label = _chips[i];
                        final active = label == _selectedChip;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedChip = label),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.primaryContainer
                                  : AqariColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _chipLabel(label),
                              style: AqariTypography.labelMd.copyWith(
                                color: active
                                    ? Colors.white
                                    : AqariColors.onSurface,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Sort Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _sortBy,
                            isDense: true,
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.primaryContainer,
                            ),
                            items: [
                              'Recently Updated',
                              'Recently Added',
                              'Lowest Asking Price',
                              'Highest Asking Price',
                              'Highest Est. Yield',
                              'Highest Est. ROI',
                            ]
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(
                                      tr(
                                        'Sort by: ${_sortLabel(e)}',
                                        'الترتيب حسب: ${_sortLabel(e)}',
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _sortBy = v);
                            },
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.verified,
                            size: 14,
                            color: AqariColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tr('Verified inputs', 'مدخلات موثّقة'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Watchlist Feed Cards
                  ...filtered.map((card) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  children: [
                                    AqariPropertyImage(
                                      unitId: (card['title'] ?? '').hashCode,
                                      unitType: (card['title'] ?? '').toString(),
                                      title: (card['title'] ?? '').toString(),
                                      imageUrl: card['imageUrl'] as String?,
                                      width: double.infinity,
                                      height: 158,
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      right: 44,
                                      child: Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: card['badgeBg'] as Color,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              card['badge'] as String,
                                              style: AqariTypography.labelSm
                                                  .copyWith(
                                                    color: card['badgeFg']
                                                        as Color,
                                                    fontSize: 9,
                                                  ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AqariColors
                                                  .primaryContainer
                                                  .withValues(alpha: 0.85),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              card['subBadge'] as String,
                                              style: AqariTypography.labelSm
                                                  .copyWith(
                                                    color: Colors.white,
                                                    fontSize: 9,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: CircleAvatar(
                                        radius: 15,
                                        backgroundColor: AqariColors
                                            .surfaceContainerLowest
                                            .withValues(alpha: 0.92),
                                        child: const Icon(
                                          Icons.bookmark,
                                          size: 16,
                                          color: AqariColors.secondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          card['title'] as String,
                                          style: AqariTypography.headlineSm
                                              .copyWith(
                                                color: AqariColors
                                                    .primaryContainer,
                                                fontSize: 16,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          card['loc'] as String,
                                          style: AqariTypography.bodySm
                                              .copyWith(
                                                color: AqariColors
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AqariColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      card['type'] as String,
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.primaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AqariColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tr('ASKING PRICE', 'السعر المطلوب'),
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color: AqariColors
                                                      .onSurfaceVariant,
                                                  fontSize: 9,
                                                ),
                                          ),
                                          Text(
                                            '${card['asking']} ${tr('EGP', 'ج.م')}',
                                            style: AqariTypography.headlineSm
                                                .copyWith(
                                                  color: AqariColors
                                                      .primaryContainer,
                                                  fontSize: 16,
                                                ),
                                          ),
                                          Text(
                                            card['askingSub'] as String,
                                            style: AqariTypography.bodySm
                                                .copyWith(
                                                  color: AqariColors.outline,
                                                  decoration:
                                                      (card['strike'] as bool)
                                                          ? TextDecoration
                                                                .lineThrough
                                                          : null,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tr(
                                              'AI BENCHMARK VALUE',
                                              'القيمة المرجعية للذكاء الاصطناعي',
                                            ),
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color: AqariColors
                                                      .onSurfaceVariant,
                                                  fontSize: 9,
                                                ),
                                          ),
                                          Text(
                                            '${card['aiEst']} ${tr('EGP', 'ج.م')}',
                                            style: AqariTypography.headlineSm
                                                .copyWith(
                                                  color:
                                                      AqariColors.emeraldText,
                                                  fontSize: 16,
                                                ),
                                          ),
                                          Text(
                                            card['buffer'] as String,
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color:
                                                      AqariColors.emeraldText,
                                                  fontSize: 10,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          card['yieldLabel'] as String,
                                          style: AqariTypography.labelSm
                                              .copyWith(
                                                color: AqariColors
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                        Text(
                                          card['yieldVal'] as String,
                                          style: AqariTypography.labelLg
                                              .copyWith(
                                                color: AqariColors
                                                    .primaryContainer,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tr(
                                            'Est. 5-Yr ROI',
                                            'عائد الاستثمار المتوقع (5 سنوات)',
                                          ),
                                          style: AqariTypography.labelSm
                                              .copyWith(
                                                color: AqariColors
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                        Text(
                                          card['roi'] as String,
                                          style: AqariTypography.labelLg
                                              .copyWith(
                                                color: AqariColors.emeraldText,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                card['timeline'] as String,
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                              if (card['notice'] != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  card['notice'] as String,
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.outline,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor:
                                            AqariColors.surfaceContainer,
                                        foregroundColor:
                                            AqariColors.primaryContainer,
                                        side: BorderSide.none,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                      ),
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(
                                            AqariRouteNames
                                                .watchlistPropertyTracking,
                                          ),
                                      child: Text(tr('Track', 'تتبّع')),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor:
                                            AqariColors.surfaceContainer,
                                        foregroundColor:
                                            AqariColors.primaryContainer,
                                        side: BorderSide.none,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                      ),
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(
                                            AqariRouteNames
                                                .investmentAnalysisComparison,
                                          ),
                                      child: Text(tr('Compare', 'مقارنة')),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AqariColors.primaryContainer,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                      ),
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(
                                            AqariRouteNames
                                                .investmentPropertyAnalysis,
                                          ),
                                      child: Text(tr('Run Analysis', 'تحليل')),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )),

                  // Configure Watchlist Instant Alerts Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryContainer.withValues(
                              alpha: 0.7,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.tune,
                            color: AqariColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'Configure Watchlist Instant Alerts',
                                  'ضبط تنبيهات قائمة المراقبة الفورية',
                                ),
                                style: AqariTypography.labelLg.copyWith(
                                  color: AqariColors.primaryContainer,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                tr(
                                  'Push alerts for >2% price cuts or comp updates',
                                  'إشعارات فورية لخفض السعر >2% أو تحديثات المقارنات',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.primaryContainer,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pushNamed(
                            AqariRouteNames.watchlistAlertSettings,
                          ),
                          child: Text(tr('Open Alert Settings', 'إعدادات التنبيهات')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Investor Bottom Nav (Watchlist active = 2)
          const AqariBottomNav(currentIndex: 2, investorMode: true),
        ],
      ),
    );
  }
}

class _MiniIconSquare extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MiniIconSquare({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: AqariColors.primaryContainer),
      ),
    );
  }
}

class _WatchKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String sub;
  final IconData icon;

  const _WatchKpiCard({
    required this.title,
    required this.value,
    required this.sub,
    required this.icon,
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
                  color: AqariColors.secondaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, size: 15, color: AqariColors.secondary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.headlineSm.copyWith(
                    color: AqariColors.primaryContainer,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  sub,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
