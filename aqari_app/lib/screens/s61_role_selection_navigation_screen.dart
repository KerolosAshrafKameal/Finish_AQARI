import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class RoleSelectionNavigationScreen extends StatefulWidget {
  const RoleSelectionNavigationScreen({super.key});

  @override
  State<RoleSelectionNavigationScreen> createState() =>
      _RoleSelectionNavigationScreenState();
}

class _RoleSelectionNavigationScreenState
    extends State<RoleSelectionNavigationScreen> {
  bool _investorActive = true;
  bool _sellerActive = false;
  int _activeHub = 0; // 0: Buyer, 1: Investor, 2: Seller
  int _navPreviewTab = 0;

  @override
  Widget build(BuildContext context) {
    final configuredCount =
        1 + (_investorActive ? 1 : 0) + (_sellerActive ? 1 : 0);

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
        centerTitle: true,
        title: Text(
          tr('Role Selection', 'اختيار الدور'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.hub,
                          size: 14, color: AqariColors.onSecondaryContainer),
                      const SizedBox(width: 5),
                      Text(
                        tr(
                          'AQARI Multi-Role Architecture • Unified Account',
                          'نظام عقاري متعدد الأدوار • حساب موحد',
                        ),
                        style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSecondaryContainer),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('Tailor Your AQARI Experience', 'خصّص تجربتك في عقاري'),
                        style: AqariTypography.headlineLg
                            .copyWith(color: AqariColors.primary),
                      ),
                    ),
                    Image.asset('assets/images/logo.png', height: 34),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
                    'Select the role that fits your real estate journey across buying, investing, or selling.',
                    'اختر الدور الذي يناسب رحلتك العقارية سواء للشراء أو الاستثمار أو البيع.',
                  ),
                  style: AqariTypography.bodyMd
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: configuredCount / 3,
                    minHeight: 6,
                    backgroundColor: AqariColors.surfaceContainerHigh,
                    valueColor:
                        const AlwaysStoppedAnimation(AqariColors.primary),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        tr(
                          '$configuredCount of 3 Roles Configured',
                          'تم إعداد $configuredCount من 3 أدوار',
                        ),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.outline)),
                    Text(tr('Tri-Role Synced', 'مزامنة ثلاثية'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.secondary)),
                  ],
                ),
                const SizedBox(height: 18),

                // Role Card A: Buyer
                _roleCard(
                  badge: tr('PRIMARY ROLE', 'الدور الأساسي'),
                  badgeBg: AqariColors.primary,
                  badgeFg: AqariColors.onPrimary,
                  icon: Icons.villa,
                  title: tr('Property Buyer', 'مشتري عقار'),
                  subtitle: tr(
                    'Acquisition & Curated Living',
                    'الشراء والسكن المميز',
                  ),
                  desc: tr(
                    'Find, inspect & acquire luxury Egyptian properties with CBE escrow security.',
                    'ابحث وعاين وتملّك أرقى العقارات في مصر مع حماية حساب الضمان.',
                  ),
                  bullets: [
                    tr(
                      'Discover curated developments & resale listings',
                      'استكشف المشروعات المختارة ووحدات إعادة البيع',
                    ),
                    tr(
                      'Side-by-side comparison & AI automated valuation',
                      'مقارنة شاملة وتقييم آلي بالذكاء الاصطناعي',
                    ),
                    tr(
                      '1-tap VIP private viewing booking & snagging',
                      'حجز معاينة خاصة بلمسة واحدة وفحص الاستلام',
                    ),
                    tr(
                      'CBE tripartite escrow purchase & milestone tracking',
                      'شراء آمن عبر حساب الضمان وتتبع مراحل التعاقد',
                    ),
                  ],
                  active: true,
                  footerLeft: tr('● DEFAULT MODE', '● الوضع الافتراضي'),
                  footerLeftColor: AqariColors.emeraldText,
                  footerRight: tr(
                    'Active • Continue as Buyer →',
                    'نشط • المتابعة كمشتري ←',
                  ),
                  onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                    AqariRouteNames.home,
                    (r) => false,
                  ),
                ),
                const SizedBox(height: 16),

                // Role Card B: Investor
                _roleCard(
                  badge: tr('HIGH-YIELD PORTFOLIO', 'محفظة عالية العائد'),
                  badgeBg: AqariColors.secondary,
                  badgeFg: AqariColors.onSecondary,
                  icon: Icons.analytics_outlined,
                  title: tr('Property Investor', 'مستثمر عقاري'),
                  subtitle: tr(
                    'Yield, ROI & Off-Plan Allocations',
                    'العائد والاستثمار والمشروعات الجديدة',
                  ),
                  desc: tr(
                    'Data-driven analytics, ROI calculations, off-plan launches & rental yield tracking.',
                    'تحليلات مدعومة بالبيانات وحسابات العائد ومتابعة عوائد الإيجار.',
                  ),
                  bullets: [
                    tr(
                      'AI price forecasting & market appreciation charts',
                      'توقعات الأسعار ومخططات نمو القيمة السوقية',
                    ),
                    tr(
                      'Automated ROI, net yield & capital gains calculator',
                      'حاسبة آلية للعائد على الاستثمار وصافي الربح',
                    ),
                    tr(
                      'Exclusive off-plan developer allocations & VIP launches',
                      'طروحات حصرية من المطورين وإطلاقات VIP',
                    ),
                    tr(
                      'Unified asset ledger & quarterly rental yield statements',
                      'سجل أصول موحد وتقارير عوائد إيجارية ربع سنوية',
                    ),
                  ],
                  active: _investorActive,
                  footerLeft: _investorActive
                      ? tr('Activated on Account', 'مفعّل في الحساب')
                      : tr('Tap to enable', 'اضغط للتفعيل'),
                  footerLeftColor: AqariColors.onSecondaryContainer,
                  footerRight: tr(
                    'Switch to Investor View',
                    'التبديل لوضع المستثمر',
                  ),
                  onTap: () =>
                      setState(() => _investorActive = !_investorActive),
                ),
                const SizedBox(height: 16),

                // Role Card C: Seller & Owner
                _roleCard(
                  badge: tr('DIRECT LISTING', 'إدراج مباشر'),
                  badgeBg: AqariColors.surfaceVariant,
                  badgeFg: AqariColors.onSurfaceVariant,
                  icon: Icons.real_estate_agent,
                  title: tr('Seller & Owner', 'البائع والمالك'),
                  subtitle: tr(
                    'Direct Sale & Verified Escrow',
                    'بيع مباشر وضمان موثق',
                  ),
                  desc: tr(
                    'List, price & close transactions directly with qualified Egyptian & Gulf buyers.',
                    'اعرض وسعّر وأتمم الصفقات مباشرة مع مشترين موثوقين.',
                  ),
                  bullets: [
                    tr(
                      'Direct 5-step property listing with AI pricing guidance',
                      'إضافة عقار في 5 خطوات مع تسعير استرشادي بالذكاء الاصطناعي',
                    ),
                    tr(
                      'Integrated viewing schedule & private tour management',
                      'جدولة المعاينات وإدارة الجولات الخاصة بسهولة',
                    ),
                    tr(
                      'Real-time purchase offers & tripartite escrow tracking',
                      'عروض شراء فورية ومتابعة مراحل الضمان',
                    ),
                    tr(
                      'Regulated earnings ledger & transparent Form 14 clearance',
                      'سجل أرباح منظم وشفافية كاملة في التحويلات',
                    ),
                  ],
                  active: _sellerActive,
                  footerLeft: tr(
                    'Ready to activate (No fees)',
                    'جاهز للتفعيل (بدون رسوم)',
                  ),
                  footerLeftColor: AqariColors.outline,
                  footerRight: _sellerActive
                      ? tr('Active Seller Mode', 'وضع البائع نشط')
                      : tr('+ Tap to Activate', '+ اضغط للتفعيل'),
                  onTap: () => setState(() => _sellerActive = !_sellerActive),
                ),
                const SizedBox(height: 22),

                // Active Mode Quick-Switcher
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.switch_account,
                                  color: AqariColors.secondary),
                              const SizedBox(width: 8),
                              Text(
                                  tr('Active Mode Quick-Switcher',
                                      'التبديل السريع للأدوار'),
                                  style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.primary, fontSize: 16)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(tr('In-App Drawer', 'قائمة سريعة'),
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSurfaceVariant,
                                    fontSize: 9)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _switcherRow(
                        idx: 0,
                        icon: Icons.villa,
                        title: tr('Buyer Dashboard', 'لوحة المشتري'),
                        subtitle: tr(
                          'Curated feed, snagging & escrow offers',
                          'عروض مختارة وفحص التسليم وطلبات الشراء',
                        ),
                        badge: _activeHub == 0
                            ? tr('ACTIVE NOW', 'نشط الآن')
                            : null,
                      ),
                      const SizedBox(height: 6),
                      _switcherRow(
                        idx: 1,
                        icon: Icons.query_stats,
                        title: tr('Investor Mode', 'وضع المستثمر'),
                        subtitle: tr(
                          'Portfolio analysis, capital yields & off-plan launch slots',
                          'تحليل المحفظة والعوائد والفرص الاستثمارية',
                        ),
                        badge: _activeHub == 1
                            ? tr('ACTIVE NOW', 'نشط الآن')
                            : null,
                      ),
                      const SizedBox(height: 6),
                      _switcherRow(
                        idx: 2,
                        icon: Icons.add_home_work,
                        title: tr('Seller Mode', 'وضع المالك والبائع'),
                        subtitle: tr(
                          'Tap to activate listing engine for your account',
                          'إدارة عقاراتك وإعلاناتك وطلبات المعاينة',
                        ),
                        badge: tr('2-min Setup', 'إعداد خلال دقيقتين'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Dynamic Bottom Nav Matrix
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        tr('Dynamic Bottom Nav Matrix',
                            'شريط التنقل حسب الدور'),
                        style: AqariTypography.headlineSm
                            .copyWith(color: AqariColors.primary)),
                    Text(tr('Contextual Bars', 'أشرطة سياقية'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.secondary)),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      tr('Buyer Nav', 'قائمة المشتري'),
                      tr('Investor Nav', 'قائمة المستثمر'),
                      tr('Seller Nav', 'قائمة المالك'),
                    ]
                        .asMap()
                        .entries
                        .map((e) {
                      final active = _navPreviewTab == e.key;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _navPreviewTab = e.key),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.surfaceContainerLowest
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              e.value,
                              style: AqariTypography.labelMd.copyWith(
                                color: active
                                    ? AqariColors.primary
                                    : AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _navPreviewItems(_navPreviewTab),
                  ),
                ),
                const SizedBox(height: 16),

                // Session Continuity Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.bookmark_added_outlined,
                          color: AqariColors.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                tr('Instant Memory & Session Continuity',
                                    'استمرارية الجلسة والذاكرة الفورية'),
                                style: AqariTypography.labelLg
                                    .copyWith(color: AqariColors.primary)),
                            const SizedBox(height: 3),
                            Text(
                              tr(
                                'Account Preference Saved: Your active mode launches automatically on app open.',
                                'تم حفظ تفضيلات الحساب: يتم فتح التطبيق على دورك النشط تلقائياً.',
                              ),
                              style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant),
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

          // Sticky CTA
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: AqariColors.surface.withValues(alpha: 0.94),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.primary,
                    foregroundColor: AqariColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    final target = _activeHub == 1
                        ? AqariRouteNames.investorDashboard
                        : _activeHub == 2
                        ? AqariRouteNames.myProperties
                        : AqariRouteNames.home;
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil(target, (r) => false);
                  },
                  icon: const Icon(Icons.arrow_forward, size: 19),
                  label: Text(_activeHub == 1
                      ? tr(
                          'Save Preferences & Launch Investor Hub',
                          'حفظ التفضيلات وفتح مركز المستثمر',
                        )
                      : _activeHub == 2
                          ? tr(
                              'Save Preferences & Launch Seller Hub',
                              'حفظ التفضيلات وفتح مركز المالك',
                            )
                          : tr(
                              'Save Preferences & Launch Buyer Experience',
                              'حفظ التفضيلات وفتح تجربة المشتري',
                            )),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleCard({
    required String badge,
    required Color badgeBg,
    required Color badgeFg,
    required IconData icon,
    required String title,
    required String subtitle,
    required String desc,
    required List<String> bullets,
    required bool active,
    required String footerLeft,
    required Color footerLeftColor,
    required String footerRight,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AqariColors.primaryContainer
                  .withValues(alpha: active ? 0.08 : 0.03),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(badge,
                    style: AqariTypography.labelSm
                        .copyWith(color: badgeFg, fontSize: 9)),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 25, color: AqariColors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: AqariTypography.headlineSm
                              .copyWith(color: AqariColors.primary)),
                      Text(subtitle,
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.secondary)),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 13,
                  backgroundColor: active
                      ? AqariColors.primary
                      : AqariColors.surfaceContainerHigh,
                  child: Icon(active ? Icons.check : Icons.add,
                      size: 15,
                      color: active ? Colors.white : AqariColors.outline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(desc,
                style: AqariTypography.bodySm
                    .copyWith(color: AqariColors.onSurfaceVariant)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: bullets
                    .map((b) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text('•  $b',
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurface)),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(footerLeft,
                    style: AqariTypography.labelSm
                        .copyWith(color: footerLeftColor, fontSize: 10)),
                Text(footerRight,
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.primary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _switcherRow({
    required int idx,
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
  }) {
    final active = _activeHub == idx;
    return InkWell(
      onTap: () => setState(() => _activeHub = idx),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: active
              ? AqariColors.surfaceContainer
              : AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: active
                    ? AqariColors.primary
                    : AqariColors.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon,
                  size: 18,
                  color: active
                      ? AqariColors.onPrimary
                      : AqariColors.onSecondaryContainer),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title,
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primary)),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AqariColors.emeraldBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(badge,
                              style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.emeraldText, fontSize: 8)),
                        ),
                      ],
                    ],
                  ),
                  Text(subtitle,
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 11)),
                ],
              ),
            ),
            Icon(
              active
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 18,
              color: active ? AqariColors.primary : AqariColors.outline,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _navPreviewItems(int tab) {
    final labels = tab == 0
        ? [
            (Icons.explore, tr('Explore', 'استكشف')),
            (Icons.apartment, tr('Compounds', 'الكمبوندات')),
            (Icons.favorite_border, tr('Saved', 'المحفوظات')),
            (Icons.smart_toy_outlined, tr('Chatbot', 'الشات بوت')),
            (Icons.person_outline, tr('Profile', 'حسابي')),
          ]
        : tab == 1
            ? [
                (Icons.dashboard, tr('ROI Hub', 'مركز العوائد')),
                (Icons.insights, tr('Forecasting', 'التوقعات')),
                (Icons.pie_chart_outline, tr('Portfolio', 'المحفظة')),
                (Icons.notifications_none, tr('Launches', 'الطروحات')),
                (Icons.person_outline, tr('Profile', 'حسابي')),
              ]
            : [
                (Icons.store, tr('Listings', 'الإعلانات')),
                (Icons.calendar_month, tr('Tours', 'المعاينات')),
                (Icons.add_circle, tr('New', 'جديد')),
                (Icons.gavel, tr('Offers', 'العروض')),
                (Icons.account_balance_wallet, tr('Escrow', 'الضمان')),
              ];

    return labels.asMap().entries.map((e) {
      final isFirst = e.key == 0;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(e.value.$1,
              size: 21,
              color: isFirst ? AqariColors.primary : AqariColors.outline),
          const SizedBox(height: 3),
          Text(
            e.value.$2,
            style: AqariTypography.labelSm.copyWith(
              color: isFirst ? AqariColors.primary : AqariColors.outline,
              fontSize: 10,
            ),
          ),
        ],
      );
    }).toList();
  }
}
