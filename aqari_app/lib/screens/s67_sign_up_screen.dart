import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/google_logo.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _pwCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();

  String _countryCode = '+20';
  String _flag = '🇪🇬';
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _acceptedTerms = false;
  bool _isSubmitting = false;
  String? _errorMsg;

  bool _isValidGmail(String email) =>
      RegExp(r'^[A-Za-z0-9._%+-]+@gmail\.com$', caseSensitive: false)
          .hasMatch(email.trim());

  String? _formattedPhone() {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 9) return null;
    final cleanDigits = digits.startsWith('0') ? digits.substring(1) : digits;
    if (_countryCode == '+20' && !RegExp(r'^1[0125]\d{8}$').hasMatch(cleanDigits)) {
      return null;
    }
    return '$_countryCode$cleanDigits';
  }

  Future<void> _submitSignUp() async {
    if (_isSubmitting) return;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final formattedPhone = _formattedPhone();
    final pw = _pwCtrl.text;
    final confirm = _confirmCtrl.text;

    if (name.length < 2) {
      setState(() => _errorMsg = tr('Enter your full name.', 'أدخل اسمك الكامل.'));
      return;
    }
    if (!_isValidGmail(email)) {
      setState(() => _errorMsg = tr(
        'Invalid Gmail: email must be a valid @gmail.com address.',
        'البريد الإلكتروني غير صحيح: يجب إدخال حساب جيميل ينتهي بـ @gmail.com.',
      ));
      return;
    }
    if (pw.length <= 8) {
      setState(() => _errorMsg = tr(
        'Weak or invalid password: password must be more than 8 characters (9+ characters).',
        'كلمة المرور ضعيفة: يجب أن تكون أكبر من 8 أحرف (9 أحرف على الأقل).',
      ));
      return;
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(pw) || !RegExp(r'[0-9]').hasMatch(pw)) {
      setState(() => _errorMsg = tr(
        'Weak password: include both letters and numbers.',
        'كلمة المرور ضعيفة: يجب أن تحتوي على حروف وأرقام معاً.',
      ));
      return;
    }
    if (pw != confirm) {
      setState(() => _errorMsg = tr('Passwords do not match.', 'كلمتا المرور غير متطابقتين.'));
      return;
    }
    if (formattedPhone == null) {
      setState(() => _errorMsg = tr(
        'Please enter a valid mobile phone number (e.g. 010 1234 5678).',
        'يرجى إدخال رقم هاتف محمول صحيح (مثال: 01274269853).',
      ));
      return;
    }
    if (!_acceptedTerms) {
      setState(() => _errorMsg = tr('Please accept Terms and Privacy Policy.', 'يرجى الموافقة على الشروط وسياسة الخصوصية.'));
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMsg = null;
    });

    try {
      AqariAppState.instance.resetSessionRole();
      final res = await AqariSupabaseService.instance.signUp(
        email: email,
        password: pw,
        fullName: name,
        phone: formattedPhone,
      );
      AqariAppState.instance.lastRegisteredEmail = email;
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final hasSession = res['access_token'] is String &&
          (res['access_token'] as String).isNotEmpty;
      if (hasSession) {
        // Account is saved in DB; clear auto-session so user signs in explicitly on LoginScreen.
        await AqariSupabaseService.instance.signOut();
        AqariAppState.instance.lastRegisteredEmail = email;
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'Account created & saved to database! Please sign in now.',
                'تم إنشاء الحساب وحفظه في قاعدة البيانات! يمكنك تسجيل الدخول الآن.',
              ),
            ),
          ),
        );
        Navigator.of(context).pushReplacementNamed(AqariRouteNames.login);
      } else {
        Navigator.of(context).pushNamed(AqariRouteNames.otpVerification);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMsg = tr(
          'Sign up failed: ${e.toString()}',
          'تعذر إنشاء الحساب: ${e.toString()}',
        );
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _pwCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pw = _pwCtrl.text;
    int score = 0;
    if (pw.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(pw)) score++;
    if (RegExp(r'[0-9]').hasMatch(pw)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(pw) || pw.length >= 12) score++;

    final strengthText = pw.isEmpty || score <= 1
        ? tr('WEAK', 'ضعيفة')
        : score <= 3
            ? tr('MEDIUM', 'متوسطة')
            : tr('STRONG', 'قوية');
    final strengthColor = pw.isEmpty
        ? AqariColors.outline
        : score <= 1
            ? AqariColors.error
            : score <= 3
                ? AqariColors.secondary
                : AqariColors.emeraldText;

    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset('assets/images/logo.png', height: 64),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  tr('Create Your Account', 'إنشاء حساب جديد'),
                  style: AqariTypography.headlineLg
                      .copyWith(color: AqariColors.primary),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  tr(
                    'Join AQARI and discover smarter ways to buy and invest in real estate.',
                    'انضم إلى عقاري واكتشف طرقاً أذكى لشراء العقارات والاستثمار فيها.',
                  ),
                  textAlign: TextAlign.center,
                  style: AqariTypography.bodyMd
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 24),

              // Full Name
              _label(tr('Full Name', 'الاسم الكامل')),
              _input(
                controller: _nameCtrl,
                hint: tr('e.g. Ahmed Mansour', 'مثال: أحمد منصور'),
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 14),

              // Email Address
              _label(tr('Email Address', 'البريد الإلكتروني')),
              _input(
                controller: _emailCtrl,
                hint: 'name@example.com',
                icon: Icons.mail_outline,
                keyboard: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),

              // Phone Number
              _label(tr('Phone Number', 'رقم الهاتف')),
              Row(
                children: [
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      setState(() {
                        if (v == '+20') {
                          _countryCode = '+20';
                          _flag = '🇪🇬';
                        } else if (v == '+966') {
                          _countryCode = '+966';
                          _flag = '🇸🇦';
                        } else {
                          _countryCode = '+971';
                          _flag = '🇦🇪';
                        }
                      });
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: '+20', child: Text('🇪🇬 +20 Egypt')),
                      PopupMenuItem(
                          value: '+966', child: Text('🇸🇦 +966 Saudi')),
                      PopupMenuItem(value: '+971', child: Text('🇦🇪 +971 UAE')),
                    ],
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLowest,
                        borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(12)),
                      ),
                      child: Row(
                        children: [
                          Text(_flag, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 4),
                          Text(
                            _countryCode,
                            style: AqariTypography.labelMd
                                .copyWith(color: AqariColors.onSurfaceVariant),
                          ),
                          const Icon(Icons.expand_more,
                              size: 18, color: AqariColors.outline),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 1),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: tr('Enter mobile number', 'أدخل رقم الهاتف'),
                          hintStyle: AqariTypography.bodyMd
                              .copyWith(color: AqariColors.outline),
                          filled: true,
                          fillColor: AqariColors.surfaceContainerLowest,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(12)),
                            borderSide: AqariNumericValidator.validatePhoneText(
                                      _phoneCtrl.text,
                                      required: false,
                                    ) !=
                                    null
                                ? const BorderSide(
                                    color: AqariColors.error, width: 1.5)
                                : BorderSide.none,
                          ),
                          border: const OutlineInputBorder(
                            borderRadius: BorderRadius.horizontal(
                                right: Radius.circular(12)),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (AqariNumericValidator.validatePhoneText(
                    _phoneCtrl.text,
                    required: false,
                  ) !=
                  null) ...[
                const SizedBox(height: 5),
                Text(
                  AqariNumericValidator.validatePhoneText(
                    _phoneCtrl.text,
                    required: false,
                  )!,
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Password
              _label(tr('Password', 'كلمة المرور')),
              TextField(
                controller: _pwCtrl,
                obscureText: _obscure1,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: '••••••••••••',
                  prefixIcon: const Icon(Icons.lock_outline,
                      size: 19, color: AqariColors.outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure1 ? Icons.visibility : Icons.visibility_off,
                      size: 19,
                      color: AqariColors.outline,
                    ),
                    onPressed: () => setState(() => _obscure1 = !_obscure1),
                  ),
                  filled: true,
                  fillColor: AqariColors.surfaceContainerLowest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(4, (i) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: i < score
                            ? strengthColor
                            : AqariColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tr('8+ chars, 1 number, 1 uppercase', '٨ أحرف على الأقل، رقم وحرف كبير'),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.outline)),
                  Text(strengthText,
                      style: AqariTypography.labelSm
                          .copyWith(color: strengthColor)),
                ],
              ),
              const SizedBox(height: 14),

              // Confirm Password
              _label(tr('Confirm Password', 'تأكيد كلمة المرور')),
              TextField(
                controller: _confirmCtrl,
                obscureText: _obscure2,
                decoration: InputDecoration(
                  hintText: '••••••••••••',
                  prefixIcon: const Icon(Icons.lock_clock_outlined,
                      size: 19, color: AqariColors.outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure2 ? Icons.visibility : Icons.visibility_off,
                      size: 19,
                      color: AqariColors.outline,
                    ),
                    onPressed: () => setState(() => _obscure2 = !_obscure2),
                  ),
                  filled: true,
                  fillColor: AqariColors.surfaceContainerLowest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Terms Checkbox
              CheckboxListTile(
                value: _acceptedTerms,
                activeColor: AqariColors.primary,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text.rich(
                  TextSpan(
                    text: tr('I agree to the ', 'أوافق على '),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                    children: [
                      TextSpan(
                        text: tr('Terms and Conditions', 'الشروط والأحكام'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      TextSpan(text: tr(' and acknowledge the ', ' وأقر بـ ')),
                      TextSpan(
                        text: tr('Privacy Policy.', 'سياسة الخصوصية.'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
                onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
              ),
              const SizedBox(height: 14),

              if (_errorMsg != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AqariColors.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AqariColors.onErrorContainer, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMsg!,
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Create Account Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.primaryContainer,
                    foregroundColor: AqariColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _submitSignUp,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          tr('Create Account', 'إنشاء الحساب'),
                          style: AqariTypography.labelLg
                              .copyWith(color: Colors.white),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // OR Divider
              Row(
                children: [
                  const Expanded(
                      child: Divider(color: AqariColors.surfaceContainerHighest)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(tr('OR', 'أو'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.outline)),
                  ),
                  const Expanded(
                      child: Divider(color: AqariColors.surfaceContainerHighest)),
                ],
              ),
              const SizedBox(height: 16),

              // Google Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.surfaceContainerLowest,
                    foregroundColor: AqariColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          setState(() {
                            _isSubmitting = true;
                            _errorMsg = null;
                          });
                          try {
                            await AqariSupabaseService.instance
                                .signInWithGoogleOAuth();
                            if (!mounted) return;
                            setState(() => _isSubmitting = false);
                          } catch (e) {
                            if (!mounted) return;
                            setState(() {
                              _isSubmitting = false;
                              _errorMsg = tr(
                                'Google Sign-In unavailable: ${e.toString()}',
                                'المتابعة بجوجل غير متاحة حالياً: ${e.toString()}',
                              );
                            });
                          }
                        },
                  icon: const GoogleLogoIcon(size: 20),
                  label: Text(tr('Continue with Google', 'المتابعة باستخدام جوجل')),
                ),
              ),
              const SizedBox(height: 22),

              // Login Link
              Center(
                child: GestureDetector(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AqariRouteNames.login),
                  child: Text.rich(
                    TextSpan(
                      text: tr('Already have an account? ', 'لديك حساب بالفعل؟ '),
                      style: AqariTypography.bodyMd
                          .copyWith(color: AqariColors.onSurfaceVariant),
                      children: [
                        TextSpan(
                          text: tr('Login', 'تسجيل الدخول'),
                          style: AqariTypography.labelLg
                              .copyWith(color: AqariColors.secondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboard,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AqariTypography.bodyMd.copyWith(color: AqariColors.outline),
        prefixIcon: Icon(icon, size: 19, color: AqariColors.outline),
        filled: true,
        fillColor: AqariColors.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
