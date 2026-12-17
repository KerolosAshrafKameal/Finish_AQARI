import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PurchaseProgressScreen extends StatelessWidget {
  const PurchaseProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Purchase Progress', 'تقدم عملية الشراء'),
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.onSurface, fontSize: 17),
            ),
            Text(
              tr('Verified Purchase Timeline', 'مراحل الشراء الموثقة'),
              style: AqariTypography.labelSm
                  .copyWith(color: AqariColors.secondary, fontSize: 10),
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
            // Transaction Tracking Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('TRANSACTION TRACKING', 'متابعة المعاملة'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tr(
                          'Follow every stage of your property purchase.',
                          'تابع كل مرحلة من مراحل شراء عقارك.',
                        ),
                        style: AqariTypography.bodyMd
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Image.asset('assets/images/logo.png', height: 34),
              ],
            ),
            const SizedBox(height: 14),

            // Compact Property Summary Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: AqariPropertyImage(
                          unit: AqariAppState.instance.selectedUnit,
                          width: 74,
                          height: 74,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AqariColors.secondaryFixed,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '#PR-89241',
                                    style: AqariTypography.labelSm
                                        .copyWith(color: AqariColors.primary),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  tr('• Official Resale', '• إعادة بيع رسمية'),
                                  style: AqariTypography.labelSm
                                      .copyWith(color: AqariColors.secondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tr(
                                'Modern Lakeview Townhouse',
                                'تاون هاوس حديث مطل على البحيرة',
                              ),
                              style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.onSurface, fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 14, color: AqariColors.secondary),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    tr(
                                      'Swan Lake, Fifth Settlement, New Cairo',
                                      'سوان ليك، التجمع الخامس، القاهرة الجديدة',
                                    ),
                                    style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.onSurfaceVariant),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('PROPERTY VALUE', 'قيمة العقار'),
                              style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                  fontSize: 9),
                            ),
                            Text(
                              '16,500,000 ${tr('EGP', 'ج.م')}',
                              style: AqariTypography.labelLg.copyWith(
                                color: AqariColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              tr(
                                'TOTAL INCL. COMMISSION',
                                'الإجمالي شامل العمولة',
                              ),
                              style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                  fontSize: 9),
                            ),
                            Text(
                              '16,912,500 ${tr('EGP', 'ج.م')}',
                              style: AqariTypography.labelLg
                                  .copyWith(color: AqariColors.primary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _specTag(Icons.square_foot, tr('340 m²', '340 م²')),
                      const SizedBox(width: 14),
                      _specTag(Icons.bed_outlined, tr('4 Beds', '4 غرف')),
                      const SizedBox(width: 14),
                      _specTag(Icons.water_outlined, tr('Lake View', 'إطلالة بحيرة')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Current Active Status Hero Card
            Container(
              padding: const EdgeInsets.all(18),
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
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AqariColors.secondaryFixed,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tr('ACTIVE STAGE 2 OF 5', 'المرحلة النشطة 2 من 5'),
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.secondaryFixed),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryFixed
                              .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr(
                            'Pending Officer Clearance',
                            'بانتظار اعتماد المسؤول',
                          ),
                          style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondaryFixed, fontSize: 9),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(
                      'Payment Verification Underway',
                      'جاري التحقق من الدفعة',
                    ),
                    style: AqariTypography.headlineMd
                        .copyWith(color: AqariColors.onPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Your transfer notification REF-AQ-16912-89241 has been registered. An authorized AQARI financial officer is currently validating bank statement settlement.',
                      'تم تسجيل إشعار التحويل البنكي الخاص بك. يقوم مسؤول مالي معتمد في عقاري حالياً بمراجعة كشف الحساب والتحقق من التسوية.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onPrimaryContainer,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr(
                          'Last Update: Oct 25, 2024 • 11:20 AM',
                          'آخر تحديث: 25 أكتوبر 2024 • 11:20 صباحاً',
                        ),
                        style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onPrimaryContainer,
                            fontSize: 10),
                      ),
                      Text(
                        tr('Stage 2 / 5', 'المرحلة 2 / 5'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.secondaryFixed),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Milestone Progress Timeline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Milestone Progress', 'تقدم المراحل'),
                  style: AqariTypography.headlineSm
                      .copyWith(color: AqariColors.onSurface),
                ),
                Text(
                  tr('2 Completed Steps', 'خطوتان مكتملتان'),
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.secondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  _stageNode(
                    icon: Icons.check,
                    iconBg: AqariColors.emeraldBg,
                    iconColor: AqariColors.emeraldText,
                    title: tr(
                      'Stage 1: Purchase Request',
                      'المرحلة 1: طلب الشراء',
                    ),
                    badge: tr('Completed', 'مكتمل'),
                    badgeBg: AqariColors.surfaceContainer,
                    badgeColor: AqariColors.onSurfaceVariant,
                    body: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                tr(
                                  'Request Form Submitted',
                                  'تم إرسال نموذج الطلب',
                                ),
                                style: AqariTypography.labelMd
                                    .copyWith(color: AqariColors.onSurface),
                              ),
                              Text(
                                tr(
                                  'Oct 24 • 02:45 PM',
                                  '24 أكتوبر • 02:45 مساءً',
                                ),
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSurfaceVariant,
                                    fontSize: 9),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            tr(
                              'Selected property details, negotiated price, and formal buyer representation confirmed.',
                              'تم تأكيد تفاصيل العقار المختار والسعر المتفق عليه والتمثيل الرسمي للمشتري.',
                            ),
                            style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _stageNode(
                    icon: Icons.payments,
                    iconBg: AqariColors.secondaryFixed,
                    iconColor: AqariColors.primary,
                    title: tr(
                      'Stage 2: Settlement & Escrow Wire',
                      'المرحلة 2: التسوية والتحويل للضمان',
                    ),
                    badge: tr('In Progress', 'قيد التنفيذ'),
                    badgeBg: AqariColors.secondaryFixed,
                    badgeColor: AqariColors.primary,
                    body: Column(
                      children: [
                        _subStep(
                          Icons.check_circle,
                          AqariColors.emeraldText,
                          tr(
                            'Wire Instructions Issued',
                            'إصدار تعليمات التحويل البنكي',
                          ),
                          tr(
                            'Oct 25 • 09:15 AM',
                            '25 أكتوبر • 09:15 صباحاً',
                          ),
                          tr(
                            'Escrow IBAN & verified swift credentials provided.',
                            'تم توفير بيانات حساب الضمان الدولي ورمز البنك الموثق.',
                          ),
                        ),
                        const SizedBox(height: 6),
                        _subStep(
                          Icons.check_circle,
                          AqariColors.emeraldText,
                          tr(
                            'Payment Notification Submitted',
                            'تقديم إشعار الدفع',
                          ),
                          tr(
                            'Oct 25 • 11:20 AM',
                            '25 أكتوبر • 11:20 صباحاً',
                          ),
                          '${tr('Transfer Receipt:', 'إيصال التحويل:')} REF-AQ-16912-89241',
                        ),
                        const SizedBox(height: 6),
                        _subStep(
                          Icons.sync,
                          AqariColors.secondary,
                          tr(
                            'Payment Verified by AQARI Officer',
                            'تحقق مسؤول عقاري من الدفعة',
                          ),
                          tr('UNDERWAY', 'جاري التنفيذ'),
                          tr(
                            'Interbank reconciliation active with Central Treasury.',
                            'المطابقة المصرفية جارية مع الخزانة المركزية.',
                          ),
                          highlight: true,
                        ),
                      ],
                    ),
                  ),
                  _stageNode(
                    icon: Icons.history_edu,
                    iconBg: AqariColors.surfaceContainerHigh,
                    iconColor: AqariColors.onSurfaceVariant,
                    title: tr(
                      'Stage 3: Legal & Contract Execution',
                      'المرحلة 3: الإجراءات القانونية وتنفيذ العقود',
                    ),
                    badge: tr('Upcoming', 'قادمة'),
                    badgeBg: AqariColors.surfaceContainer,
                    badgeColor: AqariColors.outline,
                    body: Text(
                      tr(
                        '• Review & bilingual contract coordination\n• Sale & Purchase Agreements countersigned',
                        '• مراجعة وتنسيق العقود ثنائية اللغة\n• التوقيع المتبادل على عقود البيع والشراء',
                      ),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant),
                    ),
                  ),
                  _stageNode(
                    icon: Icons.account_balance,
                    iconBg: AqariColors.surfaceContainerHigh,
                    iconColor: AqariColors.onSurfaceVariant,
                    title: tr(
                      'Stage 4: Seller Disbursement',
                      'المرحلة 4: صرف مستحقات البائع',
                    ),
                    badge: tr('Upcoming', 'قادمة'),
                    badgeBg: AqariColors.surfaceContainer,
                    badgeColor: AqariColors.outline,
                    body: Text(
                      tr(
                        'Authorized payout of 16,087,500 EGP triggered strictly post-contract verification.',
                        'يتم صرف مبلغ 16,087,500 ج.م المعتمد حصراً بعد توثيق العقود.',
                      ),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant),
                    ),
                  ),
                  _stageNode(
                    icon: Icons.key,
                    iconBg: AqariColors.surfaceContainerHigh,
                    iconColor: AqariColors.onSurfaceVariant,
                    title: tr(
                      'Stage 5: Unit Handover & Keys',
                      'المرحلة 5: استلام الوحدة والمفاتيح',
                    ),
                    badge: tr('Upcoming', 'قادمة'),
                    badgeBg: AqariColors.surfaceContainer,
                    badgeColor: AqariColors.outline,
                    isLast: true,
                    body: Text(
                      tr(
                        '• On-site engineering inspection walkthrough\n• Title deeds handover & official key release',
                        '• جولة فحص هندسي ميداني للوحدة\n• تسليم سندات الملكية والمفاتيح الرسمية',
                      ),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Transaction Audit Log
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
                        tr('Transaction Audit Log', 'سجل تدقيق المعاملة'),
                        style: AqariTypography.labelLg
                            .copyWith(color: AqariColors.onSurface),
                      ),
                      const Icon(Icons.verified_user_outlined,
                          size: 19, color: AqariColors.secondary),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.4,
                    children: [
                      _auditBox(tr('Purchase ID', 'رقم الشراء'), '#PR-89241'),
                      _auditBox(
                        tr('Payment Status', 'حالة الدفع'),
                        tr('Under Review', 'قيد المراجعة'),
                        gold: true,
                      ),
                      _auditBox(
                        tr('Settlement Window', 'مدة التسوية'),
                        tr('1-2 Business Days', '1-2 يوم عمل'),
                      ),
                      _auditBox(
                        tr('Contract Status', 'حالة العقد'),
                        tr('Queued', 'في قائمة الانتظار'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Senior Acquisitions Concierge
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AqariColors.secondaryFixed,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.support_agent,
                            size: 20, color: AqariColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(
                                'Senior Acquisitions Concierge',
                                'مستشار الاستحواذ الأول',
                              ),
                              style: AqariTypography.labelLg
                                  .copyWith(color: AqariColors.onSurface),
                            ),
                            Text(
                              tr(
                                'Assigned Counselor: Tarek Mansour',
                                'المستشار المختص: طارق منصور',
                              ),
                              style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'Have questions about bank clearance timelines, escrow releases, or bilingual contracts? Your dedicated private advisor is available 24/7.',
                      'هل لديك استفسارات حول مدد المقاصة البنكية أو إطلاق الضمان أو العقود ثنائية اللغة؟ مستشارك الخاص متاح على مدار الساعة.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.surfaceContainerLowest,
                        foregroundColor: AqariColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.contractProcess),
                      icon: const Icon(Icons.forum_outlined,
                          size: 17, color: AqariColors.secondary),
                      label: Text(
                        tr(
                          'Contact Transaction Concierge',
                          'التواصل مع مستشار المعاملة',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bottom Actions
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primary,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AqariRouteNames.propertyHandover),
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(
                  tr(
                    'View Property Listing Dossier',
                    'عرض ملف وتسليم العقار',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.home_outlined,
                    size: 18, color: AqariColors.secondary),
                label: Text(
                  tr(
                    'Return to Portfolio Dashboard',
                    'العودة إلى لوحة المحفظة',
                  ),
                  style: AqariTypography.labelMd
                      .copyWith(color: AqariColors.secondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specTag(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AqariColors.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          text,
          style: AqariTypography.labelSm
              .copyWith(color: AqariColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _stageNode({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String badge,
    required Color badgeBg,
    required Color badgeColor,
    required Widget body,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AqariColors.surfaceContainerHighest,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AqariTypography.labelLg
                              .copyWith(color: AqariColors.primary),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge,
                          style: AqariTypography.labelSm
                              .copyWith(color: badgeColor, fontSize: 9),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  body,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _subStep(
    IconData icon,
    Color iconColor,
    String title,
    String trailing,
    String desc, {
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlight
            ? AqariColors.secondaryFixed.withValues(alpha: 0.25)
            : AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.onSurface),
                      ),
                    ),
                    Text(
                      trailing,
                      style: AqariTypography.labelSm.copyWith(
                        color: highlight
                            ? AqariColors.secondary
                            : AqariColors.onSurfaceVariant,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _auditBox(String label, String val, {bool gold = false}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 10),
          ),
          Text(
            val,
            style: AqariTypography.labelMd.copyWith(
              color: gold ? AqariColors.secondary : AqariColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
