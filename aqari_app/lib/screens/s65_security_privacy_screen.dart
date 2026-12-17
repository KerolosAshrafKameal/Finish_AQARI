import 'package:flutter/material.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class SecurityPrivacyScreen extends StatefulWidget {
  const SecurityPrivacyScreen({super.key});

  @override
  State<SecurityPrivacyScreen> createState() => _SecurityPrivacyScreenState();
}

class _SecurityPrivacyScreenState extends State<SecurityPrivacyScreen> {
  bool _pwdExpanded = true;
  bool _twoFaEnabled = true;
  bool _profileVisible = true;
  bool _contactSharing = true;
  bool _aiRecs = true;
  bool _telemetry = false;
  bool _offMarket = true;
  bool _macSessionActive = true;
  bool _ipadSessionActive = true;

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          tr('Security & Privacy', 'الأمان والخصوصية'),
          style:
              AqariTypography.headlineSm.copyWith(color: AqariColors.onSurface),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                tr('AQARI', 'عقاري'),
                style: AqariTypography.labelMd
                    .copyWith(color: AqariColors.primary),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_user,
                    size: 15, color: AqariColors.secondary),
                const SizedBox(width: 6),
                Text(
                  tr('AQARI CLIENT PROTECTION', 'حماية عملاء عقاري'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              tr('Security & Privacy', 'الأمان والخصوصية'),
              style: AqariTypography.headlineMd
                  .copyWith(color: AqariColors.primary),
            ),
            Text(
              tr(
                'Manage your credentials, two-factor authentication, active sessions, and data privacy.',
                'إدارة بيانات الدخول والمصادقة الثنائية والجلسات النشطة وخصوصية البيانات.',
              ),
              style: AqariTypography.bodyMd
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),

            // 1. Account Security Health Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AqariColors.emeraldBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.shield,
                            size: 28, color: AqariColors.emeraldText),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('SECURITY POSTURE', 'مستوى الأمان'),
                              style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                  fontSize: 10),
                            ),
                            Text(
                              tr('High Protection (Strong)', 'حماية عالية (قوي)'),
                              style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AqariColors.emeraldBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('• 98% Score', '• درجة 98%'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.emeraldText),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      value: 0.98,
                      minHeight: 6,
                      backgroundColor: AqariColors.surfaceContainer,
                      valueColor:
                          AlwaysStoppedAnimation(AqariColors.emeraldText),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _healthRow(
                      Icons.mail_outline,
                      tr('Verified Email', 'البريد الموثق'),
                      'y.mansour@investments.eg',
                      tr('Verified', 'موثق'),
                      emerald: true),
                  const SizedBox(height: 8),
                  _healthRow(
                      Icons.phone_iphone,
                      tr('Verified Phone', 'الهاتف الموثق'),
                      AqariAppState.instance.currentUserPhone.isNotEmpty
                          ? AqariAppState.instance.currentUserPhone
                          : tr('Not set yet', 'غير مسجل بعد'),
                      AqariAppState.instance.currentUserPhone.isNotEmpty
                          ? tr('Verified', 'موثق')
                          : tr('Unverified', 'غير موثق'),
                      emerald: AqariAppState.instance.currentUserPhone.isNotEmpty),
                  const SizedBox(height: 8),
                  _healthRow(
                      Icons.key,
                      tr('Master Password', 'كلمة المرور الرئيسية'),
                      tr('Updated 45 days ago', 'محدّثة منذ 45 يوماً'),
                      tr('Strong', 'قوية')),
                  const SizedBox(height: 8),
                  _healthRow(
                      Icons.phonelink_lock,
                      tr('Two-Factor Auth', 'المصادقة الثنائية'),
                      tr('SMS OTP & Authenticator', 'رمز SMS وتطبيق المصادقة'),
                      tr('Active', 'مفعّلة'),
                      gold: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Change Password
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => setState(() => _pwdExpanded = !_pwdExpanded),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.lock_reset,
                              size: 20, color: AqariColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tr('Change Password', 'تغيير كلمة المرور'),
                                  style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.primary, fontSize: 16)),
                              Text(
                                  tr('Update your portfolio protection key',
                                      'تحديث مفتاح حماية المحفظة'),
                                  style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        Icon(_pwdExpanded
                            ? Icons.expand_less
                            : Icons.expand_more),
                      ],
                    ),
                  ),
                  if (_pwdExpanded) ...[
                    const SizedBox(height: 14),
                    _pwdField(
                        tr('Current Password', 'كلمة المرور الحالية'),
                        '••••••••••••'),
                    const SizedBox(height: 10),
                    _pwdField(
                        tr('New Password', 'كلمة المرور الجديدة'),
                        tr('Enter new passcode', 'أدخل كلمة مرور جديدة')),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(tr('Security Strength', 'قوة الحماية'),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant)),
                              Text(tr('Strong (4/4)', 'قوية (4/4)'),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.emeraldText)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: List.generate(
                              4,
                              (i) => Expanded(
                                child: Container(
                                  height: 4,
                                  margin: EdgeInsets.only(right: i < 3 ? 5 : 0),
                                  decoration: BoxDecoration(
                                    color: AqariColors.emeraldText,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _pwdField(
                        tr('Confirm New Password', 'تأكيد كلمة المرور الجديدة'),
                        tr('Re-enter new password', 'أعد إدخال كلمة المرور')),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primary,
                          foregroundColor: AqariColors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(tr(
                                    'Master credentials updated successfully.',
                                    'تم تحديث بيانات الدخول بنجاح.'))),
                          );
                        },
                        icon: const Icon(Icons.enhanced_encryption, size: 18),
                        label: Text(
                            tr('Update Password', 'تحديث كلمة المرور')),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Two-Factor Auth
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
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                tr('Two-Factor Authentication',
                                    'المصادقة الثنائية'),
                                style: AqariTypography.headlineSm.copyWith(
                                    color: AqariColors.primary, fontSize: 16)),
                            Text(
                              _twoFaEnabled
                                  ? tr('• Currently Enabled', '• مفعّلة حالياً')
                                  : tr('Disabled', 'معطّلة'),
                              style: AqariTypography.labelSm.copyWith(
                                color: _twoFaEnabled
                                    ? AqariColors.emeraldText
                                    : AqariColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _twoFaEnabled,
                        activeTrackColor: AqariColors.primary,
                        onChanged: (v) => setState(() => _twoFaEnabled = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Requires an OTP code via authenticated SMS or authenticator app when signing in from an unrecognized device or authorizing binding purchase agreements.',
                      'يتطلب رمز تحقق OTP عبر رسالة نصية أو تطبيق المصادقة عند تسجيل الدخول من جهاز جديد أو اعتماد عقود الشراء.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.token,
                            size: 19, color: AqariColors.secondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tr(
                              'Manage Authenticator App or Backup Codes',
                              'إدارة تطبيق المصادقة أو رموز النسخ الاحتياطي',
                            ),
                            style: AqariTypography.labelMd
                                .copyWith(color: AqariColors.onSurface),
                          ),
                        ),
                        const Icon(Icons.chevron_right, size: 19),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Active Sessions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Active Sessions', 'الجلسات النشطة'),
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.primary, fontSize: 16)),
                  Text(
                    tr(
                      '${1 + (_macSessionActive ? 1 : 0) + (_ipadSessionActive ? 1 : 0)} authenticated devices currently signed in',
                      '${1 + (_macSessionActive ? 1 : 0) + (_ipadSessionActive ? 1 : 0)} أجهزة موثقة مسجلة الدخول حالياً',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  _deviceRow(
                    Icons.phone_iphone,
                    tr('iPhone 15 Pro (This Device)', 'iPhone 15 Pro (هذا الجهاز)'),
                    tr('AQARI App • Cairo, Egypt', 'تطبيق عقاري • القاهرة، مصر'),
                    trailing: Text(tr('Active Now', 'نشط الآن'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.emeraldText)),
                  ),
                  if (_macSessionActive) ...[
                    const SizedBox(height: 8),
                    _deviceRow(
                      Icons.laptop_mac,
                      'MacBook Pro 16"',
                      tr(
                        'Safari • New Cairo • Active 3 hrs ago',
                        'Safari • القاهرة الجديدة • نشط منذ 3 ساعات',
                      ),
                      trailing: TextButton(
                        onPressed: () =>
                            setState(() => _macSessionActive = false),
                        child: Text(tr('Terminate', 'إنهاء'),
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.error)),
                      ),
                    ),
                  ],
                  if (_ipadSessionActive) ...[
                    const SizedBox(height: 8),
                    _deviceRow(
                      Icons.tablet_mac,
                      'iPad Air',
                      tr(
                        'AQARI App • Giza • Active Oct 24',
                        'تطبيق عقاري • الجيزة • نشط 24 أكتوبر',
                      ),
                      trailing: TextButton(
                        onPressed: () =>
                            setState(() => _ipadSessionActive = false),
                        child: Text(tr('Terminate', 'إنهاء'),
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.error)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.surfaceContainer,
                        foregroundColor: AqariColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => setState(() {
                        _macSessionActive = false;
                        _ipadSessionActive = false;
                      }),
                      icon: const Icon(Icons.logout, size: 17),
                      label: Text(
                          tr('Sign Out of All Other Sessions',
                              'تسجيل الخروج من كافة الأجهزة الأخرى')),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. Privacy & Data Governance
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Privacy & Data Governance', 'الخصوصية وحوكمة البيانات'),
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.primary, fontSize: 16)),
                  Text(
                      tr('Control visibility, indexing, and broker sharing',
                          'التحكم في الظهور ومشاركة البيانات مع الوسطاء'),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 10),
                  _switchRow(
                      tr('Profile Visibility', 'ظهور الملف الشخصي'),
                      tr(
                        'Visible only to verified, licensed Egyptian real estate brokers',
                        'مرئي فقط للوسطاء العقاريين المرخصين والموثقين في مصر',
                      ),
                      _profileVisible,
                      (v) => setState(() => _profileVisible = v)),
                  _switchRow(
                      tr('Direct Contact Sharing', 'مشاركة بيانات التواصل'),
                      tr(
                        'Permit developer VIP desks to contact you regarding scheduled viewings',
                        'السماح لمكاتب المطورين بالتواصل معك بشأن المعاينات المجدولة',
                      ),
                      _contactSharing,
                      (v) => setState(() => _contactSharing = v)),
                  _switchRow(
                      tr('AI Portfolio Recommendations', 'توصيات المحفظة الذكية'),
                      tr(
                        'Tailor suggested compounds based on saved inquiries',
                        'تخصيص ترشيحات الكمبوندات بناءً على استفساراتك المحفوظة',
                      ),
                      _aiRecs,
                      (v) => setState(() => _aiRecs = v)),
                  _switchRow(
                      tr('Diagnostic & 3D Telemetry', 'بيانات الأداء والعرض ثلاثي الأبعاد'),
                      tr(
                        'Anonymous performance diagnostics for 3D walkthrough rendering',
                        'بيانات أداء مجهولة المصدر لتحسين الجولات ثلاثية الأبعاد',
                      ),
                      _telemetry,
                      (v) => setState(() => _telemetry = v)),
                  _switchRow(
                      tr('Off-Market Launch Previews', 'معاينات الإطلاقات الحصرية'),
                      tr(
                        'Receive pre-launch invites for North Coast & New Cairo releases',
                        'استلام دعوات ما قبل الإطلاق لمشروعات الساحل الشمالي والقاهرة الجديدة',
                      ),
                      _offMarket,
                      (v) => setState(() => _offMarket = v)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 6. Regulatory & Legal Data
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Regulatory & Legal Data', 'البيانات التنظيمية والقانونية'),
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.primary, fontSize: 16)),
                  Text(
                      tr('Egyptian Data Protection Law No. 151 compliance',
                          'الامتثال لقانون حماية البيانات المصري رقم 151'),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant)),
                  const SizedBox(height: 10),
                  _legalTile(Icons.download_for_offline_outlined,
                      tr('Request a Copy of My Data', 'طلب نسخة من بياناتي')),
                  const SizedBox(height: 6),
                  _legalTile(Icons.description_outlined,
                      tr('AQARI Privacy Policy', 'سياسة الخصوصية في عقاري')),
                  const SizedBox(height: 6),
                  _legalTile(Icons.gavel_outlined,
                      tr('Terms & Conditions of Service', 'شروط وأحكام الخدمة')),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 7. Danger Zone
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.errorContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Irreversible Actions', 'إجراءات غير قابلة للتراجع'),
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.error)),
                  const SizedBox(height: 6),
                  Text(
                      tr('Delete Account & Personal Records',
                          'حذف الحساب والسجلات الشخصية'),
                      style: AqariTypography.labelLg
                          .copyWith(color: AqariColors.onErrorContainer)),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Account deletion cannot proceed while active purchase requests (#PR-89241) or pending escrow obligations exist under Egyptian property regulations.',
                      'لا يمكن حذف الحساب أثناء وجود طلبات شراء نشطة (#PR-89241) أو التزامات ضمان عقارية معلقة وفقاً للوائح المصرية.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.surfaceContainerLowest,
                        foregroundColor: AqariColors.error,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(tr('Action Restricted', 'إجراء مقيّد')),
                            content: Text(tr(
                              'AQARI Compliance System detected an active Purchase Deed Request (#PR-89241) under legal escrow in New Cairo.',
                              'رصد نظام الامتثال وجود طلب شراء نشط (#PR-89241) قيد الضمان القانوني في القاهرة الجديدة.',
                            )),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(tr('Understood', 'مفهوم')),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.delete_forever, size: 18),
                      label: Text(
                          tr('Request Account Deletion', 'طلب حذف الحساب')),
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

  Widget _healthRow(IconData icon, String label, String val, String badge,
      {bool emerald = false, bool gold = false}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AqariColors.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onSurfaceVariant, fontSize: 10)),
                Text(val,
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.onSurface)),
              ],
            ),
          ),
          Text(
            badge,
            style: AqariTypography.labelSm.copyWith(
              color: emerald
                  ? AqariColors.emeraldText
                  : gold
                      ? AqariColors.secondary
                      : AqariColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pwdField(String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AqariTypography.labelMd
                .copyWith(color: AqariColors.onSurface)),
        const SizedBox(height: 5),
        TextField(
          obscureText: true,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: const Icon(Icons.visibility, size: 19),
            filled: true,
            fillColor: AqariColors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _deviceRow(IconData icon, String name, String meta,
      {required Widget trailing}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AqariColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.primary)),
                Text(meta,
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant)),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _switchRow(
      String title, String sub, bool val, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.onSurface)),
                Text(sub,
                    style: AqariTypography.bodySm.copyWith(
                        color: AqariColors.onSurfaceVariant, fontSize: 11)),
              ],
            ),
          ),
          Switch.adaptive(
            value: val,
            activeTrackColor: AqariColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _legalTile(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AqariColors.secondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title,
                style: AqariTypography.labelMd
                    .copyWith(color: AqariColors.onSurface)),
          ),
          const Icon(Icons.open_in_new,
              size: 16, color: AqariColors.onSurfaceVariant),
        ],
      ),
    );
  }
}
