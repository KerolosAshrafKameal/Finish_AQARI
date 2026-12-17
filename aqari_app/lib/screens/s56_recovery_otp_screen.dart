import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class RecoveryOtpScreen extends StatefulWidget {
  const RecoveryOtpScreen({super.key});

  @override
  State<RecoveryOtpScreen> createState() => _RecoveryOtpScreenState();
}

class _RecoveryOtpScreenState extends State<RecoveryOtpScreen> {
  final List<TextEditingController> _digits = [
    TextEditingController(text: '4'),
    TextEditingController(text: '9'),
    TextEditingController(text: '2'),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  String _scenario = 'Default'; // Default, Verifying, Invalid, Expired

  @override
  void dispose() {
    for (final c in _digits) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isInvalid = _scenario == 'Invalid';
    final bool isExpired = _scenario == 'Expired';
    final bool isVerifying = _scenario == 'Verifying';

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.onSurface),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          tr('Recovery OTP', 'رمز استعادة الحساب'),
          style:
              AqariTypography.headlineSm.copyWith(color: AqariColors.onSurface),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AqariColors.surfaceContainerHigh,
              backgroundImage: const AssetImage('assets/images/logo.png'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          children: [
            Image.asset('assets/images/logo.png', height: 42),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AqariColors.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  tr(
                    'IDENTITY VERIFICATION • STEP 2 OF 3',
                    'تأكيد الهوية • الخطوة 2 من 3',
                  ),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              tr('Verify Your Identity', 'تأكيد هويتك'),
              textAlign: TextAlign.center,
              style: AqariTypography.headlineLg
                  .copyWith(color: AqariColors.primaryContainer),
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Enter the verification code sent to your registered contact.',
                'أدخل رمز التحقق المرسل إلى وسيلة التواصل المسجلة.',
              ),
              textAlign: TextAlign.center,
              style: AqariTypography.bodyMd
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),

            // Delivery Target Capsule
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 15,
                    backgroundColor: AqariColors.surfaceContainer,
                    child: Icon(Icons.smartphone,
                        size: 16, color: AqariColors.primaryContainer),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('DELIVERY TARGET', 'وجهة الإرسال'),
                          style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSurfaceVariant, fontSize: 9),
                        ),
                        Text(
                          '+20 100 ••• ••89',
                          style: AqariTypography.labelLg
                              .copyWith(color: AqariColors.onSurface),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      tr('Change', 'تغيير'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.secondary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 6-Digit OTP Boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (i) {
                return SizedBox(
                  width: 48,
                  height: 56,
                  child: TextField(
                    controller: _digits[i],
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    keyboardType: TextInputType.number,
                    style: AqariTypography.headlineMd.copyWith(
                      color: isInvalid
                          ? AqariColors.error
                          : AqariColors.primaryContainer,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '•',
                      filled: true,
                      fillColor: isInvalid
                          ? AqariColors.errorContainer
                          : AqariColors.surfaceContainerLowest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) {
                      if (v.isNotEmpty && i < 5) {
                        FocusScope.of(context).nextFocus();
                      }
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),

            // Feedback Banner
            if (isInvalid)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 15, color: AqariColors.error),
                  const SizedBox(width: 5),
                  Text(
                    tr(
                      'Incorrect verification code. 2 attempts remaining.',
                      'رمز التحقق غير صحيح. متبقي محاولتان.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.error),
                  ),
                ],
              )
            else if (isExpired)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history,
                      size: 15, color: AqariColors.onSurfaceVariant),
                  const SizedBox(width: 5),
                  Text(
                    tr(
                      'Code expired for your security. Please request a new one.',
                      'انتهت صلاحية الرمز لأمانك. يرجى طلب رمز جديد.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                ],
              ),
            const SizedBox(height: 14),

            // Countdown / Resend
            if (!isExpired)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.schedule,
                      size: 16, color: AqariColors.secondary),
                  const SizedBox(width: 5),
                  Text(
                    tr('Didn\'t receive the code? ', 'لم يصلك الرمز؟ '),
                    style: AqariTypography.bodyMd
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  Text(
                    tr('Resend in 00:46', 'إعادة الإرسال خلال 00:46'),
                    style: AqariTypography.labelLg
                        .copyWith(color: AqariColors.primaryContainer),
                  ),
                ],
              )
            else
              TextButton.icon(
                onPressed: () async {
                  final email = AqariAppState.instance.pendingRecoveryEmail;
                  if (email.isNotEmpty && email != 'k.mansour@aqari.eg') {
                    try {
                      await AqariSupabaseService.instance
                          .recoverPassword(email: email);
                    } catch (_) {}
                  }
                  if (!mounted) return;
                  setState(() => _scenario = 'Default');
                },
                icon: const Icon(Icons.cached,
                    size: 18, color: AqariColors.secondary),
                label: Text(
                  tr('Resend new verification code', 'إعادة إرسال رمز تحقق جديد'),
                  style: AqariTypography.labelMd
                      .copyWith(color: AqariColors.secondary),
                ),
              ),
            const SizedBox(height: 20),

            // Verify Identity Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: isVerifying
                    ? null
                    : () async {
                        final code = _digits.map((c) => c.text.trim()).join();
                        final email = AqariAppState.instance.pendingRecoveryEmail;
                        if (email.isNotEmpty &&
                            email != 'k.mansour@aqari.eg' &&
                            code.length == 6) {
                          setState(() => _scenario = 'Verifying');
                          try {
                            await AqariSupabaseService.instance.verifyOtp(
                              email: email,
                              token: code,
                              type: 'recovery',
                            );
                            if (!context.mounted) return;
                            setState(() => _scenario = 'Default');
                            Navigator.of(context)
                                .pushNamed(AqariRouteNames.resetPassword);
                          } catch (_) {
                            if (!mounted) return;
                            setState(() => _scenario = 'Invalid');
                          }
                        } else {
                          Navigator.of(context)
                              .pushNamed(AqariRouteNames.resetPassword);
                        }
                      },
                icon: Icon(
                  isVerifying ? Icons.sync : Icons.arrow_forward,
                  size: 19,
                ),
                label: Text(isVerifying
                    ? tr('Verifying Authenticity...', 'جاري التحقق...')
                    : isInvalid
                        ? tr('Try Again', 'حاول مجدداً')
                        : tr('Verify Identity', 'تأكيد الهوية')),
              ),
            ),
            const SizedBox(height: 16),

            // Trust Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified_user_outlined,
                      size: 15, color: AqariColors.secondary),
                  const SizedBox(width: 6),
                  Text(
                    tr(
                      'Encrypted single-use verification code • AQARI Identity',
                      'رمز تحقق مشفر لمرة واحدة • هوية عقاري',
                    ),
                    style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onSurfaceVariant, fontSize: 10),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Interactive Prototype State Switcher
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.tune,
                              size: 14, color: AqariColors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            tr('SIMULATE STATE', 'محاكاة الحالة'),
                            style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                                fontSize: 10),
                          ),
                        ],
                      ),
                      Text(
                        tr('Interactive Prototype', 'نموذج تفاعلي'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.outline, fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      'Default',
                      'Verifying',
                      'Invalid',
                      'Expired',
                    ].map((s) {
                      final active = _scenario == s;
                      final sLabel = s == 'Verifying'
                          ? tr('Verifying', 'جاري التحقق')
                          : s == 'Invalid'
                              ? tr('Invalid', 'غير صحيح')
                              : s == 'Expired'
                                  ? tr('Expired', 'منتهي')
                                  : tr('Default', 'افتراضي');
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: InkWell(
                            onTap: () => setState(() => _scenario = s),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: active
                                    ? AqariColors.surfaceContainerLowest
                                    : AqariColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                sLabel,
                                style: AqariTypography.labelSm.copyWith(
                                  color: active
                                      ? AqariColors.primaryContainer
                                      : AqariColors.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
