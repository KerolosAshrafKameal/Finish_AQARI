import 'package:flutter/material.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  String get _lang => AqariAppState.instance.locale;
  String _themeMode = 'system';
  bool _savedFeedback = false;

  final List<Map<String, dynamic>> _notifications = [
    {
      'icon': Icons.auto_awesome,
      'title': 'Property Recommendations',
      'titleAr': 'ترشيحات العقارات',
      'subtitle': 'AI matches based on your investment & residential criteria',
      'subtitleAr': 'مقترحات ذكية بناءً على معاييرك الاستثمارية والسكنية',
      'value': true,
    },
    {
      'icon': Icons.villa,
      'title': 'New Matching Properties',
      'titleAr': 'عقارات جديدة مطابقة',
      'subtitle': 'Instant alert when a matching villa or penthouse is listed',
      'subtitleAr': 'تنبيه فوري عند إدراج فيلا أو بنتهاوس يطابق بحثك',
      'value': true,
    },
    {
      'icon': Icons.trending_up,
      'title': 'AI Price Prediction Updates',
      'titleAr': 'تحديثات توقع الأسعار بالذكاء الاصطناعي',
      'subtitle': 'Algorithmic valuations & price shifts on saved compounds',
      'subtitleAr': 'تقييمات ذكية وتغيرات الأسعار في الكمبوندات المحفوظة',
      'value': true,
    },
    {
      'icon': Icons.event_available,
      'title': 'Viewing Appointments',
      'titleAr': 'مواعيد المعاينة',
      'subtitle': 'Inspection schedules & private tour confirmations 24h prior',
      'subtitleAr': 'جداول المعاينة وتأكيدات الجولات الخاصة قبل الموعد بـ 24 ساعة',
      'value': true,
    },
    {
      'icon': Icons.real_estate_agent,
      'title': 'Purchase Request Updates',
      'titleAr': 'تحديثات طلبات الشراء',
      'subtitle': 'Step-by-step escrow & transaction status changes',
      'subtitleAr': 'متابعة حالة الضمان والمعاملة خطوة بخطوة',
      'value': true,
    },
    {
      'icon': Icons.verified,
      'title': 'Payment Verification',
      'titleAr': 'تأكيد الدفع',
      'subtitle': 'Official AQARI treasury confirmation notices',
      'subtitleAr': 'إشعارات التأكيد الرسمية من خزينة عقاري',
      'value': true,
    },
    {
      'icon': Icons.draw,
      'title': 'Contract Signing Updates',
      'titleAr': 'تحديثات توقيع العقود',
      'subtitle': 'Tripartite legal draft and deed readiness alerts',
      'subtitleAr': 'تنبيهات مسودة العقد الثلاثي وجاهزية السندات',
      'value': true,
    },
    {
      'icon': Icons.key,
      'title': 'Property Handover',
      'titleAr': 'تسليم العقار',
      'subtitle': 'Key handover scheduling & snagging inspection protocols',
      'subtitleAr': 'جدولة تسليم المفاتيح وبروتوكولات الفحص النهائي',
      'value': true,
    },
    {
      'icon': Icons.newspaper,
      'title': 'Market Intelligence & Reports',
      'titleAr': 'تقارير ومؤشرات السوق',
      'subtitle': 'Curated quarterly Egyptian luxury real estate insights',
      'subtitleAr': 'تحليلات ربع سنوية منتقاة لسوق العقارات الفاخرة في مصر',
      'value': false,
    },
  ];

  bool _personalizedRecs = AqariAppState.instance.notifRecommendations;
  bool _dataAnalytics = AqariAppState.instance.notifPriceUpdates;
  bool _launchInvites = false;

  @override
  void initState() {
    super.initState();
    final st = AqariAppState.instance;
    _notifications[0]['value'] = st.notifRecommendations;
    _notifications[1]['value'] = st.notifNewMatching;
    _notifications[2]['value'] = st.notifPriceUpdates;
    _notifications[3]['value'] = st.notifViewingReminders;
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
            color: AqariColors.primary,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('App Settings', 'إعدادات التطبيق'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            Text(
              tr('Preferences & Localization', 'التفضيلات واللغة'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand Intro Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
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
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: AqariColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.tune,
                              size: 18,
                              color: AqariColors.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tr('PREFERENCES', 'التفضيلات'),
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.secondary,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                      Image.asset(
                        'assets/images/logo.png',
                        height: 24,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr('App Settings', 'إعدادات التطبيق'),
                    style: AqariTypography.headlineMd.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Configure your language, visual theme, and notification preferences tailored to your Egyptian luxury portfolio.',
                      'خصص اللغة والمظهر وتفضيلات الإشعارات بما يناسب محفظتك العقارية في مصر.',
                    ),
                    style: AqariTypography.bodyMd,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section 1: Language & Region
            _sectionHeader(
              Icons.translate,
              tr('Language & Region', 'اللغة والمنطقة'),
              badge: tr('Bilingual OS', 'ثنائي اللغة'),
            ),
            const SizedBox(height: 10),
            _langTile(
              selected: _lang == 'en',
              code: 'EN',
              title: tr('English (UK / US)', 'الإنجليزية (EN)'),
              badge: _lang == 'en'
                  ? tr('Current Interface', 'الواجهة الحالية')
                  : null,
              subtitle: tr(
                'Imperial & Metric formats • Cairo standard time',
                'واجهة إنجليزية كاملة • توقيت القاهرة',
              ),
              onTap: () {
                AqariAppState.instance.setLocale('en');
                AqariSupabaseService.instance.updatePreferredLocale('en');
                setState(() {});
              },
            ),
            const SizedBox(height: 8),
            _langTile(
              selected: _lang == 'ar',
              code: tr('AR', 'ع'),
              title: tr('Arabic (Egypt & GCC)', 'العربية (مصر والخليج)'),
              badge: _lang == 'ar'
                  ? tr('Current Interface', 'الواجهة الحالية')
                  : null,
              subtitle: tr(
                'Switch to Arabic RTL interface',
                'التبديل إلى الواجهة العربية الكاملة',
              ),
              subtitleGold: true,
              onTap: () {
                AqariAppState.instance.setLocale('ar');
                AqariSupabaseService.instance.updatePreferredLocale('ar');
                setState(() {});
              },
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Changing the language updates the full application typography, layout orientation (LTR/RTL), and real estate terminology.',
                'يؤدي تغيير اللغة إلى تحديث كافة نصوص التطبيق واتجاه العرض والمصطلحات العقارية بالكامل.',
              ),
              style: AqariTypography.bodySm,
            ),
            const SizedBox(height: 24),

            // Section 2: Appearance & Display (System AQARI Default Only)
            _sectionHeader(
              Icons.palette_outlined,
              tr('Appearance & Display', 'المظهر والعرض'),
              trailing: tr('System Default', 'الوضع الافتراضي'),
            ),
            const SizedBox(height: 10),
            _themeOptionCard(
              title: tr('System', 'النظام'),
              subtitle: tr(
                'Default AQARI colors • Matches device',
                'ألوان التطبيق الافتراضية • متوافق مع النظام',
              ),
              selected: _themeMode == 'system',
              onTap: () => setState(() => _themeMode = 'system'),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.format_size, color: AqariColors.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Typography & UI Density', 'الخطوط وكثافة العرض'),
                          style: AqariTypography.labelLg,
                        ),
                        Text(
                          tr(
                            'Fine-tuned for architectural blueprints',
                            'مصممة بوضوح لبيانات ومخططات العقارات',
                          ),
                          style: AqariTypography.bodySm,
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
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Text(
                          tr('Standard Luxury (100%)', 'قياسي (100%)'),
                          style: AqariTypography.labelSm,
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.tune,
                          size: 14,
                          color: AqariColors.secondary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section 3: Push Notifications & Alerts
            _sectionHeader(
              Icons.notifications_active_outlined,
              tr('Push Notifications & Alerts', 'الإشعارات والتنبيهات الفورية'),
            ),
            Text(
              tr(
                'Manage instant alerts delivered to your device in real time.',
                'تحكم في التنبيهات الفورية التي تصلك على جهازك.',
              ),
              style: AqariTypography.bodySm,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: List.generate(_notifications.length, (i) {
                  final n = _notifications[i];
                  final val = n['value'] as bool;
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Icon(
                          n['icon'] as IconData,
                          size: 22,
                          color: val
                              ? AqariColors.secondary
                              : AqariColors.outline,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  n['title'] as String,
                                  n['titleAr'] as String,
                                ),
                                style: AqariTypography.labelLg,
                              ),
                              Text(
                                tr(
                                  n['subtitle'] as String,
                                  n['subtitleAr'] as String,
                                ),
                                style: AqariTypography.bodySm,
                              ),
                            ],
                          ),
                        ),
                        _luxurySwitch(
                          val,
                          (v) => setState(() => _notifications[i]['value'] = v),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),

            // Section 4: Search & Localization Defaults
            _sectionHeader(
              Icons.explore_outlined,
              tr('Search & Localization Defaults', 'افتراضيات البحث والموقع'),
              badge: tr('Pre-filtered', 'مفلتر مسبقاً'),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _defaultPrefTile(
                    icon: Icons.location_on_outlined,
                    label: tr(
                      'DEFAULT SEARCH LOCATION',
                      'موقع البحث الافتراضي',
                    ),
                    value: tr(
                      'Cairo & Giza (New Cairo, Sheikh Zayed)',
                      'القاهرة والجيزة (القاهرة الجديدة، الشيخ زايد)',
                    ),
                  ),
                  _defaultPrefTile(
                    icon: Icons.domain,
                    label: tr(
                      'DEFAULT PROPERTY TYPE',
                      'نوع العقار الافتراضي',
                    ),
                    value: tr(
                      'Standalone Villas & Penthouses',
                      'الفيلات المستقلة والبنتهاوس',
                    ),
                  ),
                  _defaultPrefTile(
                    badgeText: tr('EGP', 'ج.م'),
                    label: tr('PREFERRED CURRENCY', 'العملة المفضلة'),
                    value: tr('Egyptian Pound (EGP)', 'الجنيه المصري (ج.م)'),
                    sub: tr(
                      'Supports USD (\$), EUR (€), AED',
                      'يدعم الدولار (\$)، اليورو (€)، الدرهم (د.إ)',
                    ),
                  ),
                  _defaultPrefTile(
                    icon: Icons.layers_outlined,
                    label: tr('MAP DISPLAY STYLE', 'نمط عرض الخريطة'),
                    value: tr(
                      'AQARI Satellite Hybrid',
                      'خريطة عقاري الفضائية الهجينة',
                    ),
                    sub: tr(
                      'Boundary vector overlays & masterplans',
                      'عرض الحدود والمخططات الرئيسية',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section 5: Privacy & Data Governance
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.security,
                      size: 20,
                      color: AqariColors.secondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tr('Privacy & Data Governance', 'الخصوصية وحوكمة البيانات'),
                      style: AqariTypography.headlineSm,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.tertiaryFixed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr('Encrypted', 'مشفر'),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF002113),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _privacyRow(
                    tr('Personalized Recommendations', 'التوصيات المخصصة'),
                    tr(
                      'Allow AI algorithm to tune search results to your portfolio history',
                      'السماح للذكاء الاصطناعي بتخصيص النتائج حسب سجل محفظتك',
                    ),
                    _personalizedRecs,
                    (v) => setState(() => _personalizedRecs = v),
                  ),
                  _privacyRow(
                    tr(
                      'Data Personalization & Analytics',
                      'تخصيص البيانات والتحليلات',
                    ),
                    tr(
                      'Diagnostic telemetry to optimize property 3D tour loading speeds',
                      'بيانات تشخيصية لتسريع تحميل جولات العقارات ثلاثية الأبعاد',
                    ),
                    _dataAnalytics,
                    (v) => setState(() => _dataAnalytics = v),
                  ),
                  _privacyRow(
                    tr('Developer Launch Invitations', 'دعوات إطلاق المطورين'),
                    tr(
                      'Exclusive preview invitations from verified master developers',
                      'دعوات حصرية للمعاينة من كبار المطورين المعتمدين',
                    ),
                    _launchInvites,
                    (v) => setState(() => _launchInvites = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(
                      'Review AQARI Data Protection & Egyptian Real Estate Privacy Policy',
                      'مراجعة سياسة حماية البيانات والخصوصية العقارية في عقاري',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.secondary,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: AqariColors.secondary,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Section 6: Action Controls
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  final st = AqariAppState.instance;
                  st.notifRecommendations = _notifications[0]['value'] == true;
                  st.notifNewMatching = _notifications[1]['value'] == true;
                  st.notifPriceUpdates = _notifications[2]['value'] == true;
                  st.notifViewingReminders = _notifications[3]['value'] == true;
                  st.persistSessionState();
                  AqariSupabaseService.instance.updatePreferredLocale(st.locale);
                  setState(() => _savedFeedback = true);
                  Future.delayed(const Duration(seconds: 2), () {
                    if (mounted) setState(() => _savedFeedback = false);
                  });
                },
                icon: Icon(
                  _savedFeedback ? Icons.done_all : Icons.check_circle,
                  color: _savedFeedback
                      ? AqariColors.tertiaryFixed
                      : AqariColors.secondaryFixed,
                ),
                label: Text(
                  _savedFeedback
                      ? tr('Preferences Updated', 'تم تحديث التفضيلات')
                      : tr('Save Settings', 'حفظ الإعدادات'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _savedFeedback
                      ? AqariColors.tertiaryContainer
                      : AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  AqariAppState.instance.setLocale('en');
                  setState(() {
                    _themeMode = 'system';
                    for (var i = 0; i < _notifications.length; i++) {
                      _notifications[i]['value'] = i < 8;
                    }
                    _personalizedRecs = true;
                    _dataAnalytics = true;
                    _launchInvites = false;
                  });
                },
                icon: const Icon(
                  Icons.restart_alt,
                  size: 18,
                  color: AqariColors.secondary,
                ),
                label: Text(
                  tr('Restore Default Settings', 'استعادة الإعدادات الافتراضية'),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainerLow,
                  foregroundColor: AqariColors.primary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, size: 15, color: AqariColors.secondary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    tr(
                      'Settings synchronized across your verified AQARI account • 256-bit TLS',
                      'تتم مزامنة الإعدادات عبر حسابك الموثق في عقاري • تشفير TLS 256-bit',
                    ),
                    textAlign: TextAlign.center,
                    style: AqariTypography.bodySm,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(
    IconData icon,
    String title, {
    String? badge,
    String? trailing,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AqariColors.secondary),
            const SizedBox(width: 6),
            Text(
              title,
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
          ],
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badge,
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
              ),
            ),
          ),
        if (trailing != null) Text(trailing, style: AqariTypography.labelSm),
      ],
    );
  }

  Widget _langTile({
    required bool selected,
    required String code,
    required String title,
    String? badge,
    required String subtitle,
    bool subtitleGold = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AqariColors.surfaceContainerLowest
              : AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? AqariColors.secondaryFixed
                    : AqariColors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Text(
                code,
                style: AqariTypography.labelLg.copyWith(
                  color: selected
                      ? AqariColors.onSecondaryFixed
                      : AqariColors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text(
                        title,
                        style: AqariTypography.labelLg.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AqariTypography.bodySm.copyWith(
                      color: subtitleGold
                          ? AqariColors.secondary
                          : AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected
                    ? AqariColors.primary
                    : AqariColors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: selected
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeOptionCard({
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? Border.all(color: AqariColors.secondary, width: 2)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 52,
              decoration: BoxDecoration(
                color: AqariColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AqariColors.surfaceContainerHigh),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: AqariColors.primaryContainer,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 36,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AqariColors.secondary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  size: 15,
                  color: selected
                      ? AqariColors.secondary
                      : AqariColors.outlineVariant,
                ),
              ],
            ),
            Text(
              subtitle,
              style: AqariTypography.labelSm.copyWith(
                color: selected
                    ? AqariColors.secondary
                    : AqariColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _luxurySwitch(bool value, ValueChanged<bool> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 48,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value
              ? AqariColors.primaryContainer
              : AqariColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Align(
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? AqariColors.secondaryFixed : AqariColors.surface,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _defaultPrefTile({
    IconData? icon,
    String? badgeText,
    required String label,
    required String value,
    String? sub,
  }) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeText != null
                  ? AqariColors.secondaryContainer
                  : AqariColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: badgeText != null
                ? Text(
                    badgeText,
                    style: AqariTypography.labelLg.copyWith(
                      color: AqariColors.onSecondaryContainer,
                    ),
                  )
                : Icon(icon, size: 20, color: AqariColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AqariTypography.labelSm),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub,
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.secondary,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AqariColors.outline),
        ],
      ),
    );
  }

  Widget _privacyRow(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                Text(subtitle, style: AqariTypography.bodySm),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _luxurySwitch(value, onChanged),
        ],
      ),
    );
  }
}
