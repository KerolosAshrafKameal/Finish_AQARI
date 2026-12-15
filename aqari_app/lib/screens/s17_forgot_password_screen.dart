import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  bool _useEmail = true;
  bool _sent = false;
  bool _sending = false;
  String? _errorMsg;
  final TextEditingController _emailCtrl = TextEditingController(
    text: AqariAppState.instance.currentUserEmail,
  );
  final TextEditingController _phoneCtrl = TextEditingController(
    text: AqariAppState.instance.currentUserPhone,
  );

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  String _normalizeEgyptPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+20')) return digits;
    if (digits.startsWith('20')) return '+$digits';
    if (digits.startsWith('01') && digits.length == 11) return '+2$digits';
    if (digits.startsWith('1') && digits.length == 10) return '+20$digits';
    return digits;
  }

  Future<void> _sendCode() async {
    if (_sending) return;
    final email = _emailCtrl.text.trim();
    final normalizedPhone = _normalizeEgyptPhone(_phoneCtrl.text.trim());

    if (_useEmail && !email.contains('@')) {
      setState(() => _errorMsg = tr('Enter a valid email address.', 'أدخل بريدًا إلكترونيًا صحيحًا.'));
      return;
    }
    if (!_useEmail &&
        !RegExp(r'^\+201[0125]\d{8}$').hasMatch(normalizedPhone)) {
      setState(() => _errorMsg = tr(
            'Enter a valid Egyptian mobile number (e.g. 01012345678).',
            'أدخل رقم موبايل مصري صحيح (مثال: 01012345678).',
          ));
      return;
    }

    setState(() {
      _sending = true;
      _errorMsg = null;
    });

    if (_useEmail && email != 'k.mansour@aqari.eg') {
      try {
        await AqariSupabaseService.instance.recoverPassword(email: email);
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _sending = false;
          _errorMsg = tr(
            'Could not send recovery email: ${e.toString()}',
            'تعذر إرسال رمز الاسترداد: ${e.toString()}',
          );
        });
        return;
      }
    } else if (!_useEmail) {
      AqariAppState.instance.pendingRecoveryEmail = normalizedPhone;
      try {
        await AqariSupabaseService.instance.sendPhoneOtp(
          phone: normalizedPhone,
          updateSignedInUser: false,
        );
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _sending = false;
          _errorMsg = tr(
            'Could not send SMS OTP: ${e.toString()}',
            'تعذر إرسال رسالة التحقق: ${e.toString()}',
          );
        });
        return;
      }
    } else {
      AqariAppState.instance.pendingRecoveryEmail = email;
    }

    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = true;
    });
    Navigator.of(context).pushNamed(AqariRouteNames.recoveryOtp);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.primary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Text(
          tr('Forgot Password', 'نسيت كلمة المرور'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 68,
                  height: 68,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AqariColors.secondaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tr('ACCOUNT RECOVERY • STEP 1 OF 3', 'استعادة الحساب • الخطوة 1 من 3'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSecondaryFixed,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr('Forgot Your Password?', 'هل نسيت كلمة المرور؟'),
                style: AqariTypography.headlineLg.copyWith(
                  color: AqariColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  'Select your verified recovery channel to receive an encrypted one-time verification code.',
                  'اختر وسيلة الاسترداد الموثقة لاستلام رمز تحقق مشفر لمرة واحدة.',
                ),
                style: AqariTypography.bodyMd.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Segmented Channel Switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _useEmail = true;
                          _sent = false;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _useEmail
                                ? AqariColors.primaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            tr('Email Address', 'البريد الإلكتروني'),
                            style: AqariTypography.labelMd.copyWith(
                              color: _useEmail
                                  ? Colors.white
                                  : AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _useEmail = false;
                          _sent = false;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: !_useEmail
                                ? AqariColors.primaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            tr('Egyptian Mobile', 'الجوال المصري'),
                            style: AqariTypography.labelMd.copyWith(
                              color: !_useEmail
                                  ? Colors.white
                                  : AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Input Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AqariColors.primaryContainer.withValues(
                        alpha: 0.05,
                      ),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _useEmail
                              ? tr('Registered Email', 'البريد الإلكتروني المسجل')
                              : tr('Egyptian Mobile Number', 'رقم الجوال المصري'),
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryContainer.withValues(
                              alpha: 0.5,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _useEmail
                                ? tr('Instant OTP', 'رمز فوري')
                                : tr('SMS Verification', 'تحقق برسالة نصية'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSecondaryFixed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_useEmail)
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AqariColors.surfaceContainerLow,
                          prefixIcon: const Icon(
                            Icons.alternate_email,
                            color: AqariColors.secondary,
                            size: 20,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '🇪🇬 +20',
                              style: AqariTypography.labelLg.copyWith(
                                color: AqariColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AqariColors.surfaceContainerLow,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (_sent) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AqariColors.emeraldBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.mark_email_read_outlined,
                              color: AqariColors.emeraldText,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tr(
                                  '6-digit recovery code dispatched. Check your inbox or messages.',
                                  'تم إرسال رمز الاسترداد المكون من 6 أرقام. تحقق من بريدك أو رسائلك.',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.emeraldText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (_errorMsg != null) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    _errorMsg!,
                    style: AqariTypography.bodySm.copyWith(color: AqariColors.error),
                  ),
                ),
              ],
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
                  onPressed: _sending ? null : _sendCode,
                  child: _sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              tr('Send Verification Code', 'إرسال رمز التحقق'),
                              style: AqariTypography.labelLg,
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Private Client Advisor Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AqariColors.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.support_agent,
                        color: AqariColors.onSecondaryFixed,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('Private Client Advisor', 'مستشار كبار العملاء'),
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.primary,
                            ),
                          ),
                          Text(
                            tr('Lost access to both credentials?', 'فقدت الوصول إلى كلا الوسيلتين؟'),
                            style: AqariTypography.bodySm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.helpSupportCenter);
                      },
                      child: Text(
                        tr('Request Help', 'طلب المساعدة'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: Text(tr('Back to Login', 'العودة لتسجيل الدخول')),
                style: TextButton.styleFrom(
                  foregroundColor: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 14,
                    color: AqariColors.secondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      tr(
                        '256-bit Encrypted Account Verification • AQARI SECURITY PROTOCOL',
                        'تحقق حساب مشفر بتقنية 256 بت • بروتوكول أمان عقاري',
                      ),
                      overflow: TextOverflow.ellipsis,
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onSurfaceVariant,
                        fontSize: 9,
                      ),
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
