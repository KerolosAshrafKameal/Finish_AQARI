import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class PaymentStatusScreen extends StatelessWidget {
  const PaymentStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pr = AqariAppState.instance.selectedPurchaseRequest;
    final submitted = pr.status == 'payment_submitted' || pr.status == 'verified';
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.onSurface,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('AQARI', 'عقاري'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
              ),
            ),
            Text(
              tr('Payment Status', 'حالة الدفع'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.onSurface,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tr('EGP', 'ج.م'),
              style: AqariTypography.labelMd.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AqariProfileAvatar(radius: 15),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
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
                      tr('SETTLEMENT ESCROW', 'تسوية حساب الضمان'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.secondary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      submitted
                          ? tr(
                              'Transfer #${pr.transferRef ?? 'REF-${pr.requestId}'} Logged • Verification Active',
                              'تم تسجيل التحويل #${pr.transferRef ?? 'REF-${pr.requestId}'} • جاري المراجعة',
                            )
                          : tr(
                              'Track your purchase payment.',
                              'تتبّع دفعة الشراء الخاصة بك.',
                            ),
                      style: AqariTypography.bodySm.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 34,
                    height: 34,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Status Hero Banner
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer.withValues(
                            alpha: 0.7,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr(
                            '● PENDING VERIFICATION',
                            '● بانتظار التحقق',
                          ),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                      Text(
                        tr('Step 3 of 4', 'الخطوة 3 من 4'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(
                      'Your transfer notification has been recorded and is currently awaiting verification by an authorized AQARI financial officer.',
                      'تم تسجيل إشعار التحويل الخاص بك وهو قيد المراجعة حالياً من قبل مسؤول مالي معتمد في عقاري.',
                    ),
                    style: AqariTypography.bodyMd.copyWith(
                      color: AqariColors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'ⓘ Bank settlement verification usually takes 1-2 business days depending on interbank clearing hours.',
                      'ⓘ يستغرق التحقق من التسوية البنكية عادةً من يوم إلى يومي عمل حسب ساعات المقاصة المصرفية.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Payment Overview Card
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: AqariColors.primaryContainer,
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
                                  tr(
                                    'PURCHASE REQUEST REFERENCE',
                                    'مرجع طلب الشراء',
                                  ),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.secondaryFixedDim,
                                  ),
                                ),
                                Text(
                                  '#PR-89241',
                                  style: AqariTypography.headlineSm.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                tr('OFFICIAL WIRE', 'تحويل رسمي'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.surfaceDim,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr(
                            'TOTAL PAYABLE AMOUNT',
                            'إجمالي المبلغ المستحق للدفع',
                          ),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondaryFixedDim,
                          ),
                        ),
                        Text(
                          '16,912,500 ${tr('EGP', 'ج.م')}',
                          style: AqariTypography.headlineXl.copyWith(
                            color: Colors.white,
                            fontSize: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('ACQUISITION PROPERTY', 'العقار المستحوذ عليه'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tr(
                            'Modern Lakeview Townhouse',
                            'تاون هاوس حديث مطل على البحيرة',
                          ),
                          style: AqariTypography.headlineSm.copyWith(
                            color: AqariColors.onSurface,
                          ),
                        ),
                        Text(
                          tr(
                            'Swan Lake, Fifth Settlement, New Cairo',
                            'سوان ليك، التجمع الخامس، القاهرة الجديدة',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tr(
                              '340 m² • 4 Beds • Lake View • Ready to Move',
                              '340 م² • 4 غرف • إطلالة بحيرة • جاهز للسكن',
                            ),
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _WireMetaRow(
                          k: tr('Transfer Notification', 'إشعار التحويل'),
                          v: tr(
                            'Oct 25, 2024 • 11:20 AM',
                            '25 أكتوبر 2024 • 11:20 صباحاً',
                          ),
                        ),
                        _WireMetaRow(
                          k: tr('Payment Method', 'طريقة الدفع'),
                          v: tr(
                            'Official Corporate Bank Wire',
                            'تحويل بنكي مؤسسي رسمي',
                          ),
                        ),
                        _WireMetaRow(
                          k: tr('Beneficiary Entity', 'الجهة المستفيدة'),
                          v: tr(
                            'AQARI Real Estate Investment S.A.E.',
                            'شركة عقاري للاستثمار العقاري ش.م.م',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Settlement Lifecycle Grid
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('SETTLEMENT LIFECYCLE', 'دورة حياة التسوية'),
                        style: AqariTypography.labelLg.copyWith(
                          color: AqariColors.onSurface,
                        ),
                      ),
                      Text(
                        tr('System States', 'حالات النظام'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.2,
                    children: [
                      _StateBox(
                        title: tr('Step 1', 'الخطوة 1'),
                        sub: tr('Awaiting Transfer', 'بانتظار التحويل'),
                      ),
                      _StateBox(
                        title: tr('CURRENT', 'الحالي'),
                        sub: tr('Pending Verification', 'بانتظار التحقق'),
                        active: true,
                      ),
                      _StateBox(
                        title: tr('Step 3', 'الخطوة 3'),
                        sub: tr('Payment Received', 'تم استلام الدفعة'),
                      ),
                      _StateBox(
                        title: tr('Discrepancy', 'تعارض'),
                        sub: tr('Payment Issue Flag', 'تنبيه مشكلة دفع'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Payment Audit Trail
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
                    tr('Payment Audit Trail', 'سجل تدقيق المدفوعات'),
                    style: AqariTypography.headlineSm.copyWith(
                      color: AqariColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _AuditStep(
                    title: tr('Purchase Request Created', 'تم إنشاء طلب الشراء'),
                    time: tr('Oct 24 • 02:45 PM', '24 أكتوبر • 02:45 مساءً'),
                    desc: tr(
                      'Purchase terms, sales agency representation, and commission breakdown approved.',
                      'تمت الموافقة على شروط الشراء والتمثيل العقاري وتفاصيل العمولة.',
                    ),
                    done: true,
                  ),
                  _AuditStep(
                    title: tr(
                      'Transfer Notification Recorded',
                      'تم تسجيل إشعار التحويل',
                    ),
                    time: tr('Oct 25 • 11:20 AM', '25 أكتوبر • 11:20 صباحاً'),
                    desc: tr(
                      'Buyer notified AQARI of wire reference REF-AQ-16912-89241.',
                      'أبلغ المشتري عقاري بمرجع التحويل البنكي المسجل.',
                    ),
                    done: true,
                  ),
                  _AuditStep(
                    title: tr('Payment Verification', 'التحقق من الدفع'),
                    time: tr('Under Review', 'قيد المراجعة'),
                    desc: tr(
                      'Under active review by AQARI Treasury & Finance department. Cross-checking interbank MT103 clearance message.',
                      'قيد المراجعة النشطة من قسم الخزانة والمالية في عقاري، مع مطابقة رسالة المقاصة البنكية.',
                    ),
                    active: true,
                  ),
                  _AuditStep(
                    title: tr(
                      'Payment Received & Confirmed',
                      'استلام الدفعة وتأكيدها',
                    ),
                    time: tr('Pending', 'قيد الانتظار'),
                    desc: tr(
                      'Official corporate receipt and finalized contract package will be issued upon clearance.',
                      'سيتم إصدار الإيصال المؤسسي الرسمي وحزمة العقود النهائية فور إتمام المقاصة.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Compliance Notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'OFFICIAL COMPLIANCE PROTOCOL',
                      'بروتوكول الامتثال الرسمي',
                    ),
                    style: AqariTypography.labelLg.copyWith(
                      color: AqariColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'A buyer’s transfer notification does not constitute confirmed receipt of payment. Only an authorized AQARI finance officer can verify funds clearance directly with the Central Bank of Egypt / corporate account records.',
                      'لا يُعد إشعار التحويل الصادر من المشتري تأكيداً لاستلام الدفعة. يمكن لمسؤول مالي معتمد في عقاري فقط التحقق من تسوية الأموال مباشرة عبر سجلات البنك المركزي المصري والحساب المؤسسي.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Financial Concierge Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AqariColors.secondaryFixed.withValues(
                      alpha: 0.4,
                    ),
                    child: const Icon(
                      Icons.support_agent,
                      color: AqariColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Financial Concierge', 'المستشار المالي الخاص'),
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.onSurface,
                          ),
                        ),
                        Text(
                          tr(
                            'Need assistance regarding your wire?',
                            'هل تحتاج إلى مساعدة بشأن التحويل البنكي؟',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.propertyInquiry),
                    child: Text(
                      tr('Inquire', 'استفسار'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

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
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AqariRouteNames.purchaseProgress),
                child: Text(
                  tr('View Purchase Details →', 'عرض تفاصيل الشراء ←'),
                  style: AqariTypography.labelLg,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainerLow,
                  foregroundColor: AqariColors.onSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil(AqariRouteNames.home, (r) => false),
                child: Text(tr('Back to Home', 'العودة إلى الرئيسية')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WireMetaRow extends StatelessWidget {
  final String k;
  final String v;
  const _WireMetaRow({required this.k, required this.v});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            k,
            style: AqariTypography.bodySm.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          Flexible(
            child: Text(
              v,
              style: AqariTypography.labelMd.copyWith(
                color: AqariColors.onSurface,
              ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _StateBox extends StatelessWidget {
  final String title;
  final String sub;
  final bool active;
  const _StateBox({
    required this.title,
    required this.sub,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: active
            ? AqariColors.secondaryContainer.withValues(alpha: 0.65)
            : AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: AqariTypography.labelSm.copyWith(
              color: active
                  ? AqariColors.onSecondaryContainer
                  : AqariColors.onSurfaceVariant,
            ),
          ),
          Text(
            sub,
            style: AqariTypography.labelMd.copyWith(
              color: active
                  ? AqariColors.onSecondaryContainer
                  : AqariColors.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AuditStep extends StatelessWidget {
  final String title;
  final String time;
  final String desc;
  final bool done;
  final bool active;

  const _AuditStep({
    required this.title,
    required this.time,
    required this.desc,
    this.done = false,
    this.active = false,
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
            backgroundColor: done
                ? AqariColors.primaryContainer
                : active
                    ? AqariColors.secondary
                    : AqariColors.surfaceContainerHigh,
            child: Icon(
              done
                  ? Icons.check
                  : active
                      ? Icons.sync
                      : Icons.radio_button_unchecked,
              size: 13,
              color: (done || active)
                  ? Colors.white
                  : AqariColors.onSurfaceVariant,
            ),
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
                        title,
                        style: AqariTypography.labelLg.copyWith(
                          color: active
                              ? AqariColors.secondary
                              : AqariColors.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: AqariTypography.labelSm.copyWith(
                        color: active
                            ? AqariColors.secondary
                            : AqariColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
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
