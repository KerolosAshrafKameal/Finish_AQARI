import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _pw1Ctrl = TextEditingController();
  final TextEditingController _pw2Ctrl = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _saving = false;
  String? _errorMsg;

  Future<void> _submitReset() async {
    if (_saving) return;
    final pw = _pw1Ctrl.text;
    final confirm = _pw2Ctrl.text;

    if (pw.isEmpty && confirm.isEmpty) {
      Navigator.of(context).pushNamed(AqariRouteNames.passwordResetSuccess);
      return;
    }
    if (pw.length < 8 || pw != confirm) {
      setState(() {
        _errorMsg = tr(
          'Password must be at least 8 characters and match confirmation.',
          'يجب أن لا تقل كلمة المرور عن 8 أحرف وأن تتطابق مع التأكيد.',
        );
      });
      return;
    }

    if (AqariSupabaseService.instance.isSignedIn) {
      setState(() {
        _saving = true;
        _errorMsg = null;
      });
      try {
        await AqariSupabaseService.instance.updatePassword(newPassword: pw);
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _errorMsg = tr(
            'Could not update password: ${e.toString()}',
            'تعذر تحديث كلمة المرور: ${e.toString()}',
          );
        });
        return;
      }
    }

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pushNamed(AqariRouteNames.passwordResetSuccess);
  }

  @override
  void dispose() {
    _pw1Ctrl.dispose();
    _pw2Ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pw = _pw1Ctrl.text;
    final hasLen = pw.length >= 8;
    final hasNumSym =
        RegExp(r'[0-9]').hasMatch(pw) && RegExp(r'[^A-Za-z0-9]').hasMatch(pw);
    final hasUpper = RegExp(r'[A-Z]').hasMatch(pw);

    int score = 0;
    if (pw.isNotEmpty) score = 1;
    if (hasLen) score++;
    if (hasUpper) score++;
    if (hasNumSym) score++;

    final strengthLabel = score <= 1
        ? tr('Weak', 'ضعيفة')
        : score == 2
            ? tr('Fair', 'متوسطة')
            : score == 3
                ? tr('Good', 'جيدة')
                : tr('Strong', 'قوية');
    final strengthColor = score <= 1
        ? AqariColors.error
        : score <= 3
            ? AqariColors.secondary
            : AqariColors.emeraldText;

    final bool matches = pw.isNotEmpty && _pw2Ctrl.text == pw;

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
          tr('Reset Password', 'إعادة تعيين كلمة المرور'),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Image.asset('assets/images/logo.png', height: 42)),
            const SizedBox(height: 16),
            Row(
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
                    'NEW CREDENTIALS • STEP 3 OF 3',
                    'بيانات دخول جديدة • الخطوة 3 من 3',
                  ),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr('Create a New Password', 'إنشاء كلمة مرور جديدة'),
              style: AqariTypography.headlineLg
                  .copyWith(color: AqariColors.primaryContainer),
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Your new password must be different from previous passwords and meet security guidelines.',
                'يجب أن تكون كلمة المرور الجديدة مختلفة عن السابقة ومطابقة لإرشادات الأمان.',
              ),
              style: AqariTypography.bodyMd
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),

            // New Password
            Text(
              tr('New Password', 'كلمة المرور الجديدة'),
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.primaryContainer),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _pw1Ctrl,
              obscureText: _obscure1,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: '••••••••••••',
                prefixIcon: const Icon(Icons.lock_outline, size: 19),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure1 ? Icons.visibility : Icons.visibility_off,
                    size: 19,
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
            const SizedBox(height: 10),

            // Strength Meter
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Security Strength', 'قوة كلمة المرور'),
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                Text(
                  strengthLabel,
                  style: AqariTypography.labelSm.copyWith(color: strengthColor),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: List.generate(4, (i) {
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                    decoration: BoxDecoration(
                      color: i < score
                          ? strengthColor
                          : AqariColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),

            // Requirements Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _reqRow(
                      tr('At least 8 characters', '8 أحرف على الأقل'), hasLen),
                  const SizedBox(height: 6),
                  _reqRow(
                      tr('At least 1 number & 1 special symbol',
                          'رقم واحد ورمز خاص على الأقل'),
                      hasNumSym),
                  const SizedBox(height: 6),
                  _reqRow(
                      tr('At least 1 uppercase letter', 'حرف كبير واحد على الأقل'),
                      hasUpper),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Confirm New Password
            Text(
              tr('Confirm New Password', 'تأكيد كلمة المرور الجديدة'),
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.primaryContainer),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _pw2Ctrl,
              obscureText: _obscure2,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: '••••••••••••',
                prefixIcon: const Icon(Icons.lock_reset, size: 19),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure2 ? Icons.visibility : Icons.visibility_off,
                    size: 19,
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
            if (_pw2Ctrl.text.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    matches ? Icons.check_circle : Icons.cancel,
                    size: 14,
                    color: matches ? AqariColors.emeraldText : AqariColors.error,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    matches
                        ? tr('Passwords match ✓', 'كلمتا المرور متطابقتان ✓')
                        : tr('Passwords do not match', 'كلمتا المرور غير متطابقتين'),
                    style: AqariTypography.labelSm.copyWith(
                      color:
                          matches ? AqariColors.emeraldText : AqariColors.error,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),

            if (_errorMsg != null) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _errorMsg!,
                  style: AqariTypography.bodySm.copyWith(color: AqariColors.error),
                ),
              ),
            ],
            // Submit Button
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
                onPressed: _saving ? null : _submitReset,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.arrow_forward, size: 18),
                label: Text(
                    tr('Reset Password', 'إعادة تعيين كلمة المرور')),
              ),
            ),
            const SizedBox(height: 10),

            // Devices Notice
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.devices,
                      size: 18, color: AqariColors.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr(
                        'You will be asked to log in again on all active devices.',
                        'سيُطلب منك تسجيل الدخول مرة أخرى على جميع الأجهزة النشطة.',
                      ),
                      textAlign: TextAlign.center,
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Concierge Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: AqariColors.secondaryContainer,
                    child: Icon(Icons.support_agent,
                        size: 20, color: AqariColors.onSecondaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Need concierge assistance?', 'هل تحتاج لمساعدة؟'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primaryContainer),
                        ),
                        Text(
                          tr(
                            'Private Client Advisory available 24/7',
                            'خدمة كبار العملاء متاحة على مدار الساعة',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AqariColors.secondary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reqRow(String text, bool met) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: met ? AqariColors.emeraldText : AqariColors.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: AqariTypography.bodySm.copyWith(
            color: met ? AqariColors.emeraldText : AqariColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
