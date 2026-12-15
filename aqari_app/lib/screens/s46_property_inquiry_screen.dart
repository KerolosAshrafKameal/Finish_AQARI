import 'package:flutter/material.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PropertyInquiryScreen extends StatefulWidget {
  const PropertyInquiryScreen({super.key});

  @override
  State<PropertyInquiryScreen> createState() => _PropertyInquiryScreenState();
}

class _PropertyInquiryScreenState extends State<PropertyInquiryScreen> {
  int _selectedSubject = 0;
  bool _submitted = false;
  bool _submitting = false;
  final TextEditingController _msgController = TextEditingController();
  late final TextEditingController _nameController = TextEditingController(
    text: AqariAppState.instance.currentUserName,
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: AqariAppState.instance.currentUserPhone,
  );
  late final TextEditingController _emailController = TextEditingController(
    text: AqariAppState.instance.currentUserEmail,
  );

  List<_SubjectItem> get _subjects => [
    _SubjectItem(
      tr('Property Details', 'تفاصيل العقار'),
      Icons.apartment,
    ),
    _SubjectItem(
      tr('Price & Plans', 'الأسعار وخطط السداد'),
      Icons.payments_outlined,
    ),
    _SubjectItem(
      tr('Availability', 'مدى التوفر'),
      Icons.event_available,
    ),
    _SubjectItem(
      tr('Other Request', 'طلب آخر'),
      Icons.more_horiz,
    ),
  ];

  @override
  void dispose() {
    _msgController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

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
          tr('Property Inquiry', 'استفسار عن العقار'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        actions: [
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
            // Subtitle & Brand Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(
                          'Need more information about this property?',
                          'هل تحتاج إلى مزيد من المعلومات حول هذا العقار؟',
                        ),
                        style: AqariTypography.bodySm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr('CONCIERGE ASSISTANCE', 'خدمة الاستشارات الخاصة'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Image.asset(
                  'assets/images/logo.png',
                  height: 30,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Selected Property Summary Card
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AqariPropertyImage(
                            unit: AqariAppState.instance.selectedUnit,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: AqariColors.primaryContainer
                                  .withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('Townhouse • Sale', 'تاون هاوس • للبيع'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onPrimary,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'Modern Lakeview Townhouse',
                            'تاون هاوس حديث مطل على البحيرة',
                          ),
                          style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.primary,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 14, color: AqariColors.secondary),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                tr(
                                  'Swan Lake, New Cairo',
                                  'سوان ليك، القاهرة الجديدة',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                    color: AqariColors.onSurfaceVariant),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '16,500,000',
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primary,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tr('EGP', 'ج.م'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.secondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr(
                                  '340 m² • 4 Beds • Lake',
                                  '340 م² • 4 غرف • بحيرة',
                                ),
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSurface, fontSize: 9),
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  tr('Details', 'التفاصيل'),
                                  style: AqariTypography.labelSm
                                      .copyWith(color: AqariColors.secondary),
                                ),
                                const Icon(Icons.arrow_outward,
                                    size: 13, color: AqariColors.secondary),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Inquiry Form Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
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
                        tr('Inquiry Details', 'تفاصيل الاستفسار'),
                        style: AqariTypography.labelLg
                            .copyWith(color: AqariColors.primary),
                      ),
                      Text(
                        tr('Step 1 of 2', 'الخطوة 1 من 2'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr('Select inquiry subject', 'اختر موضوع الاستفسار'),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 3.1,
                    children: List.generate(_subjects.length, (i) {
                      final active = _selectedSubject == i;
                      final item = _subjects[i];
                      return InkWell(
                        onTap: () => setState(() => _selectedSubject = i),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: active
                                ? AqariColors.primaryContainer
                                : AqariColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                item.icon,
                                size: 16,
                                color: active
                                    ? AqariColors.secondaryFixed
                                    : AqariColors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  item.label,
                                  style: AqariTypography.labelMd.copyWith(
                                    color: active
                                        ? AqariColors.onPrimary
                                        : AqariColors.onSurface,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),

                  // Message Box
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Your Message', 'رسالتك'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary),
                      ),
                      Text(
                        '${_msgController.text.length} / 500',
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _msgController,
                    maxLines: 3,
                    maxLength: 500,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: tr(
                        'Write your question or inquiry regarding property specifications, payment plans, or site visits...',
                        'اكتب سؤالك أو استفسارك حول مواصفات العقار أو خطط السداد أو مواعيد المعاينة...',
                      ),
                      hintStyle: AqariTypography.bodySm
                          .copyWith(color: AqariColors.outline),
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Contact Info Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Your Contact Details', 'بيانات التواصل الخاصة بك'),
                        style: AqariTypography.labelLg
                            .copyWith(color: AqariColors.primary),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.verified_user,
                              size: 15, color: AqariColors.emeraldText),
                          const SizedBox(width: 4),
                          Text(
                            tr('Verified Client', 'عميل موثق'),
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.emeraldText),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _fieldLabel(tr('FULL NAME', 'الاسم الكامل')),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person_outline,
                          size: 18, color: AqariColors.outline),
                      suffixIcon: const Icon(Icons.check_circle,
                          size: 18, color: AqariColors.emeraldText),
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _fieldLabel(tr('PHONE NUMBER', 'رقم الهاتف')),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      errorText: AqariNumericValidator.validatePhoneText(
                        _phoneController.text,
                        required: false,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 12, right: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🇪🇬', style: TextStyle(fontSize: 15)),
                            const SizedBox(width: 4),
                            Text(
                              '+20',
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      suffixIcon: AqariNumericValidator.validatePhoneText(
                                _phoneController.text,
                                required: false,
                              ) !=
                              null
                          ? const Icon(Icons.error_outline,
                              size: 18, color: AqariColors.error)
                          : const Icon(Icons.check_circle,
                              size: 18, color: AqariColors.emeraldText),
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: AqariNumericValidator.validatePhoneText(
                                  _phoneController.text,
                                  required: false,
                                ) !=
                                null
                            ? const BorderSide(
                                color: AqariColors.error,
                                width: 1.5,
                              )
                            : BorderSide.none,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _fieldLabel(
                    tr(
                      'EMAIL ADDRESS (optional)',
                      'البريد الإلكتروني (اختياري)',
                    ),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'karim.elsayed@example.com',
                      hintStyle: AqariTypography.bodySm
                          .copyWith(color: AqariColors.outline),
                      prefixIcon: const Icon(Icons.mail_outline,
                          size: 18, color: AqariColors.outline),
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Confidentiality Notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AqariColors.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.support_agent,
                            size: 17, color: AqariColors.secondary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          tr(
                            'Your inquiry will be shared directly with the dedicated AQARI luxury consultant handling Swan Lake properties.',
                            'ستتم مشاركة استفسارك مباشرة مع مستشار عقاري الفاخر المختص بعقارات سوان ليك.',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurface),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 18),
                  Row(
                    children: [
                      const Icon(Icons.lock_outline,
                          size: 14, color: AqariColors.secondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          tr(
                            'No commitments required • Handled with absolute confidentiality',
                            'بدون أي التزامات • تُعامل بياناتك بسرية تامة',
                          ),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _submitted
                      ? AqariColors.emeraldText
                      : AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _submitting
                    ? null
                    : () async {
                        final phoneErr = AqariNumericValidator.validatePhoneText(
                          _phoneController.text,
                          required: false,
                        );
                        if (phoneErr != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AqariColors.error,
                              content: Text(phoneErr),
                            ),
                          );
                          return;
                        }
                        final unit = AqariAppState.instance.selectedUnit;
                        final subj = _subjects[_selectedSubject].label;
                        final msg = _msgController.text.trim();
                        setState(() => _submitting = true);
                        await AqariSupabaseService.instance.submitViewingRequest(
                          unit: unit,
                          preferredDate: '2026-12-20',
                          preferredSlot: subj,
                          notes: msg.isNotEmpty
                              ? msg
                              : 'Direct Inquiry from ${_nameController.text.trim()}',
                        );
                        if (!context.mounted) return;
                        setState(() {
                          _submitting = false;
                          _submitted = true;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              tr(
                                'Inquiry sent for ${unit.title}.',
                                'تم إرسال الاستفسار بنجاح بخصوص ${unit.titleAr}.',
                              ),
                            ),
                          ),
                        );
                      },
                icon: Icon(_submitted ? Icons.check_circle : Icons.send,
                    size: 19),
                label: Text(
                  _submitting
                      ? tr('Sending Inquiry...', 'جاري الإرسال...')
                      : (_submitted
                          ? tr('Inquiry Sent Successfully', 'تم إرسال الاستفسار بنجاح')
                          : tr('Submit Inquiry', 'إرسال الاستفسار')),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainerLow,
                  foregroundColor: AqariColors.onSurfaceVariant,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.maybePop(context),
                child: Text(tr('Cancel and Return', 'إلغاء والعودة')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: AqariTypography.labelSm.copyWith(
        color: AqariColors.onSurfaceVariant,
        letterSpacing: 0.7,
      ),
    );
  }
}

class _SubjectItem {
  final String label;
  final IconData icon;

  const _SubjectItem(this.label, this.icon);
}
