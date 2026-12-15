import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class SellerTransactionsEarningsScreen extends StatefulWidget {
  const SellerTransactionsEarningsScreen({super.key});

  @override
  State<SellerTransactionsEarningsScreen> createState() =>
      _SellerTransactionsEarningsScreenState();
}

class _SellerTransactionsEarningsScreenState
    extends State<SellerTransactionsEarningsScreen> {
  int _tab = 0; // 0: All, 1: In Progress, 2: Completed, 3: On Hold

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
        titleSpacing: 0,
        title: Row(
          children: [
            Text('AQARI',
                style: AqariTypography.headlineSm
                    .copyWith(color: AqariColors.primary)),
            const SizedBox(width: 6),
            Text('|',
                style: AqariTypography.bodyMd
                    .copyWith(color: AqariColors.outlineVariant)),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Seller Earnings', 'أرباح البائع'),
                      style: AqariTypography.labelLg
                          .copyWith(color: AqariColors.onSurface)),
                  Text(
                  tr('Seller Transactions & Earnings', 'معاملات البائع ومستحقاته'),
                      style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant, fontSize: 10)),
                ],
              ),
            ),
          ],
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          tr('SELLER TREASURY & SETTLEMENTS',
                              'خزينة البائع والتسويات'),
                          style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                              letterSpacing: 1.3)),
                      Text(
                          tr('Transactions & Earnings', 'المعاملات والأرباح'),
                          style: AqariTypography.headlineSm
                              .copyWith(color: AqariColors.primary)),
                      Text(
                          tr('Escrow payouts & Egyptian statutory deductions',
                              'صرف مستحقات الضمان والخصومات الضريبية المصرية'),
                          style: AqariTypography.bodySm.copyWith(
                              color: AqariColors.onSurfaceVariant)),
                    ],
                  ),
                ),
                Image.asset('assets/images/logo.png', height: 42),
              ],
            ),
            const SizedBox(height: 14),

            // Financial Overview Navy Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          tr('NET REALIZED EARNINGS',
                              'صافي الأرباح المحققة'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.secondaryFixed)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                            tr('2 Settlements Tracked', 'متابعة تسويتين'),
                            style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.primaryFixed, fontSize: 9)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('29,450,000',
                          style: AqariTypography.headlineXl
                              .copyWith(color: AqariColors.onPrimary)),
                      const SizedBox(width: 5),
                      Text(tr('EGP', 'ج.م'),
                          style: AqariTypography.labelLg
                              .copyWith(color: AqariColors.secondaryFixed)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _kpiTile(
                            tr('Gross Volume (2 Units)',
                                'إجمالي الحجم (وحدتان)'),
                            tr('31,000,000 EGP', '31,000,000 ج.م'),
                            AqariColors.onPrimary),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _kpiTile(
                            tr('Platform Fee (2.50%)', 'رسوم المنصة (2.50%)'),
                            tr('-775,000 EGP', '-775,000 ج.م'),
                            AqariColors.secondaryFixed),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.hourglass_top,
                              size: 15, color: AqariColors.secondaryFixed),
                          const SizedBox(width: 4),
                          Text(
                              tr('1 Active Escrow Hold', 'مبلغ ضمان واحد محجوز'),
                              style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onPrimaryContainer)),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.check_circle,
                              size: 15, color: AqariColors.tertiaryFixed),
                          const SizedBox(width: 4),
                          Text(
                              tr('1 Settled Payout', 'دفعة واحدة مسددة'),
                              style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onPrimaryContainer)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Hold Alert Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.secondaryFixed.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 16,
                    backgroundColor: AqariColors.secondary,
                    child: Icon(Icons.gavel, size: 17, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                  tr('Escrow Disbursement On Hold',
                                      'صرف الضمان معلق مؤقتاً'),
                                  style: AqariTypography.labelLg
                                      .copyWith(color: AqariColors.onSurface)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AqariColors.secondary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                  tr('HOLD #HLD-102', 'تعليق #HLD-102'),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: Colors.white, fontSize: 9)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            'Active transaction #TR-89241 (Cairo Gate Penthouse) requires Real Estate Disposition Tax Clearance (Form 14) from the Egyptian Tax Authority before tripartite release.',
                            'المعاملة #TR-89241 (بنتهاوس كايرو جيت) تتطلب إرفاق مخالصة ضريبة التصرفات العقارية (نموذج 14) من مصلحة الضرائب قبل الصرف.',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Registry Header & Filter Pills
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tr('Transaction Registry', 'سجل المعاملات'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.primary)),
                Text(tr('2 Records', 'سجلان'),
                    style: AqariTypography.labelSm
                        .copyWith(color: AqariColors.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  tr('All (2)', 'الكل (2)'),
                  tr('In Progress (1)', 'قيد التنفيذ (1)'),
                  tr('Completed (1)', 'مكتملة (1)'),
                  tr('On Hold (1)', 'معلقة (1)'),
                ].asMap().entries.map((e) {
                  final active = _tab == e.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(e.value),
                      selected: active,
                      selectedColor: AqariColors.primaryContainer,
                      backgroundColor: AqariColors.surfaceContainerHigh,
                      labelStyle: AqariTypography.labelSm.copyWith(
                        color: active
                            ? AqariColors.onPrimary
                            : AqariColors.onSurfaceVariant,
                      ),
                      onSelected: (_) => setState(() => _tab = e.key),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Record 1
            if (_tab == 0 || _tab == 1 || _tab == 3)
              _txCard(
                ref: '#TR-89241',
                date: tr('Dec 12, 2024', '12 ديسمبر 2024'),
                title: tr(
                  'Cairo Gate Luxury Penthouse P802',
                  'بنتهاوس كايرو جيت الفاخر P802',
                ),
                location: tr('Sheikh Zayed • 285 m²', 'الشيخ زايد • 285 م²'),
                badge: tr('Payout On Hold', 'الصرف معلق'),
                badgeBg: AqariColors.secondaryContainer,
                badgeFg: AqariColors.onSecondaryContainer,
                rows: [
                  (
                    tr('Buyer Profile', 'المشتري'),
                    tr('Eng. Karim E. ✓', 'م. كريم ع. ✓'),
                  ),
                  (
                    tr('Agreed Sale Price', 'سعر البيع المتفق عليه'),
                    tr('16,800,000 EGP', '16,800,000 ج.م'),
                  ),
                  (
                    tr('AQARI Commission (2.50%)', 'عمولة عقاري (2.50%)'),
                    tr('-420,000 EGP', '-420,000 ج.م'),
                  ),
                  (
                    tr(
                      'Disposition Tax (2.50% Form 14)',
                      'ضريبة التصرفات (2.50% نموذج 14)',
                    ),
                    tr('-420,000 EGP', '-420,000 ج.م'),
                  ),
                ],
                netLabel: tr('Net Seller Receivable', 'صافي مستحقات البائع'),
                netVal: tr('15,960,000 EGP', '15,960,000 ج.م'),
              ),

            // Record 2
            if (_tab == 0 || _tab == 2)
              _txCard(
                ref: '#TR-88992',
                date: tr('Nov 28, 2024', '28 نوفمبر 2024'),
                title: tr('Swan Lake Townhouse V14', 'تاون هاوس سوان ليك V14'),
                location: tr('New Cairo • 220 m²', 'القاهرة الجديدة • 220 م²'),
                badge: tr('Settled', 'تمت التسوية'),
                badgeBg: AqariColors.emeraldBg,
                badgeFg: AqariColors.emeraldText,
                rows: [
                  (
                    tr('Buyer Profile', 'المشتري'),
                    tr('Dr. Youssef M. ✓', 'د. يوسف م. ✓'),
                  ),
                  (
                    tr('Sale Price', 'سعر البيع'),
                    tr('14,200,000 EGP', '14,200,000 ج.م'),
                  ),
                  (
                    tr(
                      'Deductions (Fee + Tax 5.0%)',
                      'الاستقطاعات (العمولة + الضريبة 5.0%)',
                    ),
                    tr('-710,000 EGP', '-710,000 ج.م'),
                  ),
                ],
                netLabel: tr(
                  'Disbursed to CIB Account',
                  'تم التحويل لحساب CIB',
                ),
                netVal: tr('13,490,000 EGP', '13,490,000 ج.م'),
              ),

            // Escrow Verification Audit
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              tr('ESCROW VERIFICATION AUDIT',
                                  'مراجعة وتدقيق الضمان'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.secondary)),
                          Text(
                              tr('Pending Release #TR-89241',
                                  'بانتظار الصرف #TR-89241'),
                              style: AqariTypography.headlineSm
                                  .copyWith(color: AqariColors.primary)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AqariColors.errorContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(tr('Ineligible', 'غير مستوفي'),
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.onErrorContainer)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _auditTile(
                    Icons.check_circle,
                    AqariColors.emeraldText,
                    tr(
                      'Buyer Tripartite Escrow Deposit Verified',
                      'تم تأكيد إيداع المشتري في حساب الضمان',
                    ),
                    tr(
                      '17,220,000 EGP confirmed by Closing Officer Tarek M.',
                      '17,220,000 ج.م مؤكدة من مسؤول الإغلاق طارق م.',
                    ),
                  ),
                  _auditTile(
                    Icons.check_circle,
                    AqariColors.emeraldText,
                    tr(
                      'Bilingual Sales Agreement Notarized',
                      'توثيق عقد البيع ثنائي اللغة',
                    ),
                    tr(
                      'Dual digital certificate signoffs recorded (Dec 15)',
                      'تم تسجيل توقيع الطرفين رقمياً (15 ديسمبر)',
                    ),
                  ),
                  _auditTile(
                    Icons.cancel,
                    AqariColors.error,
                    tr(
                      'Statutory Real Estate Tax Hold (2.50%)',
                      'حجز ضريبة التصرفات العقارية (2.50%)',
                    ),
                    tr(
                      'Action required: Upload Form 14 receipt or sign withhold consent.',
                      'إجراء مطلوب: ارفع إيصال نموذج 14 أو اعتمد الاستقطاع الضريبي.',
                    ),
                    errorBg: true,
                  ),
                  _auditTile(
                    Icons.schedule,
                    AqariColors.secondary,
                    tr(
                      'Property Walkthrough Handover Protocol',
                      'بروتوكول معاينة التسليم الميداني',
                    ),
                    tr(
                      'Scheduled with AQARI Field Engineer on Dec 18, 2024',
                      'مجدول مع مهندس عقاري يوم 18 ديسمبر 2024',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 10-Stage Settlement Track
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tr('10-Stage Settlement Track', 'مسار التسوية من 10 مراحل'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.primary)),
                Text(tr('Stage 7 of 10', 'المرحلة 7 من 10'),
                    style: AqariTypography.labelSm
                        .copyWith(color: AqariColors.secondary)),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _StageRow(
                    tr('1. Purchase Request Created', '1. إنشاء طلب الشراء'),
                    tr('Dec 12', '12 ديسمبر'),
                    true,
                  ),
                  _StageRow(
                    tr('2. Buyer Payment Initiated', '2. بدء دفع المشتري'),
                    tr('Dec 13', '13 ديسمبر'),
                    true,
                  ),
                  _StageRow(
                    tr('3. Bank Receipt Verified', '3. تأكيد الإيصال البنكي'),
                    tr('Dec 14', '14 ديسمبر'),
                    true,
                  ),
                  _StageRow(
                    tr('4. Contract Legal Review', '4. المراجعة القانونية للعقد'),
                    tr('Dec 15', '15 ديسمبر'),
                    true,
                  ),
                  _StageRow(
                    tr('5 & 6. Dual Contract Execution', '5 و 6. توقيع الطرفين للعقد'),
                    tr('Dec 15', '15 ديسمبر'),
                    true,
                  ),
                  _StageRow(
                    tr('7. Operational Tax Clearance', '7. المخالصة الضريبية'),
                    tr('Hold Applied', 'تعليق مؤقت'),
                    false,
                    current: true,
                  ),
                  _StageRow(
                    tr('8. Property Walkthrough', '8. معاينة التسليم'),
                    tr('Dec 18', '18 ديسمبر'),
                    false,
                  ),
                  _StageRow(
                    tr('9 & 10. Escrow Payout & Closure', '9 و 10. صرف المستحقات والإغلاق'),
                    tr('Pending', 'معلق'),
                    false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Primary Action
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
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr(
                          'Opening Form 14 Tax Clearance Uploader...',
                          'جاري فتح نافذة رفع مخالصة نموذج 14...',
                        ),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.upload_file, size: 19),
                label: Text(
                  tr(
                    'Upload Tax Clearance (Form 14)',
                    'رفع المخالصة الضريبية (نموذج 14)',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.helpSupportCenter),
                      icon: const Icon(Icons.support_agent, size: 17),
                      label: Text(tr('Contact Escrow', 'تواصل مع الضمان')),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AqariColors.error,
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.helpSupportCenter),
                      icon: const Icon(Icons.report_problem, size: 17),
                      label: Text(tr('Dispute Inquiry', 'تقديم اعتراض')),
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

  Widget _kpiTile(String label, String val, Color valColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onPrimaryContainer, fontSize: 10)),
          const SizedBox(height: 3),
          Text(val, style: AqariTypography.labelLg.copyWith(color: valColor)),
        ],
      ),
    );
  }

  Widget _txCard({
    required String ref,
    required String date,
    required String title,
    required String location,
    required String badge,
    required Color badgeBg,
    required Color badgeFg,
    required List<(String, String)> rows,
    required String netLabel,
    required String netVal,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
              Text('$ref • $date',
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.primary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(badge,
                    style: AqariTypography.labelSm
                        .copyWith(color: badgeFg, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(title,
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.primary, fontSize: 16)),
          Text(location,
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                ...rows.map((r) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(r.$1,
                              style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant)),
                          Text(
                            r.$2,
                            style: AqariTypography.labelMd.copyWith(
                              color: r.$2.startsWith('-')
                                  ? AqariColors.error
                                  : AqariColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    )),
                const Divider(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(netLabel,
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary)),
                    Text(netVal,
                        style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.primary, fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _auditTile(IconData icon, Color color, String title, String sub,
      {bool errorBg = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: errorBg
            ? AqariColors.errorContainer.withValues(alpha: 0.45)
            : AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AqariTypography.labelSm.copyWith(
                        color:
                            errorBg ? AqariColors.error : AqariColors.onSurface)),
                Text(sub,
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  final String title;
  final String status;
  final bool done;
  final bool current;

  const _StageRow(this.title, this.status, this.done, {this.current = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: done
                ? AqariColors.primaryContainer
                : current
                    ? AqariColors.secondary
                    : AqariColors.surfaceContainerHigh,
            child: Icon(
              done
                  ? Icons.check
                  : current
                      ? Icons.priority_high
                      : Icons.lock_outline,
              size: 13,
              color: done || current
                  ? Colors.white
                  : AqariColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: AqariTypography.labelMd.copyWith(
                color: current ? AqariColors.secondary : AqariColors.onSurface,
              ),
            ),
          ),
          Text(
            status,
            style: AqariTypography.labelSm.copyWith(
              color: current
                  ? AqariColors.error
                  : AqariColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
