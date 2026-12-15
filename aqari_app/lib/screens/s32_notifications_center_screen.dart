import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class NotificationsCenterScreen extends StatefulWidget {
  const NotificationsCenterScreen({super.key});

  @override
  State<NotificationsCenterScreen> createState() =>
      _NotificationsCenterScreenState();
}

class _NotificationsCenterScreenState extends State<NotificationsCenterScreen> {
  String _statusFilter = 'all';
  String _categoryChip = 'All Categories';
  bool _allRead = false;

  final List<String> _categories = const [
    'All Categories',
    'Purchase Updates',
    'Viewing Requests',
    'Property Updates',
    'Account & Security',
  ];

  String _catLabel(String key) {
    switch (key) {
      case 'Purchase Updates':
        return tr('Purchase Updates', 'تحديثات الشراء');
      case 'Viewing Requests':
        return tr('Viewing Requests', 'طلبات المعاينة');
      case 'Property Updates':
        return tr('Property Updates', 'تحديثات العقارات');
      case 'Account & Security':
        return tr('Account & Security', 'الحساب والأمان');
      default:
        return tr('All Categories', 'جميع الفئات');
    }
  }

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool showUnread = _statusFilter == 'all' || _statusFilter == 'unread';
    final bool showRead = _statusFilter == 'all' || _statusFilter == 'read';

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.onSurface,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Text(
          tr('Notifications', 'الإشعارات'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.onSurface,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(
              context,
            ).pushNamed(AqariRouteNames.watchlistAlertSettings),
            icon: const Icon(
              Icons.settings_outlined,
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 15),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final ids = AqariAppState.instance.notifications
                              .where((n) => !n.isRead)
                              .map((n) => n.notificationId)
                              .toList();
                          AqariAppState.instance.markAllNotificationsReadLocal();
                          setState(() => _allRead = true);
                          for (final nid in ids) {
                            await AqariSupabaseService.instance
                                .markNotificationRead(nid);
                          }
                        },
                        child: Container(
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
                              Icon(
                                _allRead
                                    ? Icons.check_circle
                                    : Icons.done_all,
                                size: 16,
                                color: _allRead
                                    ? AqariColors.emeraldText
                                    : AqariColors.secondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _allRead
                                    ? tr('All Read', 'تمت قراءة الكل')
                                    : tr('Mark All as Read', 'تحديد الكل كمقروء'),
                                style: AqariTypography.labelMd.copyWith(
                                  color: AqariColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr('Notifications', 'الإشعارات'),
                    style: AqariTypography.headlineMd.copyWith(
                      color: AqariColors.onSurface,
                    ),
                  ),
                  Text(
                    tr(
                      'Stay updated with your AQARI real estate portfolio & appointments.',
                      'ابقَ على اطلاع دائم بمحفظتك العقارية ومواعيد المعاينة في عقاري.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Status Pills
                  Row(
                    children: [
                      _StatusPill(
                        label: tr('All (8)', 'الكل (8)'),
                        active: _statusFilter == 'all',
                        onTap: () => setState(() => _statusFilter = 'all'),
                      ),
                      const SizedBox(width: 8),
                      _StatusPill(
                        label: _allRead
                            ? tr('Unread 0', 'غير مقروء 0')
                            : tr('Unread • 3', 'غير مقروء • 3'),
                        active: _statusFilter == 'unread',
                        onTap: () => setState(() => _statusFilter = 'unread'),
                      ),
                      const SizedBox(width: 8),
                      _StatusPill(
                        label: _allRead
                            ? tr('Read (8)', 'مقروء (8)')
                            : tr('Read (5)', 'مقروء (5)'),
                        active: _statusFilter == 'read',
                        onTap: () => setState(() => _statusFilter = 'read'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Category Horizontal Scroller
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final cat = _categories[i];
                        final active = cat == _categoryChip;
                        return GestureDetector(
                          onTap: () => setState(() => _categoryChip = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.secondaryContainer
                                  : AqariColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _catLabel(cat),
                              style: AqariTypography.labelMd.copyWith(
                                color: active
                                    ? AqariColors.onSecondaryContainer
                                    : AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),

                  if (showUnread && !_allRead) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('TODAY', 'اليوم'),
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr('3 New', '3 إشعارات جديدة'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSecondaryFixed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _NotifCard(
                      unread: true,
                      icon: Icons.account_balance,
                      iconBg: AqariColors.secondaryFixed,
                      iconFg: AqariColors.onSecondaryFixed,
                      tag: tr('Purchase Update', 'تحديث شراء'),
                      time: tr('11:20 AM', '11:20 صباحًا'),
                      title: tr('Payment Verified by AQARI Officer', 'تم التحقق من الدفع بواسطة مسؤول عقاري'),
                      body: tr(
                        'Your transfer of 16,912,500 EGP for #PR-89241 has been verified by Central Treasury. Contract preparation has commenced.',
                        'تم التحقق من تحويلك بمبلغ 16,912,500 ج.م للوحدة رقم 89241 من قبل الخزانة المركزية، وبدأ إعداد العقد.',
                      ),
                      miniTitle: tr('Modern Lakeview Townhouse', 'تاون هاوس ليك فيو الحديث'),
                      miniSub: tr('Zayed Dunes • Unit PR-89241', 'زايد ديونز • وحدة 89241'),
                      primaryAction: tr('View Transaction', 'عرض المعاملة'),
                      primaryActionKey: 'View Transaction',
                    ),
                    const SizedBox(height: 10),
                    _NotifCard(
                      unread: true,
                      icon: Icons.event_available_outlined,
                      iconBg: AqariColors.surfaceContainerHigh,
                      iconFg: AqariColors.primaryContainer,
                      tag: tr('Viewing Request', 'طلب معاينة'),
                      time: tr('09:15 AM', '09:15 صباحًا'),
                      title: tr('Viewing Appointment Confirmed', 'تم تأكيد موعد المعاينة'),
                      body: tr(
                        'Your private tour for Swan Lake Villa Unit 42-B has been confirmed for Oct 30, 2024 at 02:00 PM with Eng. Karim El-Sayed.',
                        'تم تأكيد جولتك الخاصة لفيلا سوان ليك وحدة 42-ب ليوم 30 أكتوبر 2024 الساعة 02:00 مساءً مع م. كريم السيد.',
                      ),
                      primaryAction: tr('View Details', 'عرض التفاصيل'),
                      primaryActionKey: 'View Details',
                      secondaryAction: tr('Add to Calendar', 'إضافة للتقويم'),
                    ),
                    const SizedBox(height: 10),
                    _NotifCard(
                      unread: true,
                      icon: Icons.lock_reset,
                      iconBg: AqariColors.errorContainer,
                      iconFg: AqariColors.onErrorContainer,
                      tag: tr('Account Security', 'أمان الحساب'),
                      time: tr('08:30 AM', '08:30 صباحًا'),
                      title: tr('Security Alert: New Sign-in', 'تنبيه أمني: تسجيل دخول جديد'),
                      body: tr(
                        'A new session was authenticated from Cairo, Egypt on iPhone 15 Pro. If this wasn\'t you, protect your assets immediately.',
                        'تم توثيق جلسة جديدة من القاهرة، مصر على جهاز آيفون 15 برو. إذا لم تكن أنت، قم بحماية حسابك فورًا.',
                      ),
                      primaryAction: tr('Review Security', 'مراجعة الأمان'),
                      primaryActionKey: 'Review Security',
                      dangerAction: true,
                    ),
                    const SizedBox(height: 18),
                  ],

                  if (showRead || _allRead) ...[
                    Text(
                      tr('EARLIER THIS WEEK', 'في وقت سابق هذا الأسبوع'),
                      style: AqariTypography.labelLg.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _NotifCard(
                      unread: false,
                      icon: Icons.villa_outlined,
                      iconBg: AqariColors.surfaceContainer,
                      iconFg: AqariColors.secondary,
                      tag: tr('Property Updates', 'تحديثات العقارات'),
                      time: tr('Oct 26 • 04:10 PM', '26 أكتوبر • 04:10 مساءً'),
                      title: tr('Price Adjustment on Saved Property', 'تعديل السعر على عقار محفوظ'),
                      body: tr(
                        'El Gouna Waterfront Villa has updated its listing details. Review the latest verified valuation report.',
                        'تم تحديث بيانات عرض فيلا واجهة الجونة المائية. راجع أحدث تقرير تقييم موثق.',
                      ),
                      miniTitle: tr('El Gouna Lagoon Estate', 'عقار بحيرة الجونة'),
                      miniSub: tr('Reduced to 42,000,000 EGP', 'تم التخفيض إلى 42,000,000 ج.م'),
                    ),
                    const SizedBox(height: 10),
                    _NotifCard(
                      unread: false,
                      icon: Icons.description_outlined,
                      iconBg: AqariColors.surfaceContainer,
                      iconFg: AqariColors.onSurfaceVariant,
                      tag: tr('Purchase Update', 'تحديث شراء'),
                      time: tr('Oct 25 • 03:00 PM', '25 أكتوبر • 03:00 مساءً'),
                      title: tr('Draft Purchase Contract Available', 'مسودة عقد الشراء متاحة الآن'),
                      body: tr(
                        'Bilingual tripartite representation agreement (PC-89241-EG) draft is now ready for pre-meeting review.',
                        'مسودة اتفاقية التمثيل الثلاثية ثنائية اللغة (عقد رقم 89241) جاهزة للمراجعة قبل الاجتماع.',
                      ),
                    ),
                    const SizedBox(height: 10),
                    _NotifCard(
                      unread: false,
                      icon: Icons.how_to_reg_outlined,
                      iconBg: AqariColors.surfaceContainer,
                      iconFg: AqariColors.onSurfaceVariant,
                      tag: tr('Viewing Request', 'طلب معاينة'),
                      time: tr('Oct 24 • 02:45 PM', '24 أكتوبر • 02:45 مساءً'),
                      title: tr('Viewing Request Submitted', 'تم إرسال طلب المعاينة'),
                      body: tr(
                        'Your request to tour Lakeview Townhouse #PR-89241 has been received and routed to your listing consultant.',
                        'تم استلام طلبك لمعاينة تاون هاوس ليك فيو رقم 89241 وتحويله إلى مستشار العقار.',
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),

                  // Caught up footer
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundColor: AqariColors.secondaryFixed,
                          child: Icon(
                            Icons.notifications_active,
                            color: AqariColors.onSecondaryFixed,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tr('You\'re All Caught Up', 'أنت مطلع على كل جديد'),
                          style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            'Every critical deed, transaction alert, and viewing itinerary is organized and verified.',
                            'تم تنظيم وتوثيق جميع العقود وتنبيهات المعاملات وجداول المعاينات المهمة.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr('Notification Preferences', 'تفضيلات الإشعارات'),
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Nav
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: AqariColors.surface.withValues(alpha: 0.96),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NotifNav(icon: Icons.home_outlined, label: tr('Home', 'الرئيسية')),
                  _NotifNav(icon: Icons.explore_outlined, label: tr('Explore', 'استكشاف')),
                  _NotifNav(icon: Icons.favorite_border, label: tr('Favorites', 'المفضلة')),
                  _NotifNav(icon: Icons.apartment, label: tr('My Properties', 'عقاراتي')),
                  _NotifNav(
                    icon: Icons.notifications,
                    label: tr('Profile', 'حسابي'),
                    active: true,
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

class _StatusPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _StatusPill({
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
              : AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AqariTypography.labelMd.copyWith(
            color: active ? Colors.white : AqariColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final bool unread;
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String tag;
  final String time;
  final String title;
  final String body;
  final String? miniTitle;
  final String? miniSub;
  final String? primaryAction;
  final String? primaryActionKey;
  final String? secondaryAction;
  final bool dangerAction;

  const _NotifCard({
    required this.unread,
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.tag,
    required this.time,
    required this.title,
    required this.body,
    this.miniTitle,
    this.miniSub,
    this.primaryAction,
    this.primaryActionKey,
    this.secondaryAction,
    this.dangerAction = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unread
            ? AqariColors.surfaceContainerLowest
            : AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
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
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: iconFg),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                tag,
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurface,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              time,
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AqariColors.secondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      style: AqariTypography.headlineSm.copyWith(
                        color: AqariColors.onSurface,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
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
          if (miniTitle != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: unread
                    ? AqariColors.surfaceContainerLow
                    : AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AqariPropertyImage(
                      unitId: (miniTitle ?? '').hashCode,
                      unitType: (miniTitle ?? 'Apartment'),
                      title: miniTitle ?? '',
                      width: 54,
                      height: 42,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          miniTitle!,
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          miniSub!,
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.secondary,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AqariColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ],
          if (primaryAction != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: dangerAction
                        ? AqariColors.error
                        : AqariColors.primaryContainer,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    final t = (primaryActionKey ?? primaryAction!).toLowerCase();
                    final route = t.contains('payment') || t.contains('escrow')
                        ? AqariRouteNames.paymentStatus
                        : t.contains('tour') || t.contains('viewing')
                        ? AqariRouteNames.viewingRequestDetails
                        : t.contains('reply') || t.contains('inquir')
                        ? AqariRouteNames.propertyInquiry
                        : AqariRouteNames.propertyDetails;
                    Navigator.of(context).pushNamed(route);
                  },
                  child: Text(primaryAction!),
                ),
                if (secondaryAction != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AqariColors.surfaceContainer,
                        foregroundColor: AqariColors.onSurface,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.explore),
                      child: Text(secondaryAction!),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _NotifNav extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  const _NotifNav({
    required this.icon,
    required this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 22,
          color: active
              ? AqariColors.primaryContainer
              : AqariColors.onSurfaceVariant,
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: AqariTypography.labelSm.copyWith(
            color: active
                ? AqariColors.primaryContainer
                : AqariColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
