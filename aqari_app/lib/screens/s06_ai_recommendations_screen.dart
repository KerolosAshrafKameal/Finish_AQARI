import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

enum RecState { active, loading, nomatch, missing, offline }

class AiRecommendationsScreen extends StatefulWidget {
  const AiRecommendationsScreen({super.key});

  @override
  State<AiRecommendationsScreen> createState() =>
      _AiRecommendationsScreenState();
}

class _AiRecommendationsScreenState extends State<AiRecommendationsScreen> {
  RecState _state = RecState.active;
  final Set<int> _favorites = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() => AqariSupabaseService.instance.loadCatalogAndUserData());
  }

  String _formatPrice(double v) {
    final s = v.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final fromRight = s.length - i;
      if (i > 0 && fromRight % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.90),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: AqariColors.onSurface,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Text(
          tr('Recommended For You', 'موصى به لك'),
          style: AqariTypography.headlineSm,
        ),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand Header Banner
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.tune, size: 16, color: AqariColors.secondary),
                        const SizedBox(width: 4),
                        Text(tr('Preferences', 'التفضيلات'), style: AqariTypography.labelMd),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // State Simulator Toggle Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _stateChip(tr('Active Matches (3)', 'نتائج مطابقة (3)'), RecState.active),
                      _stateChip(tr('Loading', 'جاري التحميل'), RecState.loading),
                      _stateChip(tr('No Matches', 'لا توجد نتائج'), RecState.nomatch),
                      _stateChip(tr('Missing Profile', 'ملف غير مكتمل'), RecState.missing),
                      _stateChip(tr('Offline', 'غير متصل'), RecState.offline),
                    ],
                  ),
                ),
              ),
            ),

            if (_state == RecState.active) _buildActiveMatches(),
            if (_state == RecState.loading) _buildLoadingState(),
            if (_state == RecState.nomatch) _buildNoMatchState(),
            if (_state == RecState.missing) _buildMissingState(),
            if (_state == RecState.offline) _buildOfflineState(),
          ],
        ),
      ),
    );
  }

  Widget _stateChip(String label, RecState s) {
    final active = _state == s;
    return GestureDetector(
      onTap: () => setState(() => _state = s),
      child: Container(
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AqariColors.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AqariTypography.labelSm.copyWith(
            color:
                active ? AqariColors.onPrimary : AqariColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildActiveMatches() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Editorial Transparency Notice
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.insights,
                      size: 20,
                      color: AqariColors.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr('PERSONALIZED PORTFOLIO INTELLIGENCE', 'ذكاء المحفظة العقارية المخصص'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.secondary,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
                    'AQARI matches properties to your saved criteria, preferred Cairo districts, and investment parameters. Match scores reflect indicative feature compatibility.',
                    'تطابق عقاري العقارات مع معاييرك المحفوظة وأحياء القاهرة المفضلة ومعايير الاستثمار الخاصة بك، وتعكس نسب التطابق مدى ملاءمة المواصفات.',
                  ),
                  style: AqariTypography.bodySm,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Active Search Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AqariColors.primaryContainer.withValues(alpha: 0.04),
                  blurRadius: 8,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('Your Search Profile', 'ملف البحث الخاص بك'),
                            style: AqariTypography.headlineSm,
                          ),
                          Text(
                            tr(
                              'Updated 2 days ago • Recalculate anytime',
                              'محدّث منذ يومين • أعد الحساب في أي وقت',
                            ),
                            style: AqariTypography.labelSm,
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.edit,
                          size: 16,
                          color: AqariColors.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tr('Edit', 'تعديل'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _profileTag(Icons.location_on, tr('New Cairo & Sheikh Zayed', 'القاهرة الجديدة والشيخ زايد')),
                    _profileTag(Icons.payments, tr('18M – 45M EGP', '18 – 45 مليون ج.م')),
                    _profileTag(Icons.villa, tr('Standalone & Penthouse', 'فيلا مستقلة وبنتهاوس')),
                    _profileTag(Icons.square_foot, tr('≥ 350 m²', '≥ 350 م²')),
                    _profileTag(Icons.bed, tr('4+ Bedrooms', '4+ غرف نوم')),
                    _profileTag(Icons.savings, tr('Down payment ≤ 6M EGP', 'مقدم ≤ 6 مليون ج.م')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Top AI Matches Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(tr('Top AI Matches', 'أفضل الترشيحات الذكية'), style: AqariTypography.headlineSm),
              Text(tr('Ranked by Alignment', 'مرتبة حسب التوافق'), style: AqariTypography.labelSm),
            ],
          ),
          const SizedBox(height: 12),

          // Match Card 1 (96%)
          _buildMatchCard(
            index: 0,
            unitId: 1,
            unitType: 'Villa',
            topBadge: tr('Verified Developer ✓', 'مطور موثق ✓'),
            topBadgeDark: true,
            locationLabel: tr('MIVIDA • GOLDEN SQUARE', 'ميفيدا • المربع الذهبي'),
            title: tr('The Palm Sanctuary Villa', 'فيلا ملاذ النخيل'),
            matchPct: '96%',
            matchLabel: tr('High Alignment', 'تطابق عالٍ'),
            matchBg: AqariColors.tertiaryFixed,
            matchFg: const Color(0xFF002113),
            price: '34,500,000',
            subPrice: tr('Down payment: 5,750,000 EGP • 285k/mo', 'المقدم: 5,750,000 ج.م • 285 ألف/شهريًا'),
            statusTag: tr('Ready 2025', 'تسليم 2025'),
            statusGold: true,
            metrics: [
              (tr('Type', 'النوع'), tr('Villa', 'فيلا')),
              (tr('Area', 'المساحة'), tr('620 m²', '620 م²')),
              (tr('Bedrooms', 'الغرف'), tr('5 Beds', '5 غرف')),
              (tr('Pool', 'المسبح'), tr('Private', 'خاص')),
            ],
            reasons: [
              (tr('Prime New Cairo Golden Square location match.', 'موقع متميز يطابق المربع الذهبي بالقاهرة الجديدة.'), true),
              (tr('34.5M EGP fits safely within your 45M ceiling.', '34.5 مليون ج.م ضمن الحد الأقصى لميزانيتك البالغ 45 مليونًا.'), true),
              (tr('5.75M down payment satisfies ≤6M liquid cap.', 'المقدم البالغ 5.75 مليون ج.م يوافق حد السيولة ≤ 6 ملايين.'), true),
              (tr('620 m² exceeds your 350 m² space requirement.', 'مساحة 620 م² تتجاوز متطلبك البالغ 350 م².'), true),
            ],
          ),
          const SizedBox(height: 16),

          // Match Card 2 (91%)
          _buildMatchCard(
            index: 1,
            unitId: 2,
            unitType: 'Penthouse',
            topBadge: tr('Direct Owner Resale', 'إعادة بيع من المالك مباشرة'),
            topBadgeDark: false,
            locationLabel: tr('SODIC WEST • SHEIKH ZAYED', 'سوديك ويست • الشيخ زايد'),
            title: tr('Skyline Golf Penthouse', 'بنتهاوس سكاي لاين جولف'),
            matchPct: '91%',
            matchLabel: tr('High Value', 'قيمة مرتفعة'),
            matchBg: AqariColors.secondaryFixed,
            matchFg: AqariColors.onSecondaryFixed,
            price: '22,800,000',
            subPrice: tr('18% Cash Rebate Available', 'خصم نقدي 18% متاح'),
            subPriceGreen: true,
            statusTag: tr('Golf View', 'إطلالة جولف'),
            statusGold: false,
            metrics: [
              (tr('Type', 'النوع'), tr('Penthouse', 'بنتهاوس')),
              (tr('Area', 'المساحة'), tr('410 m²', '410 م²')),
              (tr('Bedrooms', 'الغرف'), tr('4 Beds', '4 غرف')),
              (tr('Level', 'الطابق'), tr('Duplex', 'دوبلكس')),
            ],
            reasons: [
              (tr('Matches Sheikh Zayed secondary location priority.', 'يطابق أولوية موقعك الثاني في الشيخ زايد.'), true),
              (tr('410 m² fulfills minimum 350 m² criteria.', 'مساحة 410 م² تلبي الحد الأدنى المطلوب 350 م².'), true),
              (tr('Exceptional value ratio per square meter in Allegria.', 'قيمة استثنائية للمتر المربع داخل أليجريا.'), true),
            ],
          ),
          const SizedBox(height: 16),

          // Match Card 3 (84%)
          _buildMatchCard(
            index: 2,
            unitId: 4,
            unitType: 'Townhouse',
            topBadge: tr('Ready to Move', 'جاهز للسكن'),
            topBadgeDark: false,
            locationLabel: tr('SWAN LAKE • NEW CAIRO', 'سوان ليك • القاهرة الجديدة'),
            title: tr('Limestone Townhouse', 'تاون هاوس لايمستون'),
            matchPct: '84%',
            matchLabel: tr('Alternative', 'بديل مناسب'),
            matchBg: AqariColors.surfaceContainerHighest,
            matchFg: AqariColors.onSurface,
            price: '18,500,000',
            subPrice: tr('4-Year Extended Resale Terms', 'خطة إعادة بيع ممتدة لمدة 4 سنوات'),
            statusTag: tr('Below Budget', 'أقل من الميزانية'),
            statusGold: false,
            metrics: [
              (tr('Type', 'النوع'), tr('Townhouse', 'تاون هاوس')),
              (tr('Area', 'المساحة'), tr('285 m²', '285 م²')),
              (tr('Bedrooms', 'الغرف'), tr('3+1 Beds', '3+1 غرف')),
              (tr('Garden', 'الحديقة'), tr('140 m²', '140 م²')),
            ],
            reasons: [
              (tr('Prime First Settlement location matches lifestyle profile.', 'موقع متميز في التجمع الأول يلائم أسلوب حياتك.'), true),
              (tr('Significant capital headroom (18.5M vs 45M ceiling).', 'فائض رأسمالي كبير (18.5 مليون مقارنة بسقف 45 مليونًا).'), true),
              (
                tr(
                  'Area (285 m²) is below target, compensated by 140 m² private landscaped terrace.',
                  'المساحة (285 م²) أقل من المستهدف، ويعوضها تراس وحديقة خاصة بمساحة 140 م².',
                ),
                false
              ),
            ],
          ),
          // Live Admin-Approved Listings from Verified Owners & Community
          ListenableBuilder(
            listenable: AqariAppState.instance,
            builder: (_, __) {
              final extraUnits = AqariAppState.instance.publishedUnits
                  .where((u) => u.unitId > 4)
                  .take(6)
                  .toList();
              if (extraUnits.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 22),
                  Text(
                    tr(
                      'Approved Listings Matching Egypt Market',
                      'إعلانات معتمدة حديثاً متاحة للطلب',
                    ),
                    style: AqariTypography.headlineSm,
                  ),
                  const SizedBox(height: 10),
                  ...extraUnits.map(
                    (AqariUnit unit) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          AqariAppState.instance.selectedUnit = unit;
                          Navigator.of(context)
                              .pushNamed(AqariRouteNames.propertyDetails);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 112,
                                height: 104,
                                child: AqariPropertyImage(
                                  unit: unit,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        unit.localizedTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AqariTypography.headlineSm.copyWith(
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${unit.district}, ${unit.city}',
                                        style: AqariTypography.bodySm,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${_formatPrice(unit.listedPrice)} ${tr('EGP', 'ج.م')}',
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
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),

          // Beyond Parameters
          Text(
            tr('Worth Exploring Beyond Parameters', 'فرص تستحق الاستكشاف خارج معاييرك'),
            style: AqariTypography.headlineSm,
          ),
          const SizedBox(height: 2),
          Text(
            tr(
              'Properties in alternative high-yield regions buyers with your profile also bookmarked.',
              'عقارات في مناطق بديلة عالية العائد حفظها مشترون لديهم نفس تفضيلاتك.',
            ),
            style: AqariTypography.bodySm,
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 165,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const AqariPropertyImage(
                        unitId: 40,
                        unitType: 'Chalet',
                        title: 'Red Sea Lagoon Chalet El Gouna',
                        fit: BoxFit.cover,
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
                            color: AqariColors.primaryContainer
                                .withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            tr('Red Sea Lagoon', 'بحيرة البحر الأحمر'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('EL GOUNA WATERFRONT', 'واجهة الجونة المائية'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr('Lagoon Island Signature Villa', 'فيلا جزيرة البحيرة المميزة'),
                        style: AqariTypography.headlineSm,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr('5 Beds • 540 m² • Private Marina Berth', '5 غرف • 540 م² • مرسى خاص'),
                        style: AqariTypography.bodySm,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tr('9.2% Projected Net Yield', 'عائد صافٍ متوقع 9.2%'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '42,000,000',
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary,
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
                          Row(
                            children: [
                              Text(tr('Explore', 'استكشاف'), style: AqariTypography.labelMd),
                              const Icon(Icons.chevron_right, size: 18),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: AqariColors.outline,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr(
                      'Compatibility scores are calculated algorithmically by cross-referencing your declared preferences with verified property attributes. They do not constitute financial advice, an official appraisal, or a guarantee of contract terms.',
                      'يتم حساب نسب التوافق خوارزميًا بمطابقة تفضيلاتك المعلنة مع خصائص العقارات الموثقة، ولا تمثل استشارة مالية أو تقييمًا رسميًا أو ضمانًا لشروط التعاقد.',
                    ),
                    style: AqariTypography.bodySm,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).pushNamed(AqariRouteNames.propertyPreferences),
              icon: const Icon(Icons.tune, color: AqariColors.secondary),
              label: Text(tr('Update Search Preferences', 'تحديث تفضيلات البحث')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AqariColors.surfaceContainerHigh,
                foregroundColor: AqariColors.onSurface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(
                context,
              ).pushNamed(AqariRouteNames.propertyListings),
              child: Text(
                tr('Browse All 142 Cairo Listings →', 'تصفح جميع عقارات القاهرة (142) ←'),
                style: AqariTypography.labelMd.copyWith(
                  color: AqariColors.outline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchCard({
    required int index,
    required int unitId,
    required String unitType,
    required String topBadge,
    required bool topBadgeDark,
    required String locationLabel,
    required String title,
    required String matchPct,
    required String matchLabel,
    required Color matchBg,
    required Color matchFg,
    required String price,
    required String subPrice,
    bool subPriceGreen = false,
    required String statusTag,
    required bool statusGold,
    required List<(String, String)> metrics,
    required List<(String, bool)> reasons,
  }) {
    final isFav = _favorites.contains(index);
    return Container(
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AqariColors.primaryContainer.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 208,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AqariPropertyImage(
                  unitId: unitId,
                  unitType: unitType,
                  title: title,
                  fit: BoxFit.cover,
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AqariColors.primary.withValues(alpha: 0.78),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.20),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  right: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: topBadgeDark
                              ? AqariColors.primaryContainer
                                  .withValues(alpha: 0.9)
                              : AqariColors.surfaceContainerLowest
                                  .withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          topBadge,
                          style: AqariTypography.labelSm.copyWith(
                            color: topBadgeDark
                                ? AqariColors.onPrimary
                                : AqariColors.onSurface,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isFav) {
                              _favorites.remove(index);
                            } else {
                              _favorites.add(index);
                            }
                          });
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AqariColors.surface.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: isFav
                                ? AqariColors.error
                                : AqariColors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 12,
                  right: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              locationLabel,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AqariColors.secondaryContainer,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: matchBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 14,
                                  color: matchFg,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  matchPct,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: matchFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            matchLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                price,
                                style: AqariTypography.headlineMd.copyWith(
                                  color: AqariColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                tr('EGP', 'ج.م'),
                                style: AqariTypography.labelMd.copyWith(
                                  color: AqariColors.secondary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            subPrice,
                            style: AqariTypography.labelSm.copyWith(
                              color: subPriceGreen
                                  ? AqariColors.tertiaryContainer
                                  : AqariColors.onSurfaceVariant,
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
                        color: statusGold
                            ? AqariColors.secondaryContainer
                            : AqariColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusTag,
                        style: AqariTypography.labelSm.copyWith(
                          color: statusGold
                              ? AqariColors.onSecondaryContainer
                              : AqariColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: metrics.map((m) {
                      return Expanded(
                        child: Column(
                          children: [
                            Text(
                              m.$1,
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.outline,
                              ),
                            ),
                            Text(
                              m.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AqariTypography.labelMd,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.psychology,
                            size: 16,
                            color: AqariColors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tr('Why AQARI Matched This Listing', 'سبب ترشيح عقاري لهذا العقار'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ...reasons.map((r) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                r.$2 ? Icons.check_circle : Icons.info_outline,
                                size: 16,
                                color: r.$2
                                    ? AqariColors.tertiaryFixedDim
                                    : AqariColors.secondary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(r.$1, style: AqariTypography.bodySm),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.propertyDetails),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.primaryContainer,
                            foregroundColor: AqariColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(tr('View Details', 'عرض التفاصيل')),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _iconActionBox(Icons.balance, AqariColors.onSurface),
                    const SizedBox(width: 8),
                    _iconActionBox(Icons.chat_outlined, AqariColors.secondary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconActionBox(IconData icon, Color color) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  Widget _profileTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AqariColors.secondary),
          const SizedBox(width: 4),
          Text(text, style: AqariTypography.labelSm),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AqariColors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AqariColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            tr('Curating Your Portfolio', 'جارٍ إعداد ترشيحاتك'),
            style: AqariTypography.headlineSm,
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Matching current inventory in New Cairo & Sheikh Zayed against your investment parameters...',
              'مطابقة الوحدات المتاحة في القاهرة الجديدة والشيخ زايد مع معاييرك الاستثمارية...',
            ),
            textAlign: TextAlign.center,
            style: AqariTypography.bodySm,
          ),
        ],
      ),
    );
  }

  Widget _buildNoMatchState() {
    return _centerFeedbackState(
      icon: Icons.filter_alt_off,
      bg: AqariColors.secondaryContainer,
      fg: AqariColors.onSecondaryContainer,
      title: tr('No Exact Matches Found', 'لا توجد نتائج مطابقة تمامًا'),
      subtitle: tr(
        'No active listings fully satisfy all 8 strict criteria simultaneously. Expanding your budget by 10% or widening your area preference reveals 14 viable residences.',
        'لا توجد وحدات متاحة تستوفي المعايير الثمانية الدقيقة معًا. توسيع الميزانية بنسبة 10% أو توسيع نطاق المنطقة يكشف 14 وحدة مناسبة.',
      ),
      ctaLabel: tr('Reset to Default Profile', 'العودة للملف الافتراضي'),
      onPressed: () => setState(() => _state = RecState.active),
    );
  }

  Widget _buildMissingState() {
    return _centerFeedbackState(
      icon: Icons.assignment_add,
      bg: AqariColors.surfaceContainerHigh,
      fg: AqariColors.secondary,
      title: tr('Complete Your Investor Profile', 'أكمل ملفك الاستثماري'),
      subtitle: tr(
        'To receive tailored property recommendations with accurate financing breakdown, specify your preferred Egyptian districts, unit type, and target delivery timeframe.',
        'للحصول على ترشيحات عقارية مخصصة مع تفاصيل تمويل دقيقة، حدد الأحياء المصرية المفضلة ونوع الوحدة وموعد التسليم المستهدف.',
      ),
      ctaLabel: tr('Set Up Search Profile', 'إعداد ملف البحث'),
      onPressed: () => setState(() => _state = RecState.active),
    );
  }

  Widget _buildOfflineState() {
    return _centerFeedbackState(
      icon: Icons.cloud_off,
      bg: AqariColors.errorContainer,
      fg: AqariColors.onErrorContainer,
      title: tr('Recommendation Service Offline', 'خدمة التوصيات غير متصلة'),
      subtitle: tr(
        'We are unable to reach the AQARI valuation network. Cached properties may not show updated developer incentives.',
        'تعذر الوصول إلى شبكة تقييم عقاري. قد لا تعرض العقارات المحفوظة أحدث عروض المطورين.',
      ),
      ctaLabel: tr('Retry Connection', 'إعادة الاتصال'),
      onPressed: () => setState(() => _state = RecState.active),
    );
  }

  Widget _centerFeedbackState({
    required IconData icon,
    required Color bg,
    required Color fg,
    required String title,
    required String subtitle,
    required String ctaLabel,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: fg),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AqariTypography.headlineMd,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AqariTypography.bodyMd.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AqariColors.primaryContainer,
                foregroundColor: AqariColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(ctaLabel),
            ),
          ),
        ],
      ),
    );
  }
}
