import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/google_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  String? _bannerMsg;
  bool _isError = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final savedEmail = AqariAppState.instance.lastRegisteredEmail;
    if (savedEmail.isNotEmpty) {
      _identifierCtrl.text = savedEmail;
    }
  }

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool _isValidGmail(String email) =>
      RegExp(r'^[A-Za-z0-9._%+-]+@gmail\.com$', caseSensitive: false)
          .hasMatch(email.trim());

  Future<void> _submit() async {
    if (_isLoading) return;
    final email = _identifierCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (email.isEmpty) {
      setState(() {
        _isError = true;
        _bannerMsg = tr(
          'Please enter your Gmail address.',
          'يرجى إدخال بريد Gmail الإلكتروني.',
        );
      });
      return;
    }
    if (!_isValidGmail(email)) {
      setState(() {
        _isError = true;
        _bannerMsg = tr(
          'Invalid Gmail: email must be a valid @gmail.com address (e.g. name@gmail.com).',
          'البريد الإلكتروني غير صحيح: يجب إدخال حساب جيميل ينتهي بـ @gmail.com.',
        );
      });
      return;
    }
    if (password.isEmpty) {
      setState(() {
        _isError = true;
        _bannerMsg = tr(
          'Please enter your password.',
          'يرجى إدخال كلمة المرور.',
        );
      });
      return;
    }
    if (password.length <= 8) {
      setState(() {
        _isError = true;
        _bannerMsg = tr(
          'Weak or invalid password: password must be more than 8 characters (9+ characters).',
          'كلمة المرور ضعيفة أو غير صالحة: يجب أن تكون أكبر من 8 أحرف (9 أحرف على الأقل).',
        );
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _isError = false;
      _bannerMsg = null;
    });

    try {
      await AqariSupabaseService.instance.signInWithPassword(
        email: email,
        password: password,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (AqariAppState.instance.isRoleLocked) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AqariAppState.instance.homeRouteForRole,
          (route) => false,
        );
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AqariRouteNames.userRoleSelection,
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      final errText = e.toString();
      final isInvalidCreds = errText.toLowerCase().contains('invalid') ||
          errText.contains('400') ||
          errText.contains('401') ||
          errText.toLowerCase().contains('not found');
      final isUnconfirmed = errText.toLowerCase().contains('not confirmed');
      setState(() {
        _isLoading = false;
        _isError = true;
        if (isUnconfirmed) {
          _bannerMsg = tr(
            'Your Gmail account is not confirmed yet. Please verify your email first.',
            'لم يتم تأكيد حساب Gmail بعد. يرجى تأكيد البريد الإلكتروني أولاً.',
          );
        } else if (isInvalidCreds) {
          _bannerMsg = tr(
            'Invalid Email or Password. This Gmail is not registered in the database or the password is wrong.',
            'البريد الإلكتروني أو كلمة المرور غير صحيحة. هذا الحساب غير مسجل في قاعدة البيانات أو كلمة المرور خاطئة.',
          );
        } else {
          _bannerMsg = tr(
            'Sign in failed: $errText',
            'فشل تسجيل الدخول: $errText',
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: AqariColors.primary,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 12),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 66,
                    height: 66,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                tr('Welcome Back', 'مرحباً بعودتك'),
                style: AqariTypography.headlineLg.copyWith(
                  color: AqariColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr(
                  'Sign in to continue your real estate journey.',
                  'سجل الدخول لمتابعة رحلتك العقارية.',
                ),
                style: AqariTypography.bodyMd.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),

              if (_bannerMsg != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isError
                        ? AqariColors.errorContainer
                        : AqariColors.tertiaryFixed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isError ? Icons.error_outline : Icons.check_circle,
                        color: _isError
                            ? AqariColors.onErrorContainer
                            : AqariColors.emeraldText,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _bannerMsg!,
                          style: AqariTypography.bodySm.copyWith(
                            color: _isError
                                ? AqariColors.onErrorContainer
                                : AqariColors.onTertiaryFixed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              Text(
                tr('Gmail Address', 'بريد Gmail الإلكتروني'),
                style: AqariTypography.labelMd.copyWith(
                  color: AqariColors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _identifierCtrl,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AqariColors.surfaceContainerLowest,
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: AqariColors.outline,
                  ),
                  hintText: tr(
                    'name@example.com or +20 100 000 0000',
                    'البريد الإلكتروني أو رقم الهاتف',
                  ),
                  hintStyle: AqariTypography.bodySm.copyWith(
                    color: AqariColors.outline,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                tr('Password', 'كلمة المرور'),
                style: AqariTypography.labelMd.copyWith(
                  color: AqariColors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AqariColors.surfaceContainerLowest,
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: AqariColors.outline,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AqariColors.outline,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  hintText: tr('Enter your password', 'أدخل كلمة المرور'),
                  hintStyle: AqariTypography.bodySm.copyWith(
                    color: AqariColors.outline,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Remember Me + Forgot Password
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _rememberMe = !_rememberMe),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: _rememberMe
                                ? AqariColors.primaryContainer
                                : AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AqariColors.outlineVariant,
                            ),
                          ),
                          child: _rememberMe
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tr('Remember Me', 'تذكرني'),
                          style: AqariTypography.bodyMd.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.forgotPassword),
                    child: Text(
                      tr('Forgot Password?', 'نسيت كلمة المرور؟'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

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
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          tr('Login', 'تسجيل الدخول'),
                          style: AqariTypography.labelLg.copyWith(
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 22),

              Row(
                children: [
                  const Expanded(
                    child: Divider(color: AqariColors.surfaceContainerHighest),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      tr('or', 'أو'),
                      style: AqariTypography.bodySm.copyWith(
                        color: AqariColors.outline,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(color: AqariColors.surfaceContainerHighest),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.surfaceContainerLowest,
                    foregroundColor: AqariColors.onSurface,
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isLoading
                      ? null
                      : () async {
                          setState(() {
                            _isLoading = true;
                            _isError = false;
                            _bannerMsg = null;
                          });
                          try {
                            await AqariSupabaseService.instance
                                .signInWithGoogleOAuth();
                            if (!mounted) return;
                            setState(() => _isLoading = false);
                          } catch (e) {
                            if (!mounted) return;
                            setState(() {
                              _isLoading = false;
                              _isError = true;
                              _bannerMsg = tr(
                                'Google Sign-In unavailable: ${e.toString()}',
                                'تسجيل الدخول بجوجل غير متاح حالياً: ${e.toString()}',
                              );
                            });
                          }
                        },
                  icon: const GoogleLogoIcon(size: 20),
                  label: Text(
                    tr('Continue with Google', 'المتابعة باستخدام جوجل'),
                    style: AqariTypography.labelLg,
                  ),
                ),
              ),
              const SizedBox(height: 26),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tr('Don\'t have an account? ', 'ليس لديك حساب؟ '),
                    style: AqariTypography.bodyMd.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AqariRouteNames.signUp),
                    child: Text(
                      tr('Create an Account', 'إنشاء حساب جديد'),
                      style: AqariTypography.labelLg.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                tr(
                  'By continuing, you agree to our Terms of Service and Privacy Policy.',
                  'بالمتابعة فإنك توافق على شروط الخدمة وسياسة الخصوصية.',
                ),
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.outline,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
