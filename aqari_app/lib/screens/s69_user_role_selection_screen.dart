import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class UserRoleSelectionScreen extends StatefulWidget {
  const UserRoleSelectionScreen({super.key});

  @override
  State<UserRoleSelectionScreen> createState() =>
      _UserRoleSelectionScreenState();
}

class _UserRoleSelectionScreenState extends State<UserRoleSelectionScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    if (AqariAppState.instance.isRoleLocked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(
          AqariAppState.instance.homeRouteForRole,
        );
      });
    }
  }

  List<_RoleData> _buildRoles() => [
    _RoleData(
      icon: Icons.villa,
      title: tr('BUYER & PROPERTY OWNER', 'مشتري / مالك عقار'),
      pill: tr('Buy, Sell & Manage', 'شراء وبيع وإدارة'),
      subtitle: tr(
        'Unified Residence Acquisition & Property Listing',
        'حساب موحد للشراء وعرض وإدارة العقارات',
      ),
      desc: tr(
        'Search & filter luxury properties, book viewings, use AI Valuation & Chatbot, AND list or manage your own properties in one account.',
        'ابحث وفلتر العقارات واحجز المعاينات وتوقّع الأسعار بالذكاء الاصطناعي واستخدم الشات بوت، وفي نفس الحساب أضف وأدر عقاراتك الخاصة بسهولة.',
      ),
      footerIcon: Icons.verified,
      footer: tr(
        'All Buyer + Owner Features Included',
        'يشمل جميع مميزات المشتري ومالك العقار معاً',
      ),
    ),
    _RoleData(
      icon: Icons.query_stats,
      title: tr('INVESTOR', 'مستثمر عقاري'),
      pill: tr('ROI & Portfolios', 'عوائد ومحافظ'),
      subtitle: tr('Yield & Capital Growth', 'العائد ونمو رأس المال'),
      desc: tr(
        'Explore high-yielding opportunities, off-plan capital gains, and institutional market intelligence.',
        'استكشف الفرص عالية العائد ومكاسب رأس المال وتحليلات السوق الدقيقة.',
      ),
      footerIcon: Icons.trending_up,
      footer: tr('Data Intelligence & ROI', 'تحليلات البيانات والعائد'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final roles = _buildRoles();
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.onSurface),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context)
                  .pushReplacementNamed(AqariRouteNames.login);
            }
          },
        ),
        centerTitle: true,
        title: Text(
          tr('AQARI', 'عقاري'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
            letterSpacing: tr('AQARI', 'عقاري') == 'AQARI' ? 2.2 : 0,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        child: Column(
          children: [
            Image.asset('assets/images/logo.png', height: 52),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AqariColors.secondaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tr(
                  '• CUSTOMISE YOUR EXPERIENCE • STEP 4',
                  '• خصّص تجربتك • الخطوة ٤',
                ),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.secondary,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              tr('How Will You Use AQARI?', 'كيف ستستخدم عقاري؟'),
              textAlign: TextAlign.center,
              style: AqariTypography.headlineLg
                  .copyWith(color: AqariColors.primary),
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Choose one primary account role for your registration.',
                'اختر دور حساب واحد فقط لعملية التسجيل.',
              ),
              textAlign: TextAlign.center,
              style: AqariTypography.bodyMd
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline,
                    size: 15, color: AqariColors.secondary),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    tr(
                      'Select one profile only. Locked after registration.',
                      'اختر نوع حساب واحد فقط، يتم تثبيته بعد التسجيل.',
                    ),
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.secondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Single-Select Role Cards
            ...List.generate(roles.length, (i) {
              final r = roles[i];
              final active = _selectedIndex == i;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedIndex = i);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(18),
                    border: active
                        ? Border.all(color: AqariColors.primary, width: 2)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: AqariColors.primaryContainer
                            .withValues(alpha: 0.05),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.primary
                                  : AqariColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              r.icon,
                              size: 24,
                              color: active
                                  ? AqariColors.onPrimary
                                  : AqariColors.primary,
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
                                      r.title,
                                      style: AqariTypography.headlineSm
                                          .copyWith(color: AqariColors.primary),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? AqariColors.secondaryFixed
                                            : AqariColors.surfaceContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        r.pill,
                                        style: AqariTypography.labelSm.copyWith(
                                          color: AqariColors.onSurfaceVariant,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  r.subtitle,
                                  style: AqariTypography.bodySm
                                      .copyWith(color: AqariColors.secondary),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: active
                                  ? AqariColors.primary
                                  : AqariColors.surfaceContainerHighest,
                              border: Border.all(
                                color: active
                                    ? AqariColors.primary
                                    : AqariColors.outlineVariant,
                                width: 1.5,
                              ),
                            ),
                            child: active
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.only(left: 58),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.desc,
                              style: AqariTypography.bodyMd.copyWith(
                                  color: AqariColors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(r.footerIcon,
                                    size: 14, color: AqariColors.secondary),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    r.footer,
                                    style: AqariTypography.labelSm
                                        .copyWith(color: AqariColors.outline),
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
              );
            }),

            // Continue CTA
            const SizedBox(height: 6),
            SizedBox(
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
                onPressed: () async {
                  final role = _selectedIndex == 1 ? 'investor' : 'buyer_owner';
                  AqariAppState.instance.lockRole(role);
                  try {
                    await AqariSupabaseService.instance.saveLockedRole(role);
                  } catch (_) {}
                  if (!context.mounted) return;
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AqariAppState.instance.homeRouteForRole,
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.arrow_forward, size: 19),
                label: Text(
                  tr('Continue', 'متابعة'),
                  style: AqariTypography.labelLg.copyWith(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline,
                    size: 15, color: AqariColors.secondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tr(
                      'This role is registered once for your account and cannot be changed later.',
                      'يتم تسجيل هذا الدور مرة واحدة للحساب ولا يمكن تغييره لاحقاً.',
                    ),
                    textAlign: TextAlign.center,
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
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

class _RoleData {
  final IconData icon;
  final String title;
  final String pill;
  final String subtitle;
  final String desc;
  final IconData footerIcon;
  final String footer;

  const _RoleData({
    required this.icon,
    required this.title,
    required this.pill,
    required this.subtitle,
    required this.desc,
    required this.footerIcon,
    required this.footer,
  });
}
