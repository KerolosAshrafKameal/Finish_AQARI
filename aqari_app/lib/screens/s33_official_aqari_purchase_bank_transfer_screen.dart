import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class OfficialAqariPurchaseBankTransferScreen extends StatefulWidget {
  const OfficialAqariPurchaseBankTransferScreen({super.key});

  @override
  State<OfficialAqariPurchaseBankTransferScreen> createState() =>
      _OfficialAqariPurchaseBankTransferScreenState();
}

class _OfficialAqariPurchaseBankTransferScreenState
    extends State<OfficialAqariPurchaseBankTransferScreen> {
  bool _termsAccepted = false;

  void _copy(String value, String message) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AqariColors.primary,
          behavior: SnackBarBehavior.floating,
          content: Text(
            message,
            style: AqariTypography.bodySm.copyWith(color: Colors.white),
          ),
        ),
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
          icon: const Icon(Icons.arrow_back, size: 22),
          color: AqariColors.onSurface,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  tr('AQARI', 'عقاري'),
                  style: AqariTypography.headlineSm.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr('EXECUTIVE', 'تنفيذي'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.onSecondaryFixed,
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              tr(
                'Official AQARI Purchase & Bank Transfer',
                'الشراء الرسمي والتحويل البنكي عبر عقاري',
              ),
              style: AqariTypography.labelMd.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AqariProfileAvatar(radius: 15),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/logo.png',
                width: 44,
                height: 44,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AqariColors.secondaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tr(
                  '✓ OFFICIAL ESCROW TRANSACTION • 256-BIT ENCRYPTED',
                  '✓ معاملة ضمان رسمية • تشفير فائق الأمان',
                ),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onSecondaryFixed,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              tr('Complete Your Purchase', 'أكمل عملية الشراء'),
              style: AqariTypography.headlineLg.copyWith(
                color: AqariColors.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Review your selected property, financial breakdown, and official AQARI company bank transfer instructions.',
                'راجع العقار المختار والتفاصيل المالية وتعليمات التحويل البنكي الرسمية لشركة عقاري.',
              ),
              style: AqariTypography.bodyMd.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Section B: Selected Property Purchase Summary
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr(
                      'PROPERTY YOU ARE PURCHASING',
                      'العقار الذي تقوم بشرائه',
                    ),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  '${tr('REF', 'مرجع')} #AQ-CG-802-SZ',
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      AqariPropertyImage(
                        unit: AqariAppState.instance.selectedUnit,
                        width: double.infinity,
                        height: 185,
                        fit: BoxFit.cover,
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AqariColors.primary.withValues(alpha: 0.8),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest
                                .withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr('✓ Verified Direct Sale', '✓ بيع مباشر موثق'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.primary,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 12,
                        left: 12,
                        right: 12,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr(
                                    'Official Asking Price',
                                    'السعر المطلوب الرسمي',
                                  ),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                                Text(
                                  '16,800,000 ${tr('EGP', 'ج.م')}',
                                  style: AqariTypography.headlineMd.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.tertiaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr(
                                  'Available for Direct Purchase',
                                  'متاح للشراء المباشر',
                                ),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.tertiaryFixed,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'Cairo Gate Luxury Penthouse P802',
                            'بنتهاوس كايرو جيت الفاخر P802',
                          ),
                          style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tr(
                            'Rawda Zayed, Sheikh Zayed, Giza, Egypt',
                            'روضة زايد، الشيخ زايد، الجيزة، مصر',
                          ),
                          style: AqariTypography.bodyMd.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _SpecMini(
                                k: tr('Area', 'المساحة'),
                                v: tr('285 m²', '285 م²'),
                              ),
                              _SpecMini(
                                k: tr('Bedrooms', 'غرف النوم'),
                                v: tr('3 Beds', '3 غرف'),
                              ),
                              _SpecMini(
                                k: tr('Baths', 'الحمامات'),
                                v: tr('4 Baths', '4 حمامات'),
                              ),
                              _SpecMini(
                                k: tr('Level', 'الطابق'),
                                v: tr('5th Flr', 'الخامس'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(
                                'Emaar Misr (Authorized Listing)',
                                'إعمار مصر (طرح معتمد)',
                              ),
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              tr('Penthouse Duplex', 'بنتهاوس دوبلكس'),
                              style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.secondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Section C: Financial Breakdown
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr(
                          'Purchase Financial Breakdown',
                          'التفاصيل المالية للشراء',
                        ),
                        style: AqariTypography.headlineSm.copyWith(
                          color: AqariColors.primary,
                          fontSize: 16,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tr('Standard Tariff', 'التعريفة القياسية'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _BreakdownLine(
                    k: tr('Property Asking Price', 'السعر المطلوب للعقار'),
                    v: '16,800,000 ${tr('EGP', 'ج.م')}',
                  ),
                  _BreakdownLine(
                    k: tr(
                      'AQARI Buyer Commission (1.5%)',
                      'عمولة المشتري من عقاري (1.5%)',
                    ),
                    v: '252,000 ${tr('EGP', 'ج.م')}',
                  ),
                  _BreakdownLine(
                    k: tr(
                      'Official Notary & Registration Fee',
                      'رسوم التوثيق والتسجيل الرسمية',
                    ),
                    v: '48,000 ${tr('EGP', 'ج.م')}',
                  ),
                  _BreakdownLine(
                    k: tr(
                      'Bank Escrow Administrative Fee',
                      'الرسوم الإدارية لحساب الضمان البنكي',
                    ),
                    v: tr('Included (Free)', 'مشمولة (مجاناً)'),
                    vColor: AqariColors.emeraldText,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(
                                'TOTAL AMOUNT TO TRANSFER',
                                'إجمالي المبلغ المطلوب تحويله',
                              ),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.primaryFixed,
                              ),
                            ),
                            Text(
                              '17,100,000 ${tr('EGP', 'ج.م')}',
                              style: AqariTypography.headlineSm.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tr(
                            'Final amount in Egyptian Pounds to deposit into official AQARI escrow account.',
                            'المبلغ النهائي بالجنيه المصري للإيداع في حساب الضمان الرسمي لعقاري.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.primaryFixedDim,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Section D: Official AQARI Company Bank Account
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'Official AQARI Company Bank Account',
                      'الحساب البنكي الرسمي لشركة عقاري',
                    ),
                    style: AqariTypography.headlineSm.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  Text(
                    tr(
                      'Verified Commercial Escrow Depository',
                      'جهة إيداع الضمان التجاري المعتمدة',
                    ),
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _CopyBankTile(
                    label: tr('BANK NAME', 'اسم البنك'),
                    value: tr(
                      'Commercial International Bank (CIB) Egypt',
                      'البنك التجاري الدولي - مصر',
                    ),
                    onCopy: null,
                  ),
                  const SizedBox(height: 8),
                  _CopyBankTile(
                    label: tr(
                      'OFFICIAL CORPORATE BENEFICIARY',
                      'المستفيد المؤسسي الرسمي',
                    ),
                    value: tr(
                      'AQARI Real Estate Platform SAE',
                      'منصة عقاري العقارية ش.م.م',
                    ),
                    sub: tr(
                      'AQARI Real Estate Development SAE',
                      'شركة عقاري للتطوير العقاري ش.م.م',
                    ),
                    onCopy: null,
                  ),
                  const SizedBox(height: 8),
                  _CopyBankTile(
                    label: tr('ACCOUNT NUMBER', 'رقم الحساب'),
                    value: '1000 4829 3920 184',
                    onCopy: () => _copy(
                      '100048293920184',
                      tr('Account Number copied', 'تم نسخ رقم الحساب'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _CopyBankTile(
                    label: tr(
                      'IBAN (INTERNATIONAL WIRE)',
                      'رقم الحساب الدولي للتحويل',
                    ),
                    value: 'EG38 0010 0048 2939 2018 4010 0',
                    onCopy: () => _copy(
                      'EG38001000482939201840100',
                      tr('IBAN copied', 'تم نسخ رقم الحساب الدولي'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _CopyBankTile(
                    label: tr('SWIFT / BIC CODE', 'رمز السويفت البنكي'),
                    value: 'CIBEEGXX',
                    onCopy: () => _copy(
                      'CIBEEGXX',
                      tr('SWIFT Code copied', 'تم نسخ رمز السويفت'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _CopyBankTile(
                          label: tr('BRANCH', 'الفرع'),
                          value: tr(
                            'Smart Village & West Cairo Corporate',
                            'القرية الذكية وغرب القاهرة للشركات',
                          ),
                          onCopy: null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CopyBankTile(
                          label: tr('CURRENCY', 'العملة'),
                          value: tr(
                            'EGP (Egyptian Pound)',
                            'ج.م (جنيه مصري)',
                          ),
                          onCopy: null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Section E: Step-by-Step Guide
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'Wire Transfer Step-by-Step Guide',
                      'دليل التحويل البنكي خطوة بخطوة',
                    ),
                    style: AqariTypography.headlineSm,
                  ),
                  const SizedBox(height: 12),
                  _WireStep(
                    num: '1',
                    title: tr(
                      'Review Property & Total',
                      'مراجعة العقار والإجمالي',
                    ),
                    desc: tr(
                      'Verify that the property specs and 17,100,000 EGP total match your purchase intent.',
                      'تحقق من تطابق مواصفات العقار وإجمالي 17,100,000 ج.م مع طلب الشراء الخاص بك.',
                    ),
                  ),
                  _WireStep(
                    num: '2',
                    title: tr(
                      'Initiate Wire via Bank',
                      'إجراء التحويل عبر البنك',
                    ),
                    desc: tr(
                      'Open your online banking app or visit your local branch to wire the exact total amount.',
                      'افتح تطبيق البنك الإلكتروني أو تفضل بزيارة أقرب فرع لتحويل المبلغ الإجمالي المحدد.',
                    ),
                  ),
                  _WireStep(
                    num: '3',
                    title: tr(
                      'Use Reference in Transfer Memo',
                      'إدخال المرجع في بيان التحويل',
                    ),
                    desc: tr(
                      'Enter payment memo #AQ-CG-802-SZ to ensure instantaneous auto-matching.',
                      'أدخل مرجع الدفع المحدد في بيان التحويل لضمان المطابقة الفورية.',
                    ),
                  ),
                  _WireStep(
                    num: '4',
                    title: tr(
                      'Tap "I Have Initiated the Transfer"',
                      'اضغط على "لقد قمت بإجراء التحويل"',
                    ),
                    desc: tr(
                      'Return to this screen and confirm your transfer dispatch to lock in property hold status.',
                      'عد إلى هذه الشاشة وأكد إرسال التحويل لتثبيت حالة حجز العقار.',
                    ),
                  ),
                  _WireStep(
                    num: '5',
                    title: tr(
                      'AQARI Verification Audit',
                      'مراجعة وتدقيق عقاري',
                    ),
                    desc: tr(
                      'An authorized AQARI operations officer verifies fund arrival in the official company account.',
                      'يتحقق مسؤول العمليات المعتمد في عقاري من وصول الأموال إلى الحساب الرسمي للشركة.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Terms & Mandatory Checkbox
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ExpansionTile(
                title: Text(
                  tr(
                    'Official Purchase Terms & Conditions',
                    'الشروط والأحكام الرسمية للشراء',
                  ),
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                leading: const Icon(Icons.gavel, color: AqariColors.secondary),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                children: [
                  Text(
                    tr(
                      '1. Buyer commits to #AQ-CG-802-SZ under Egyptian real estate regulatory framework.\n'
                      '2. Payment must be wired exclusively to AQARI CIB corporate escrow account.\n'
                      '3. Payout to seller occurs strictly after notarized execution at Real Estate Publicity Dept.',
                      '1. يلتزم المشتري بالطلب وفق الإطار التنظيمي للعقارات في مصر.\n'
                      '2. يجب تحويل الدفعة حصرياً إلى حساب الضمان المؤسسي لعقاري في البنك التجاري الدولي.\n'
                      '3. يتم صرف المستحقات للبائع حصراً بعد التوثيق الرسمي في الشهر العقاري.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _termsAccepted,
                activeColor: AqariColors.primaryContainer,
                onChanged: (v) => setState(() => _termsAccepted = v ?? false),
                title: Text(
                  tr(
                    'I have reviewed the property details, payment breakdown, bank transfer instructions, and official Terms & Conditions.',
                    'لقد راجعت تفاصيل العقار وتوزيع المدفوعات وتعليمات التحويل البنكي والشروط والأحكام الرسمية.',
                  ),
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _termsAccepted
                    ? () async {
                        final pr = AqariAppState.instance.selectedPurchaseRequest;
                        await AqariSupabaseService.instance.submitBankTransfer(
                          requestId: pr.requestId,
                          expectedAmount: pr.buyerTotal,
                          transferRef: 'REF-AQ-${pr.requestId}-EGP',
                        );
                        if (!context.mounted) return;
                        Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.paymentStatus);
                      }
                    : null,
                icon: const Icon(Icons.send, size: 19),
                label: Text(
                  tr('I Have Initiated the Transfer', 'لقد قمت بإجراء التحويل'),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => _copy(
                '#AQ-CG-802-SZ',
                tr(
                  'Draft order #AQ-CG-802-SZ saved',
                  'تم حفظ مسودة الطلب بنجاح',
                ),
              ),
              icon: const Icon(Icons.bookmark_border, size: 18),
              label: Text(
                tr(
                  'Save Purchase Order Draft & Pay Later',
                  'حفظ مسودة طلب الشراء والدفع لاحقاً',
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AqariColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecMini extends StatelessWidget {
  final String k;
  final String v;
  const _SpecMini({required this.k, required this.v});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          k,
          style: AqariTypography.labelSm.copyWith(
            color: AqariColors.onSurfaceVariant,
          ),
        ),
        Text(
          v,
          style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
        ),
      ],
    );
  }
}

class _BreakdownLine extends StatelessWidget {
  final String k;
  final String v;
  final Color? vColor;
  const _BreakdownLine({required this.k, required this.v, this.vColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              k,
              style: AqariTypography.bodySm.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            v,
            style: AqariTypography.labelMd.copyWith(
              color: vColor ?? AqariColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyBankTile extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final VoidCallback? onCopy;

  const _CopyBankTile({
    required this.label,
    required this.value,
    required this.onCopy,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                    fontSize: 9,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (onCopy != null)
            TextButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.copy, size: 15),
              label: Text(tr('Copy', 'نسخ')),
              style: TextButton.styleFrom(
                backgroundColor: AqariColors.surfaceContainerHigh,
                foregroundColor: AqariColors.primary,
              ),
            ),
        ],
      ),
    );
  }
}

class _WireStep extends StatelessWidget {
  final String num;
  final String title;
  final String desc;
  const _WireStep({
    required this.num,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AqariColors.primaryContainer,
            child: Text(
              num,
              style: AqariTypography.labelSm.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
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
                Text(
                  desc,
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
