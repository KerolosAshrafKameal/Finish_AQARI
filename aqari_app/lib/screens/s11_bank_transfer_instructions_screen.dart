import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_property_image.dart';

class BankTransferInstructionsScreen extends StatefulWidget {
  const BankTransferInstructionsScreen({super.key});

  @override
  State<BankTransferInstructionsScreen> createState() =>
      _BankTransferInstructionsScreenState();
}

class _BankTransferInstructionsScreenState
    extends State<BankTransferInstructionsScreen> {
  String? _copiedLabel;

  void _copyValue(String value, String key, String label) {
    Clipboard.setData(ClipboardData(text: value));
    setState(() => _copiedLabel = key);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AqariColors.primaryContainer,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: AqariColors.secondaryFixed,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(
                    '$label copied to clipboard',
                    'تم نسخ $label إلى الحافظة',
                  ),
                  style: AqariTypography.bodySm.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openConfirmationModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          decoration: const BoxDecoration(
            color: AqariColors.surfaceContainerLowest,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AqariColors.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AqariColors.emeraldBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_outlined,
                    color: AqariColors.emeraldText,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr(
                    'Transfer Notification Submitted',
                    'تم إرسال إشعار التحويل',
                  ),
                  style: AqariTypography.headlineSm.copyWith(
                    color: AqariColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'AQARI Corporate Treasury has logged reference REF-AQ-16912-89241 for Request #PR-89241. Our clearance desk will confirm receipt within 1–2 Egyptian banking business days.',
                    'سجّلت الخزانة المؤسسية لعقاري المرجع 16912-89241 للطلب رقم 89241. سيؤكد مكتب المقاصة لدينا الاستلام خلال 1–2 يوم عمل مصرفي في مصر.',
                  ),
                  style: AqariTypography.bodyMd.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AqariColors.primaryContainer,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.paymentStatus);
                    },
                    child: Text(tr('Done', 'تم')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Bank Transfer Instructions', 'تعليمات التحويل البنكي'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            Text(
              tr('Verified Escrow Desk', 'مكتب الضمان المعتمد'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step 3 of 3 progress header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer.withValues(
                            alpha: 0.65,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('STEP 3 OF 3', 'الخطوة 3 من 3'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSecondaryFixed,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        tr('100% Completed', 'مكتمل بنسبة 100%'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: 1.0,
                      minHeight: 6,
                      backgroundColor: AqariColors.surfaceContainerHigh,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AqariColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Property Reference Card
                  Container(
                    padding: const EdgeInsets.all(14),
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
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AqariPropertyImage(
                            unit: AqariAppState.instance.selectedUnit,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${tr('Ref:', 'المرجع:')} #PR-89241',
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.secondary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AqariColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      tr('Active', 'نشط'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tr(
                                  'Modern Lakeview Townhouse',
                                  'تاون هاوس حديث مطل على البحيرة',
                                ),
                                style: AqariTypography.labelLg.copyWith(
                                  color: AqariColors.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tr(
                                  'Swan Lake, Fifth Settlement, New Cairo',
                                  'سوان ليك، التجمع الخامس، القاهرة الجديدة',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tr(
                                  '340 m² • 4 Beds • Lake View',
                                  '340 م² • 4 غرف نوم • إطلالة على البحيرة',
                                ),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Grand Total Payable Navy Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AqariColors.primaryContainer,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AqariColors.primaryContainer.withValues(
                            alpha: 0.22,
                          ),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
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
                              tr(
                                'GRAND TOTAL PAYABLE',
                                'إجمالي المبلغ المستحق للدفع',
                              ),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondaryFixed,
                                letterSpacing: 1.0,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('Buyer Total', 'إجمالي المشتري'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondaryFixed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '16,912,500',
                              style: AqariTypography.headlineXl.copyWith(
                                color: Colors.white,
                                fontSize: 28,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tr('EGP', 'ج.م'),
                              style: AqariTypography.labelLg.copyWith(
                                color: AqariColors.secondaryFixed,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tr(
                            'Includes property acquisition value (16,500,000 EGP) + 2.50% AQARI buyer brokerage & legal facilitation fee.',
                            'يشمل قيمة شراء العقار (16,500,000 ج.م) + رسوم الوساطة والتسهيل القانوني للمشتري بنسبة 2.50% من عقاري.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Corporate Treasury Wire Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AqariColors.outlineVariant.withValues(
                          alpha: 0.45,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.account_balance,
                                color: AqariColors.secondary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(
                                      'Corporate Treasury Wire',
                                      'تحويل الخزانة المؤسسية',
                                    ),
                                    style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.primary,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    tr(
                                      'Official AQARI Escrow Settlement Account',
                                      'حساب تسوية الضمان الرسمي لعقاري',
                                    ),
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _BankFieldRow(
                          label: tr(
                            'Beneficiary Account Name',
                            'اسم حساب المستفيد',
                          ),
                          value: tr(
                            'AQARI Real Estate Investment & Developments S.A.E.',
                            'شركة عقاري للاستثمار والتطوير العقاري ش.م.م',
                          ),
                          isCopied: _copiedLabel == 'beneficiary',
                          onCopy: () => _copyValue(
                            'AQARI Real Estate Investment & Developments S.A.E.',
                            'beneficiary',
                            tr('Beneficiary Name', 'اسم المستفيد'),
                          ),
                        ),
                        const Divider(height: 18),
                        _BankFieldRow(
                          label: tr('Bank Institution', 'المؤسسة المصرفية'),
                          value: tr(
                            'Commercial International Bank (CIB) - Egypt',
                            'البنك التجاري الدولي - مصر',
                          ),
                          isCopied: _copiedLabel == 'bank',
                          onCopy: () => _copyValue(
                            'Commercial International Bank (CIB) - Egypt',
                            'bank',
                            tr('Bank Name', 'اسم البنك'),
                          ),
                        ),
                        const Divider(height: 18),
                        _BankFieldRow(
                          label: tr(
                            'EGP Account Number',
                            'رقم الحساب بالجنيه المصري',
                          ),
                          value: '1000 4829 3012 900',
                          mono: true,
                          isCopied: _copiedLabel == 'account',
                          onCopy: () => _copyValue(
                            '100048293012900',
                            'account',
                            tr('Account Number', 'رقم الحساب'),
                          ),
                        ),
                        const Divider(height: 18),
                        _BankFieldRow(
                          label: tr(
                            'International IBAN',
                            'رقم الحساب المصرفي الدولي',
                          ),
                          value: 'EG38 0010 0001 0000 4829 3012 900',
                          mono: true,
                          isCopied: _copiedLabel == 'iban',
                          onCopy: () => _copyValue(
                            'EG3800100001000048293012900',
                            'iban',
                            tr('IBAN', 'رقم الحساب الدولي'),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryContainer.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AqariColors.secondary.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tr(
                                        'MANDATORY TRANSFER REFERENCE',
                                        'مرجع التحويل الإلزامي',
                                      ),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.secondary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'REF-AQ-16912-89241',
                                      style: AqariTypography.labelLg.copyWith(
                                        color: AqariColors.primary,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _copyValue(
                                  'REF-AQ-16912-89241',
                                  'ref',
                                  tr('Transfer Reference', 'مرجع التحويل'),
                                ),
                                icon: const Icon(Icons.copy, size: 16),
                                label: Text(tr('Copy', 'نسخ')),
                                style: TextButton.styleFrom(
                                  foregroundColor: AqariColors.primaryContainer,
                                  backgroundColor:
                                      AqariColors.surfaceContainerLowest,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Transfer Instructions (Steps 1-4)
                  Text(
                    tr('Transfer Instructions', 'تعليمات التحويل'),
                    style: AqariTypography.headlineSm.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _InstructionStep(
                          step: '1',
                          title: tr(
                            'Initiate Wire from Verified Account',
                            'إجراء التحويل من حساب موثق',
                          ),
                          subtitle: tr(
                            'Execute the transfer from an Egyptian or international bank account held strictly under your verified buyer name.',
                            'نفّذ التحويل من حساب بنكي مصري أو دولي مسجّل باسمك الموثق كمشتري.',
                          ),
                        ),
                        const SizedBox(height: 14),
                        _InstructionStep(
                          step: '2',
                          title: tr(
                            'Include Exact Transfer Reference',
                            'تضمين مرجع التحويل الدقيق',
                          ),
                          subtitle: tr(
                            'Place REF-AQ-16912-89241 inside your bank memo/remittance field so treasury matches funds immediately.',
                            'أدخل المرجع 16912-89241 في خانة ملاحظات التحويل البنكي لتتم مطابقة الأموال فوراً.',
                          ),
                        ),
                        const SizedBox(height: 14),
                        _InstructionStep(
                          step: '3',
                          title: tr(
                            'Retain Signed SWIFT / IPN Receipt',
                            'الاحتفاظ بإيصال التحويل المختوم',
                          ),
                          subtitle: tr(
                            'Keep your stamped bank wire confirmation or InstaPay Corporate transfer slip ready if requested.',
                            'احتفظ بتأكيد التحويل البنكي المختوم أو إيصال التحويل المؤسسي لإبرازه عند الطلب.',
                          ),
                        ),
                        const SizedBox(height: 14),
                        _InstructionStep(
                          step: '4',
                          title: tr(
                            'Notify AQARI Treasury Desk',
                            'إبلاغ مكتب الخزانة في عقاري',
                          ),
                          subtitle: tr(
                            'Tap "I Have Initiated the Transfer" below to trigger automated bank reconciliation.',
                            'اضغط على "لقد قمت بإجراء التحويل" أدناه لبدء المطابقة المصرفية التلقائية.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Verification Timeline + Security Notice
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.schedule,
                          color: AqariColors.secondary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'Verification Timeline',
                                  'الجدول الزمني للتحقق',
                                ),
                                style: AqariTypography.labelLg.copyWith(
                                  color: AqariColors.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tr(
                                  'Domestic CBE/RTGS transfers typically clear within 4–24 business hours. You will receive an encrypted settlement receipt once confirmed.',
                                  'تتم تسوية التحويلات المحلية عادةً خلال 4 إلى 24 ساعة عمل. ستتلقى إيصال تسوية مشفراً فور التأكيد.',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.errorContainer.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AqariColors.error.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          color: AqariColors.error,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'Important Security Notice',
                                  'تنبيه أمني هام',
                                ),
                                style: AqariTypography.labelLg.copyWith(
                                  color: AqariColors.onErrorContainer,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tr(
                                  'AQARI never accepts cash deposits to personal broker accounts. Transfer only to the corporate CIB IBAN displayed above.',
                                  'لا تقبل عقاري أي إيداعات نقدية في حسابات وسطاء شخصية. حوّل فقط إلى حساب البنك التجاري الدولي للشركة الموضح أعلاه.',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Bottom Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              color: AqariColors.surface.withValues(alpha: 0.96),
              boxShadow: [
                BoxShadow(
                  color: AqariColors.primaryContainer.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.primaryContainer,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () async {
                        final pr = AqariAppState.instance.selectedPurchaseRequest;
                        await AqariSupabaseService.instance.submitBankTransfer(
                          requestId: pr.requestId,
                          expectedAmount: pr.buyerTotal,
                          transferRef: 'REF-AQ-${pr.requestId}-EGP',
                        );
                        if (!mounted) return;
                        _openConfirmationModal();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tr(
                              'I Have Initiated the Transfer',
                              'لقد قمت بإجراء التحويل',
                            ),
                            style: AqariTypography.labelLg,
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      tr(
                        'Back to Financial Summary',
                        'العودة إلى الملخص المالي',
                      ),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BankFieldRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;
  final bool isCopied;
  final VoidCallback onCopy;

  const _BankFieldRow({
    required this.label,
    required this.value,
    required this.onCopy,
    this.mono = false,
    this.isCopied = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: AqariTypography.labelLg.copyWith(
                  color: AqariColors.primary,
                  letterSpacing: mono ? 0.4 : 0.0,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onCopy,
          tooltip: tr('Copy $label', 'نسخ $label'),
          icon: Icon(
            isCopied ? Icons.check : Icons.copy_rounded,
            size: 18,
            color: isCopied ? AqariColors.emeraldText : AqariColors.secondary,
          ),
        ),
      ],
    );
  }
}

class _InstructionStep extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;

  const _InstructionStep({
    required this.step,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AqariColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(
            step,
            style: AqariTypography.labelMd.copyWith(
              color: AqariColors.secondaryFixed,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AqariTypography.labelLg.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
