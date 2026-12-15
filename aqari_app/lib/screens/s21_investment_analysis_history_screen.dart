import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class InvestmentAnalysisHistoryScreen extends StatefulWidget {
  const InvestmentAnalysisHistoryScreen({super.key});

  @override
  State<InvestmentAnalysisHistoryScreen> createState() =>
      _InvestmentAnalysisHistoryScreenState();
}

class _InvestmentAnalysisHistoryScreenState
    extends State<InvestmentAnalysisHistoryScreen> {
  String _selectedFilter = 'all';
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _compareIds = {};
  bool _bookmarked = false;

  List<Map<String, dynamic>> get _runs => [
    {
      'id': 'cairo-gate',
      'cat': 'below-comps',
      'status': tr('Active Feasibility', 'دراسة جدوى نشطة'),
      'statusBg': AqariColors.tertiaryContainer,
      'statusFg': AqariColors.tertiaryFixed,
      'location': tr('SHEIKH ZAYED • EMAAR MISR', 'الشيخ زايد • إعمار مصر'),
      'title': tr('Cairo Gate Penthouse P802', 'بنتهاوس كايرو جيت P802'),
      'date': tr('Dec 16 (Today)', '16 ديسمبر (اليوم)'),
      'asking': '16,800,000',
      'aiEst': '18,250,000',
      'upside': tr('+7.95% Upside', '+7.95% هامش صعود'),
      'yieldLabel': tr('Forecast Net Yield', 'صافي العائد المتوقع'),
      'yieldVal': '8.75%',
      'roi': '+67.18%',
      'archived': false,
    },
    {
      'id': 'marassi-suite',
      'cat': 'high-yield below-comps',
      'status': tr('High Demand Season', 'موسم طلب مرتفع'),
      'statusBg': AqariColors.secondaryFixed,
      'statusFg': AqariColors.onSecondaryFixed,
      'location': tr('SIDI ABDEL RAHMAN • NORTH COAST', 'سيدي عبد الرحمن • الساحل الشمالي'),
      'title': tr('Marassi Marina Suite #304', 'جناح مراسي مارينا #304'),
      'date': tr('Dec 10, 2024', '10 ديسمبر 2024'),
      'asking': '13,500,000',
      'aiEst': '14,800,000',
      'upside': tr('+8.80% Upside', '+8.80% هامش صعود'),
      'yieldLabel': tr('Forecast Net Yield', 'صافي العائد المتوقع'),
      'yieldVal': tr('11.20% (Seasonal)', '11.20% (موسمي)'),
      'roi': '+64.50%',
      'archived': false,
    },
    {
      'id': 'iconic-tower',
      'cat': 'commercial high-yield',
      'status': tr('Leaseback Guaranteed', 'إعادة تأجير مضمون'),
      'statusBg': AqariColors.primaryFixed,
      'statusFg': AqariColors.onPrimaryFixed,
      'location': tr('CBD • NEW ADMINISTRATIVE CAPITAL', 'حي المال • العاصمة الإدارية'),
      'title': tr('Iconic Tower Serviced Office 14B', 'مكتب فندقي بالبرج الأيقوني 14B'),
      'date': tr('Nov 28, 2024', '28 نوفمبر 2024'),
      'asking': '9,200,000',
      'aiEst': '9,900,000',
      'upside': tr('+7.60% Upside', '+7.60% هامش صعود'),
      'yieldLabel': tr('Contractual Yield', 'العائد التعاقدي'),
      'yieldVal': tr('12.80% Fixed', '12.80% ثابت'),
      'roi': '+78.00%',
      'archived': false,
    },
    {
      'id': 'swan-lake',
      'cat': 'archived',
      'status': tr('Archived Assessment', 'تقييم مؤرشف'),
      'statusBg': AqariColors.surfaceContainerHighest,
      'statusFg': AqariColors.onSurfaceVariant,
      'location': tr('FIRST SETTLEMENT • NEW CAIRO', 'التجمع الأول • القاهرة الجديدة'),
      'title': tr('Swan Lake Townhouse V14', 'تاون هاوس سوان ليك V14'),
      'date': tr('Nov 15, 2024', '15 نوفمبر 2024'),
      'asking': '14,200,000',
      'aiEst': '14,900,000',
      'upside': tr('+4.90% Upside', '+4.90% هامش صعود'),
      'yieldLabel': tr('Forecast Net Yield', 'صافي العائد المتوقع'),
      'yieldVal': '8.32%',
      'roi': '+52.10%',
      'archived': true,
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String msg) {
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
    final filtered = _runs.where((r) {
      final matchesFilter =
          _selectedFilter == 'all' ||
          (r['cat'] as String).contains(_selectedFilter);
      final matchesSearch =
          query.isEmpty ||
          (r['title'] as String).toLowerCase().contains(query) ||
          (r['location'] as String).toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();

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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(
                                'INVESTOR PORTFOLIO AUDIT',
                                'تدقيق محفظة المستثمر',
                              ),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                                letterSpacing: 0.9,
                              ),
                            ),
                            Text(
                              tr(
                                'Feasibility Run History',
                                'سجل تحليلات الجدوى',
                              ),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              tr(
                                'Archived property valuation logs & algorithmic yield forecasts',
                                'سجلات التقييم العقاري المؤرشفة وتوقعات العائد الخوارزمية',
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
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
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
                              tr('Live Index', 'مؤشر مباشر'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Search & Mini Stats Row
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search,
                                color: AqariColors.onSurfaceVariant,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchCtrl,
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: tr(
                                      'Search by compound, locale, or code...',
                                      'ابحث باسم الكمبوند أو المنطقة أو الكود...',
                                    ),
                                    hintStyle: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.outline,
                                    ),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.tune,
                                color: AqariColors.onSurfaceVariant,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStatBox(
                                label: tr('Analyzed Sum', 'إجمالي المحلَّل'),
                                value: tr('53.7M EGP', '53.7م ج.م'),
                                valueColor: AqariColors.primaryContainer,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniStatBox(
                                label: tr('Avg Net Yield', 'متوسط صافي العائد'),
                                value: '10.27%',
                                valueColor: AqariColors.emeraldText,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniStatBox(
                                label: tr('Avg Upside', 'متوسط الصعود'),
                                value: '+7.31%',
                                valueColor: AqariColors.primaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Filter Pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _HistoryFilterPill(
                          label: tr('All Analyses', 'كل التحليلات'),
                          count: '4',
                          active: _selectedFilter == 'all',
                          onTap: () => setState(() => _selectedFilter = 'all'),
                        ),
                        const SizedBox(width: 8),
                        _HistoryFilterPill(
                          label: tr('Below Market Comps', 'أقل من سعر السوق'),
                          count: '2',
                          active: _selectedFilter == 'below-comps',
                          onTap: () =>
                              setState(() => _selectedFilter = 'below-comps'),
                        ),
                        const SizedBox(width: 8),
                        _HistoryFilterPill(
                          label: tr('High Yield (>9%)', 'عائد مرتفع (>9%)'),
                          count: '2',
                          active: _selectedFilter == 'high-yield',
                          onTap: () =>
                              setState(() => _selectedFilter = 'high-yield'),
                        ),
                        const SizedBox(width: 8),
                        _HistoryFilterPill(
                          label: tr('Archived', 'المؤرشفة'),
                          count: '1',
                          active: _selectedFilter == 'archived',
                          onTap: () =>
                              setState(() => _selectedFilter = 'archived'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // History Cards List
                  ...filtered.map((run) {
                    final String id = run['id'] as String;
                    final bool archived = run['archived'] as bool;
                    final bool checked = _compareIds.contains(id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Opacity(
                        opacity: archived ? 0.88 : 1.0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: AqariColors.primaryContainer.withValues(
                                  alpha: 0.05,
                                ),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  AqariPropertyImage(
                                    unitId: run.hashCode,
                                    unitType: (run['title'] ?? 'Apartment')
                                        .toString(),
                                    title: (run['title'] ?? '').toString(),
                                    width: double.infinity,
                                    height: 158,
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
                                            AqariColors.primary.withValues(
                                              alpha: 0.78,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    left: 10,
                                    child: GestureDetector(
                                      onTap: () => setState(() {
                                        if (checked) {
                                          _compareIds.remove(id);
                                        } else {
                                          _compareIds.add(id);
                                        }
                                      }),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AqariColors.surface.withValues(
                                            alpha: 0.92,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              checked
                                                  ? Icons.check_box
                                                  : Icons
                                                      .check_box_outline_blank,
                                              size: 16,
                                              color:
                                                  AqariColors.primaryContainer,
                                            ),
                                            const SizedBox(width: 5),
                                             Text(
                                              tr('Compare', 'مقارنة'),
                                              style: AqariTypography.labelSm
                                                  .copyWith(
                                                    color: AqariColors
                                                        .primaryContainer,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: run['statusBg'] as Color,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        run['status'] as String,
                                        style: AqariTypography.labelSm.copyWith(
                                          color: run['statusFg'] as Color,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 12,
                                    left: 12,
                                    right: 12,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                run['location'] as String,
                                                style: AqariTypography.labelSm
                                                    .copyWith(
                                                      color: AqariColors
                                                          .secondaryFixed,
                                                    ),
                                              ),
                                              Text(
                                                run['title'] as String,
                                                style: AqariTypography
                                                    .headlineSm
                                                    .copyWith(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.2,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            run['date'] as String,
                                            style: AqariTypography.labelSm
                                                .copyWith(color: Colors.white),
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
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AqariColors.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                tr(
                                                  'Asking Price (Logged)',
                                                  'السعر المطلوب (مسجّل)',
                                                ),
                                                style: AqariTypography.labelSm
                                                    .copyWith(
                                                      color: AqariColors
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                              Text(
                                                '${run['asking']} ${tr('EGP', 'ج.م')}',
                                                style: AqariTypography.labelLg
                                                    .copyWith(
                                                      color: AqariColors
                                                          .primaryContainer,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                tr(
                                                  'AI Estimated Value',
                                                  'القيمة المقدّرة بالذكاء الاصطناعي',
                                                ),
                                                style: AqariTypography.labelSm
                                                    .copyWith(
                                                      color: AqariColors
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                              Text(
                                                '${run['aiEst']} ${tr('EGP', 'ج.م')}',
                                                style: AqariTypography.labelLg
                                                    .copyWith(
                                                      color: AqariColors
                                                          .emeraldText,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              Text(
                                                run['upside'] as String,
                                                style: AqariTypography.labelSm
                                                    .copyWith(
                                                      color: AqariColors
                                                          .emeraldText,
                                                    ),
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
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                decoration: BoxDecoration(
                                                  color: AqariColors
                                                      .surfaceContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Icon(
                                                  Icons.percent,
                                                  size: 16,
                                                  color: AqariColors
                                                      .primaryContainer,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      run['yieldLabel']
                                                          as String,
                                                      style: AqariTypography
                                                          .labelSm
                                                          .copyWith(
                                                            color: AqariColors
                                                                .onSurfaceVariant,
                                                          ),
                                                    ),
                                                    Text(
                                                      run['yieldVal'] as String,
                                                      style: AqariTypography
                                                          .labelMd
                                                          .copyWith(
                                                            color: AqariColors
                                                                .primaryContainer,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                decoration: BoxDecoration(
                                                  color: AqariColors
                                                      .surfaceContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Icon(
                                                  Icons.auto_graph,
                                                  size: 16,
                                                  color: AqariColors.secondary,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      tr(
                                                        '5-Yr Projected ROI',
                                                        'العائد المتوقع (5 سنوات)',
                                                      ),
                                                      style: AqariTypography
                                                          .labelSm
                                                          .copyWith(
                                                            color: AqariColors
                                                                .onSurfaceVariant,
                                                          ),
                                                    ),
                                                    Text(
                                                      run['roi'] as String,
                                                      style: AqariTypography
                                                          .labelMd
                                                          .copyWith(
                                                            color: AqariColors
                                                                .secondary,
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
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  AqariColors.primaryContainer,
                                              backgroundColor: AqariColors
                                                  .surfaceContainerHigh,
                                              side: BorderSide.none,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            onPressed: () => _showMsg(
                                              archived
                                                  ? tr(
                                                      'Unarchived & synced fresh comps.',
                                                      'تم فك الأرشفة وتحديث المقارنات.',
                                                    )
                                                  : tr(
                                                      'Re-analyzing ${run['title']}...',
                                                      'جارٍ إعادة تحليل ${run['title']}...',
                                                    ),
                                            ),
                                            icon: Icon(
                                              archived
                                                  ? Icons.restore
                                                  : Icons.refresh,
                                              size: 16,
                                            ),
                                            label: Text(
                                              archived
                                                  ? tr('Unarchive', 'فك الأرشفة')
                                                  : tr('Re-Analyze', 'إعادة تحليل'),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AqariColors.primaryContainer,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            onPressed: () => _showMsg(
                                              tr(
                                                'Opening feasibility snapshot...',
                                                'جارٍ فتح لقطة دراسة الجدوى...',
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.arrow_forward,
                                              size: 16,
                                            ),
                                            label: Text(
                                              archived
                                                  ? tr('Open Snapshot', 'فتح اللقطة')
                                                  : tr('Open Feasibility', 'فتح الدراسة'),
                                            ),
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
                      ),
                    );
                  }),

                  // Audit Preservation Note
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryFixed.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AqariColors.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'Audit Preservation & Immutability',
                                  'حفظ السجلات وعدم قابلية التعديل',
                                ),
                                style: AqariTypography.labelMd.copyWith(
                                  color: AqariColors.onSecondaryFixed,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                tr(
                                  'Historical analyses are permanently sealed snapshots. Re-analyzing automatically generates a new valuation run using updated live compound comps without tampering with prior records.',
                                  'التحليلات السابقة هي لقطات محمية ودائمة. إعادة التحليل تنشئ تشغيلاً تقييمياً جديداً بأسعار السوق المحدّثة دون تعديل السجلات القديمة.',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSecondaryContainer,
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
          ),

          // Sticky Bottom Action Dock
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            color: AqariColors.surface.withValues(alpha: 0.96),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_compareIds.length >= 2) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AqariColors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            tr(
                              '${_compareIds.length} Analyses Selected',
                              'تم اختيار ${_compareIds.length} تحليلات',
                            ),
                            style: AqariTypography.labelMd.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pushNamed(
                              AqariRouteNames.investmentAnalysisComparison,
                            ),
                            child: Text(
                              tr(
                                'Compare Valuation Shift →',
                                'مقارنة تحوّل التقييم ←',
                              ),
                              style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.secondaryFixed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                        AqariRouteNames.investmentPropertyAnalysis,
                      ),
                      icon: const Icon(Icons.add_chart, size: 19),
                      label: Text(
                        tr(
                          '+ Analyze New Property',
                          '+ تحليل عقار جديد',
                        ),
                        style: AqariTypography.labelLg,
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

class _MiniStatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _MiniStatBox({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AqariTypography.labelSm.copyWith(
              color: AqariColors.onSurfaceVariant,
              fontSize: 9,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AqariTypography.labelMd.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}

class _HistoryFilterPill extends StatelessWidget {
  final String label;
  final String count;
  final bool active;
  final VoidCallback onTap;

  const _HistoryFilterPill({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? AqariColors.primaryContainer
              : AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: AqariTypography.labelMd.copyWith(
                color: active ? Colors.white : AqariColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: active
                    ? Colors.white.withValues(alpha: 0.2)
                    : AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                count,
                style: AqariTypography.labelSm.copyWith(
                  color: active ? Colors.white : AqariColors.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
