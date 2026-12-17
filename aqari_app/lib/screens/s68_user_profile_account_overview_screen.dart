import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_profile_avatar.dart';

class UserProfileAccountOverviewScreen extends StatefulWidget {
  const UserProfileAccountOverviewScreen({super.key});

  @override
  State<UserProfileAccountOverviewScreen> createState() =>
      _UserProfileAccountOverviewScreenState();
}

class _UserProfileAccountOverviewScreenState
    extends State<UserProfileAccountOverviewScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: AqariAppState.instance.lockedRole == 'investor'
            ? null
            : IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: AqariColors.primary,
                ),
                onPressed: () => aqariNavigateBack(context),
              ),
        titleSpacing:
            AqariAppState.instance.lockedRole == 'investor' ? 20 : 0,
        title: Text(
          tr('Profile', 'حسابي'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none,
                    size: 24, color: AqariColors.onSurfaceVariant),
                onPressed: () => Navigator.of(context)
                    .pushNamed(AqariRouteNames.notificationsCenter),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AqariColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined,
                size: 22, color: AqariColors.onSurfaceVariant),
            onPressed: () => Navigator.of(context)
                .pushNamed(AqariRouteNames.appSettings),
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 14),
            child: AqariProfileAvatar(
              radius: 16,
              navigateToProfileOnTap: false,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand + Private Client Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset('assets/images/logo.png', height: 28),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.workspace_premium,
                          size: 15, color: AqariColors.secondary),
                      const SizedBox(width: 4),
                      Text(
                        tr('PRIVATE CLIENT', 'عميل خاص'),
                        style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSecondaryContainer,
                            fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Profile Header Hero
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.04),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          const AqariProfileAvatar(
                            radius: 36,
                            navigateToProfileOnTap: false,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: const BoxDecoration(
                                color: AqariColors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.photo_camera,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AqariAppState.instance.displayName,
                              style: AqariTypography.headlineMd
                                  .copyWith(color: AqariColors.primary),
                            ),
                            Text(
                              AqariAppState.instance.currentUserEmail.isNotEmpty
                                  ? AqariAppState.instance.currentUserEmail
                                  : tr('No email linked', 'لا يوجد بريد مسجل'),
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                            Text(
                              AqariAppState.instance.currentUserPhone.isNotEmpty
                                  ? AqariAppState.instance.currentUserPhone
                                  : tr('Phone not verified yet', 'رقم الهاتف غير موثق بعد'),
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariAppState.instance.currentUserPhone.isNotEmpty
                                    ? AqariColors.secondary
                                    : AqariColors.outline,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: AqariColors.secondaryFixed
                                    .withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.verified_user,
                                      size: 13, color: AqariColors.emeraldText),
                                  const SizedBox(width: 4),
                                  Text(tr('Verified Identity', 'هوية موثقة'),
                                      style: AqariTypography.labelSm.copyWith(
                                          color:
                                              AqariColors.onSecondaryContainer,
                                          fontSize: 10)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: AqariColors.emeraldText,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  AqariAppState.instance.roleDisplayTitle,
                                  style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.onSurface,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(
                                Icons.lock_outline,
                                size: 16,
                                color: AqariColors.secondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primary,
                          foregroundColor: AqariColors.onPrimary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () async {
                          await Navigator.of(context)
                              .pushNamed(AqariRouteNames.editProfile);
                          if (mounted) setState(() {});
                        },
                        icon: const Icon(Icons.edit, size: 15),
                        label: Text(tr('Edit Profile', 'تعديل الملف')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Portfolio & Activity Grid
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tr('Portfolio & Activity', 'المحفظة والنشاط'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.primary)),
                Text(tr('LIVE SYNC', 'مزامنة مباشرة'),
                    style: AqariTypography.labelSm
                        .copyWith(color: AqariColors.secondary)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _activityTile(
                    Icons.bookmark_border,
                    AqariColors.secondary,
                    '${AqariAppState.instance.favoriteUnitIds.length}',
                    tr('Saved', 'محفوظ'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.favorites),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _activityTile(
                    Icons.calendar_month,
                    AqariColors.secondary,
                    '${AqariAppState.instance.viewingRequests.length}',
                    tr('Active', 'نشطة'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.myViewingRequests),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _activityTile(
                    Icons.handshake_outlined,
                    AqariColors.emeraldText,
                    '${AqariAppState.instance.purchaseRequests.length}',
                    tr('Pending', 'معلق'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.purchaseProgress),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _activityTile(
                    Icons.apartment,
                    AqariColors.primaryContainer,
                    '${AqariAppState.instance.ownerUnits.length}',
                    tr('Listings', 'إعلانات'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.myProperties),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Live Transaction Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          tr('LIVE TRANSACTION • PR-89241',
                              'معاملة جارية • PR-89241'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.secondaryFixed)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AqariColors.emeraldText,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(tr('Step 2 of 4', 'الخطوة 2 من 4'),
                            style: AqariTypography.labelSm.copyWith(
                                color: Colors.white, fontSize: 10)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                      tr('Lakeview Townhouse Residence',
                          'ريزيدنس ليك فيو تاون هاوس'),
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.onPrimary)),
                  Text(
                      tr('Payment & Proof of Funds Verified • Escrow Contract Ready',
                          'تم تأكيد الدفع وإثبات الملاءة • عقد الضمان جاهز'),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.primaryFixedDim)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(tr('Security Deposit Held ', 'مبلغ التأمين محجوز '),
                              style: AqariTypography.labelMd
                                  .copyWith(color: AqariColors.secondaryFixed)),
                          const Icon(Icons.lock,
                              size: 14, color: AqariColors.secondaryFixed),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context)
                            .pushNamed(AqariRouteNames.purchaseProgress),
                        child: Text(tr('Track Deal →', 'تتبع الصفقة ←'),
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.onPrimary,
                              decoration: TextDecoration.underline,
                            )),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Properties & Transactions Menu
            Text(tr('PROPERTIES & TRANSACTIONS', 'العقارات والمعاملات'),
                style: AqariTypography.labelSm
                    .copyWith(color: AqariColors.outline)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _menuRow(
                    Icons.badge_outlined,
                    tr('Personal Information', 'البيانات الشخصية'),
                    tr('Name & contact details',
                        'الاسم وبيانات التواصل'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.editProfile),
                  ),
                  _menuRow(
                    Icons.real_estate_agent_outlined,
                    tr('My Properties & Listings', 'عقاراتي وإعلاناتي'),
                    tr('Manage active listings & inquiries • Seller role',
                        'إدارة الإعلانات النشطة والاستفسارات'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.myProperties),
                  ),
                  _menuRow(
                    Icons.event_available,
                    tr('My Viewing Requests', 'طلبات المعاينة'),
                    tr('3 Scheduled and completed villa tours',
                        '3 معاينات مجدولة ومكتملة'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.myViewingRequests),
                  ),
                  _menuRow(
                    Icons.account_balance_wallet_outlined,
                    tr('My Purchase Requests', 'طلبات الشراء'),
                    tr('Track #PR-89241 progress & escrow docs',
                        'تتبع طلب #PR-89241 ومستندات الضمان'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.purchaseRequest),
                  ),
                  _menuRow(
                    Icons.favorite_border,
                    tr('Favorites & Saved Searches', 'المفضلة وعمليات البحث المحفوظة'),
                    tr('12 Saved villas, penthouses & compounds',
                        '12 فيلا وبنتهاوس وكمبوند محفوظ'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.favorites),
                  ),
                  _menuRow(
                    Icons.compare_arrows,
                    tr('Property Comparisons', 'مقارنة العقارات'),
                    tr('Side-by-side specs for 2 selected assets',
                        'مقارنة المواصفات جنباً إلى جنب لوحدتين'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.propertyComparison),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Settings & Privileges Menu
            Text(tr('SETTINGS & PRIVILEGES', 'الإعدادات والمزايا'),
                style: AqariTypography.labelSm
                    .copyWith(color: AqariColors.outline)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _menuRow(
                    Icons.notifications_active_outlined,
                    tr('Notifications & Alerts', 'الإشعارات والتنبيهات'),
                    tr('Market updates, price shifts & viewing calls',
                        'تحديثات السوق وتغيرات الأسعار ومواعيد المعاينة'),
                    badgeCount: '3',
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.notificationsCenter),
                  ),
                  _menuRow(
                    Icons.security,
                    tr('Security & Privacy', 'الأمان والخصوصية'),
                    tr('Biometrics enabled • Two-factor active',
                        'البصمة مفعّلة • التحقق الثنائي نشط'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.securityPrivacy),
                  ),
                  _menuRow(
                    Icons.support_agent,
                    tr('Private Concierge & Desk', 'الاستشارات والدعم الخاص'),
                    tr('24/7 dedicated acquisitions advisor',
                        'مستشار عقاري مخصص على مدار الساعة'),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AqariRouteNames.helpSupportCenter),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Log Out
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainerHigh,
                  foregroundColor: AqariColors.primary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  await AqariSupabaseService.instance.signOut();
                  if (!context.mounted) return;
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(AqariRouteNames.login, (r) => false);
                },
                icon: const Icon(Icons.logout, size: 18),
                label: Text(tr('Log Out of AQARI', 'تسجيل الخروج من عقاري')),
              ),
            ),
            const SizedBox(height: 14),

            // Account Data Management
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.errorContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber,
                          size: 18, color: AqariColors.error),
                      const SizedBox(width: 6),
                      Text(tr('ACCOUNT DATA MANAGEMENT', 'إدارة بيانات الحساب'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.error)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    tr(
                      'Deleting your profile removes active bids, deed records, saved search alerts, and your private concierge history.',
                      'يؤدي حذف حسابك إلى إزالة العروض النشطة وسجلات العقود وتنبيهات البحث وسجل الاستشارات.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: AqariColors.surfaceContainerLowest,
                        foregroundColor: AqariColors.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        showDialog<void>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(tr('Delete Account & Records?',
                                'حذف الحساب والسجلات؟')),
                            content: Text(
                              tr(
                                'This removes your local prototype session and returns to login.',
                                'سيؤدي هذا إلى إنهاء جلستك الحالية والعودة لتسجيل الدخول.',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: Text(tr('Cancel', 'إلغاء')),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.of(ctx).pop();
                                  await AqariSupabaseService.instance.signOut();
                                  if (!context.mounted) return;
                                  Navigator.of(context).pushNamedAndRemoveUntil(
                                    AqariRouteNames.login,
                                    (r) => false,
                                  );
                                },
                                child: Text(tr('Confirm', 'تأكيد')),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.delete_forever, size: 17),
                      label: Text(
                          tr('Delete Account & Records', 'حذف الحساب والسجلات')),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Text(
                      tr('🔒 256-Bit Financial Grade Encryption',
                          '🔒 تشفير مالي بمعيار 256-Bit'),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.outline)),
                  Text(
                      tr(
                          'AQARI Luxury Real Estate v2.4.0 • Cairo Financial Center',
                          'عقاري للعقارات الفاخرة v2.4.0 • المركز المالي بالقاهرة'),
                      style: AqariTypography.labelSm
                          .copyWith(color: AqariColors.outlineVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AqariBottomNav(currentIndex: 4),
    );
  }

  Widget _activityTile(
    IconData icon,
    Color color,
    String count,
    String title, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AqariColors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: AqariColors.surfaceContainer,
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              count,
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.onSurfaceVariant,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuRow(IconData icon, String title, String sub,
      {String? badgeCount, VoidCallback? onTap}) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: AqariColors.surfaceContainer,
        child: Icon(icon, size: 18, color: AqariColors.primary),
      ),
      title: Text(title,
          style: AqariTypography.labelLg.copyWith(color: AqariColors.onSurface)),
      subtitle: Text(sub,
          style: AqariTypography.bodySm
              .copyWith(color: AqariColors.onSurfaceVariant),
          maxLines: 1,
          overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount != null)
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(right: 6),
              decoration: const BoxDecoration(
                color: AqariColors.error,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(badgeCount,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
            ),
          const Icon(Icons.chevron_right, color: AqariColors.outline),
        ],
      ),
    ),
    );
  }
}
