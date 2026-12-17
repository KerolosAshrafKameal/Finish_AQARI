import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class PasswordResetSuccessScreen extends StatelessWidget {
  const PasswordResetSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    color: AqariColors.primary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 22),

              // Halo Shield Emblem
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer.withValues(
                        alpha: 0.45,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AqariColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user,
                      size: 42,
                      color: AqariColors.secondaryFixed,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AqariColors.secondaryFixed,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 14,
                        color: AqariColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AqariColors.secondaryFixed.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tr('● RECOVERY COMPLETE', '● اكتملت الاستعادة'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr('Password Reset Successful', 'تمت إعادة تعيين كلمة المرور بنجاح'),
                style: AqariTypography.headlineLg.copyWith(
                  color: AqariColors.primaryContainer,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  'Your password has been updated securely. You may now sign in to your AQARI portfolio and private listings.',
                  'تم تحديث كلمة المرور بأمان. يمكنك الآن تسجيل الدخول إلى محفظتك وقوائمك الخاصة في عقاري.',
                ),
                style: AqariTypography.bodyMd.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),

              // Security Audit Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.security_update_good,
                              color: AqariColors.secondary,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              tr('Security Notice', 'إشعار أمني'),
                              style: AqariTypography.labelLg.copyWith(
                                color: AqariColors.primaryContainer,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr('Protected', 'محمي'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _SecRow(
                      icon: Icons.near_me_outlined,
                      label: tr('Session Authenticated', 'تم توثيق الجلسة'),
                      value: tr('Cairo, Egypt', 'القاهرة، مصر'),
                    ),
                    const SizedBox(height: 8),
                    _SecRow(
                      icon: Icons.phonelink_lock,
                      label: tr('Active Sessions', 'الجلسات النشطة'),
                      value: tr('Refreshed', 'تم تحديثها'),
                      valColor: AqariColors.secondary,
                    ),
                    const SizedBox(height: 8),
                    _SecRow(
                      icon: Icons.schedule,
                      label: tr('Updated Time', 'وقت التحديث'),
                      value: tr('27 Nov, 04:42 (EET)', '27 نوفمبر، 04:42 (بتوقيت القاهرة)'),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 17,
                            color: AqariColors.emeraldText,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tr(
                                'Biometric and Multi-Factor access are enabled on your account.',
                                'الدخول البيومتري والمصادقة متعددة العوامل مفعّلان على حسابك.',
                              ),
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.primaryContainer,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(AqariRouteNames.login, (r) => false),
                  child: Text(
                    tr('Back to Login →', 'العودة لتسجيل الدخول ←'),
                    style: AqariTypography.labelLg,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil(AqariRouteNames.home, (r) => false),
                icon: const Icon(Icons.domain, size: 17),
                label: Text(tr('Browse Properties as Guest', 'تصفح العقارات كزائر')),
                style: TextButton.styleFrom(
                  foregroundColor: AqariColors.primaryContainer,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                tr('Didn’t perform this request?', 'لم تقم بهذا الطلب؟'),
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.support_agent,
                    size: 15,
                    color: AqariColors.secondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    tr('Contact Private Concierge 24/7', 'تواصل مع المستشار الخاص 24/7'),
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valColor;
  const _SecRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AqariColors.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AqariTypography.bodySm.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: AqariTypography.labelMd.copyWith(
            color: valColor ?? AqariColors.primaryContainer,
          ),
        ),
      ],
    );
  }
}
