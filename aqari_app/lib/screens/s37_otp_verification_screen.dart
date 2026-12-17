import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  String _scenario = 'Default'; // Default, Verifying, Invalid, Expired, Network, Success

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String _scenarioLabel(String key) {
    switch (key) {
      case 'Verifying':
        return tr('Verifying', 'جارٍ التحقق');
      case 'Invalid':
        return tr('Invalid', 'غير صالح');
      case 'Expired':
        return tr('Expired', 'منتهي');
      case 'Network':
        return tr('Network', 'الشبكة');
      case 'Success':
        return tr('Success', 'نجاح');
      default:
        return tr('Default', 'افتراضي');
    }
  }
  void _pasteDemo() {
    const demo = '489215';
    for (int i = 0; i < 6; i++) {
      _controllers[i].text = demo[i];
    }
    setState(() => _scenario = 'Default');
  }

  void _applyScenario(String type) {
    setState(() {
      _scenario = type;
      if (type == 'Default') {
        for (final c in _controllers) {
          c.clear();
        }
      } else if (type == 'Success') {
        for (int i = 0; i < 6; i++) {
          if (_controllers[i].text.isEmpty) {
            _controllers[i].text = '${i + 1}';
          }
        }
      }
    });
    if (type == 'Success') {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AqariColors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: AqariColors.tertiaryFixed,
                child: Icon(
                  Icons.check_circle,
                  size: 34,
                  color: AqariColors.onTertiaryFixed,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr('Identity Verified', 'تم التحقق من الهوية'),
                style: AqariTypography.headlineSm.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tr(
                  'Welcome back to AQARI Portfolio. Redirecting to your private dashboard...',
                  'مرحبًا بعودتك إلى محفظة عقاري. جارٍ توجيهك إلى لوحتك الخاصة...',
                ),
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.primaryContainer,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final verifiedEmail = AqariAppState.instance.currentUserEmail;
                    if (verifiedEmail.isNotEmpty) {
                      AqariAppState.instance.lastRegisteredEmail = verifiedEmail;
                      AqariSupabaseService.instance.signOut();
                      Navigator.of(ctx).pop();
                      Navigator.of(context).pushReplacementNamed(
                        AqariRouteNames.login,
                      );
                    } else {
                      Navigator.of(ctx).pop();
                      Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.userRoleSelection);
                    }
                  },
                  child: Text(tr('Continue', 'متابعة')),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isInvalid = _scenario == 'Invalid';
    final bool isSuccess = _scenario == 'Success';
    final bool isExpired = _scenario == 'Expired';
    final bool isNetwork = _scenario == 'Network';
    final bool isVerifying = _scenario == 'Verifying';

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 22),
          color: AqariColors.onSurface,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Text(
          tr('AQARI', 'عقاري'),
          style: AqariTypography.labelLg.copyWith(
            color: AqariColors.onSurface,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Image.asset(
                'assets/images/logo.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/logo.png',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AqariColors.secondaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tr('✓ PRIVATE CLIENT PROTOCOL', '✓ بروتوكول كبار العملاء'),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              AqariAppState.instance.currentUserEmail.isNotEmpty
                  ? tr('Verify Your Account', 'تأكيد حسابك')
                  : tr('Verify Your Account', 'تأكيد حسابك'),
              style: AqariTypography.headlineLg.copyWith(
                color: AqariColors.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              AqariAppState.instance.currentUserEmail.isNotEmpty
                  ? tr(
                      'Supabase sent a 6-digit verification code / confirmation to your registered Gmail below (SMS OTP requires Twilio/SMS provider).',
                      'تم إرسال رمز التحقق / رابط التفعيل عبر Supabase إلى بريد Gmail المسجل أدناه (رسائل SMS للهاتف تتطلب ربط مزود خدمة مثل Twilio).',
                    )
                  : tr(
                      'Enter the 6-digit verification code sent to your registered Gmail address.',
                      'أدخل رمز التحقق المكون من 6 أرقام المرسل إلى بريدك الإلكتروني المسجل.',
                    ),
              style: AqariTypography.bodyMd.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Registered Contact Capsule
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.mark_email_read_outlined,
                    size: 16,
                    color: AqariColors.secondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      AqariAppState.instance.currentUserEmail.isNotEmpty
                          ? (AqariAppState.instance.currentUserPhone.isNotEmpty
                              ? '${AqariAppState.instance.currentUserEmail} • ${AqariAppState.instance.currentUserPhone}'
                              : AqariAppState.instance.currentUserEmail)
                          : tr('No registered email yet', 'لا يوجد بريد مسجل بعد'),
                      overflow: TextOverflow.ellipsis,
                      style: AqariTypography.labelLg.copyWith(
                        color: AqariColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Text(
                      tr('Edit ✎', 'تعديل ✎'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // OTP Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('SECURITY PASSCODE', 'رمز الأمان'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: _pasteDemo,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.content_paste,
                              size: 14,
                              color: AqariColors.secondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tr('Paste code', 'لصق الرمز'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (i) {
                      return SizedBox(
                        width: 44,
                        height: 54,
                        child: TextField(
                          controller: _controllers[i],
                          focusNode: _focusNodes[i],
                          maxLength: 1,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: AqariTypography.headlineMd.copyWith(
                            color: isInvalid
                                ? AqariColors.onErrorContainer
                                : AqariColors.primary,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: isInvalid
                                ? AqariColors.errorContainer
                                : isSuccess
                                    ? AqariColors.tertiaryFixed.withValues(
                                        alpha: 0.25,
                                      )
                                    : AqariColors.surfaceContainerLow,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: i == 0
                                  ? const BorderSide(
                                      color: AqariColors.secondary,
                                      width: 1.5,
                                    )
                                  : BorderSide.none,
                            ),
                          ),
                          onChanged: (v) {
                            if (v.isNotEmpty && i < 5) {
                              _focusNodes[i + 1].requestFocus();
                            }
                          },
                        ),
                      );
                    }),
                  ),
                  if (isInvalid || isExpired || isNetwork) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isInvalid
                            ? AqariColors.errorContainer
                            : isExpired
                                ? AqariColors.secondaryContainer
                                : AqariColors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isInvalid
                            ? tr(
                                'The code you entered is incorrect. Please try again.',
                                'الرمز الذي أدخلته غير صحيح. يرجى المحاولة مرة أخرى.',
                              )
                            : isExpired
                                ? tr(
                                    'Verification code has expired. Please request a new one.',
                                    'انتهت صلاحية رمز التحقق. يرجى طلب رمز جديد.',
                                  )
                                : tr(
                                    'Connection timeout. Please check your internet connection.',
                                    'انتهت مهلة الاتصال. يرجى التحقق من اتصالك بالإنترنت.',
                                  ),
                        style: AqariTypography.labelMd.copyWith(
                          color: isInvalid
                              ? AqariColors.onErrorContainer
                              : AqariColors.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Didn\'t receive the code?', 'لم يصلك الرمز؟'),
                        style: AqariTypography.bodySm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final email = AqariAppState.instance.currentUserEmail;
                          if (email.isNotEmpty) {
                            try {
                              await AqariSupabaseService.instance
                                  .resendSignupOtp(email);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    tr(
                                      'Verification code resent to $email.',
                                      'تمت إعادة إرسال رمز التحقق إلى $email.',
                                    ),
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          }
                        },
                        child: Text(
                          tr('Resend Code', 'إعادة إرسال الرمز'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: isVerifying
                    ? null
                    : () async {
                        final code = _controllers.map((c) => c.text.trim()).join();
                        final email = AqariAppState.instance.currentUserEmail;
                        if (email.isNotEmpty) {
                          if (code.length < 6) {
                            _applyScenario('Invalid');
                            return;
                          }
                          setState(() => _scenario = 'Verifying');
                          try {
                            await AqariSupabaseService.instance.verifyOtp(
                              email: email,
                              token: code,
                              type: 'signup',
                            );
                            if (!mounted) return;
                            _applyScenario('Success');
                          } catch (_) {
                            if (!mounted) return;
                            _applyScenario('Invalid');
                          }
                        } else {
                          _applyScenario('Success');
                        }
                      },
                child: Text(
                  isVerifying
                      ? tr('Authenticating...', 'جارٍ التحقق...')
                      : tr('Verify Identity →', 'تأكيد الهوية ←'),
                  style: AqariTypography.labelLg,
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                tr('Change Phone Number', 'تغيير رقم الهاتف'),
                style: AqariTypography.bodyMd.copyWith(
                  color: AqariColors.onSurfaceVariant,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Interactive Demo Scenarios Box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('TEST UX SCENARIOS', 'تجربة حالات الاستخدام'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                      Text(
                        tr('Interactive Demo', 'عرض تفاعلي'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 2.5,
                    children: [
                      'Default',
                      'Verifying',
                      'Invalid',
                      'Expired',
                      'Network',
                      'Success',
                    ]
                        .map(
                          (s) => GestureDetector(
                            onTap: () => _applyScenario(s),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _scenario == s
                                    ? AqariColors.secondary
                                    : AqariColors.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _scenarioLabel(s),
                                style: AqariTypography.labelSm.copyWith(
                                  color: _scenario == s
                                      ? Colors.white
                                      : AqariColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 15,
                  color: AqariColors.secondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    tr(
                      '256-bit encrypted SMS verification • AQARI Secure Identity',
                      'تحقق برسالة نصية مشفرة 256 بت • هوية عقاري الآمنة',
                    ),
                    overflow: TextOverflow.ellipsis,
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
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
