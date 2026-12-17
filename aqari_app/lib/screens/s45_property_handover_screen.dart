import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PropertyHandoverScreen extends StatefulWidget {
  const PropertyHandoverScreen({super.key});

  @override
  State<PropertyHandoverScreen> createState() => _PropertyHandoverScreenState();
}

class _PropertyHandoverScreenState extends State<PropertyHandoverScreen> {
  final Set<int> _checkedItems = {0, 1, 2, 3, 4};

  bool get _adminConfirmed =>
      AqariAppState.instance.selectedPurchaseRequest.status.toLowerCase() ==
          'completed' ||
      AqariAppState.instance.selectedPurchaseRequest.status.toLowerCase() ==
          'handed_over';

  List<String> get _checklist => [
    tr('Master & Smart Access Keys (4 Sets)', 'مفاتيح رئيسية وذكية (4 أطقم)'),
    tr('Snagging Clearance Certificate', 'شهادة خلو من ملاحظات التسليم'),
    tr('Utility Meters & Smart Cards', 'عدادات المرافق والبطاقات الذكية'),
    tr('Warranty & Appliances Dossier', 'ملف الضمان والأجهزة'),
    tr('Notarized Handover Protocol Signed', 'بروتوكول التسليم الموثق والموقع'),
  ];

  void _openIssueSheet() {
    int selectedIssue = 0;
    final issues = [
      tr('Finishing or Snagging Defect', 'عيب في التشطيب أو المعاينة'),
      tr('Missing Keys / Smart Cards', 'نقص مفاتيح أو بطاقات ذكية'),
      tr('Utility Meter Discrepancy', 'اختلاف في عدادات المرافق'),
      tr('Other Handover Delay', 'تأخير آخر في التسليم'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AqariColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Report a Handover Issue', 'الإبلاغ عن مشكلة في التسليم'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.primary),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(issues.length, (i) {
                    return RadioListTile<int>(
                      value: i,
                      groupValue: selectedIssue,
                      activeColor: AqariColors.primaryContainer,
                      contentPadding: EdgeInsets.zero,
                      title: Text(issues[i], style: AqariTypography.bodyMd),
                      onChanged: (v) =>
                          setModalState(() => selectedIssue = v ?? 0),
                    );
                  }),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.error,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              tr(
                                'Issue logged: ${issues[selectedIssue]}.',
                                'تم تسجيل المشكلة: ${issues[selectedIssue]}.',
                              ),
                            ),
                          ),
                        );
                      },
                      child: Text(
                        tr(
                          'Submit Snagging / Issue Ticket',
                          'إرسال بلاغ ملاحظات التسليم',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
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
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.primary),
          onPressed: () => Navigator.maybePop(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('AQARI LUXURY', 'عقاري الفاخرة'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 1.5,
                fontSize: 9,
              ),
            ),
            Text(
              tr('Reservation Summary', 'ملخص الحجز والتسليم'),
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.primary, fontSize: 16),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AqariColors.emeraldBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock, size: 11, color: AqariColors.emeraldText),
                const SizedBox(width: 4),
                Text(
                  tr('SECURE', 'آمن'),
                  style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.emeraldText, fontSize: 9),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14, left: 8),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stage 5 Pill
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
                    'STAGE 5 OF 5 • FINAL HANDOVER',
                    'المرحلة 5 من 5 • التسليم النهائي',
                  ),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Property Summary Card
            Container(
              padding: const EdgeInsets.all(14),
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
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AqariPropertyImage(
                      unit: AqariAppState.instance.selectedUnit,
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '#PR-89241',
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.outline),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AqariColors.emeraldBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('Ready Unit', 'وحدة جاهزة'),
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.emeraldText,
                                    fontSize: 9),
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
                          style: AqariTypography.labelLg
                              .copyWith(color: AqariColors.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr(
                            '340 m² • 4 Beds • 4 Baths',
                            '340 م² • 4 غرف • 4 حمامات',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '16,500,000 ${tr('EGP', 'ج.م')}',
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Handover Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _adminConfirmed
                    ? AqariColors.emeraldBg
                    : AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: (_adminConfirmed
                              ? AqariColors.emeraldText
                              : AqariColors.secondaryFixed)
                          .withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _adminConfirmed ? Icons.verified : Icons.key_rounded,
                      color: _adminConfirmed
                          ? AqariColors.emeraldText
                          : AqariColors.secondaryFixed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _adminConfirmed
                                  ? tr(
                                      'Handover Completed',
                                      'تم التسليم بنجاح',
                                    )
                                  : tr(
                                      'Handover Scheduled',
                                      'تم تحديد موعد التسليم',
                                    ),
                              style: AqariTypography.headlineSm.copyWith(
                                color: _adminConfirmed
                                    ? AqariColors.emeraldText
                                    : AqariColors.onPrimary,
                                fontSize: 16,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (_adminConfirmed
                                        ? AqariColors.emeraldText
                                        : AqariColors.secondaryFixed)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _adminConfirmed
                                    ? tr('Settled', 'تمت التسوية')
                                    : tr('On Track', 'في الموعد'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: _adminConfirmed
                                      ? AqariColors.emeraldText
                                      : AqariColors.secondaryFixed,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tr(
                            'Last update: Oct 29, 2024 • 10:30 AM',
                            'آخر تحديث: 29 أكتوبر 2024 • 10:30 صباحاً',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: _adminConfirmed
                                ? AqariColors.emeraldText
                                : AqariColors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Handover Logistics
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
                  Text(
                    tr('Handover Logistics', 'تفاصيل ولوجستيات التسليم'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.primary, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  _logisticsRow(
                    Icons.event_available,
                    tr(
                      'Oct 30, 2024 • 02:00 PM',
                      '30 أكتوبر 2024 • 02:00 مساءً',
                    ),
                    tr('Appointment Confirmed', 'الموعد مؤكد'),
                  ),
                  const Divider(height: 20),
                  _logisticsRow(
                    Icons.location_on_outlined,
                    tr(
                      'Villa Unit 42-B, Zone Jasmine',
                      'وحدة فيلا 42-ب، منطقة الياسمين',
                    ),
                    tr(
                      'Swan Lake Residences Site Office',
                      'مكتب موقع سوان ليك ريزيدنسز',
                    ),
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: AqariColors.surfaceContainerHigh,
                        backgroundImage: AssetImage('assets/images/logo.png'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('Eng. Karim El-Sayed', 'م. كريم السيد'),
                              style: AqariTypography.labelLg
                                  .copyWith(color: AqariColors.primary),
                            ),
                            Text(
                              tr(
                                'Assigned Handover Inspector',
                                'مهندس الفحص والتسليم المعيّن',
                              ),
                              style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              tr(
                                'Calling Eng. Karim El-Sayed...',
                                'جاري الاتصال بالمهندس كريم السيد...',
                              ),
                            ),
                          ),
                        ),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AqariColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.call,
                              size: 16, color: AqariColors.secondaryFixed),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  Text(
                    tr(
                      'Inspection & Deliverables Checklist',
                      'قائمة الفحص والمستلمات',
                    ),
                    style: AqariTypography.labelLg
                        .copyWith(color: AqariColors.primary),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(_checklist.length, (i) {
                      final done = _checkedItems.contains(i);
                      return FilterChip(
                        selected: done,
                        label: Text(
                          _checklist[i],
                          style: AqariTypography.bodySm.copyWith(
                            color: done
                                ? AqariColors.onPrimary
                                : AqariColors.onSurface,
                            fontSize: 11,
                          ),
                        ),
                        selectedColor: AqariColors.primaryContainer,
                        backgroundColor: AqariColors.surfaceContainerLow,
                        checkmarkColor: AqariColors.secondaryFixed,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _checkedItems.add(i);
                            } else {
                              _checkedItems.remove(i);
                            }
                          });
                        },
                      );
                    }),
                  ),
                  const Divider(height: 22),
                  Text(
                    tr('Handover Protocol Notes', 'ملاحظات بروتوكول التسليم'),
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.primary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Bring original National ID or Passport alongside notarized sales contract copy for biometric key activation.',
                      'يرجى إحضار أصل بطاقة الرقم القومي أو جواز السفر مع نسخة عقد البيع الموثقة لتفعيل المفاتيح الذكية.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Admin-Only Handover Confirmation Status (Buyer/Seller/Investor cannot self-confirm)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _adminConfirmed
                            ? Icons.verified
                            : Icons.admin_panel_settings_outlined,
                        color: _adminConfirmed
                            ? AqariColors.emeraldText
                            : AqariColors.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tr(
                            'Admin Handover Verification',
                            'تأكيد استلام العقار (بواسطة الإدارة)',
                          ),
                          style: AqariTypography.headlineSm
                              .copyWith(color: AqariColors.primary, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _adminConfirmed
                        ? tr(
                            'Property handover has been verified and confirmed by an authorized AQARI Administrator.',
                            'تم فحص وتأكيد استلام العقار رسمياً من قبل مسؤول منصة عقاري.',
                          )
                        : tr(
                            'Property receipt and handover confirmation can ONLY be completed by AQARI Admin after inspecting signed handover records. Buyers, owners, and investors cannot self-confirm receipt.',
                            'تأكيد استلام العقار أو وصول المبالغ يتم حصرياً بواسطة الإدارة (الأدمن) فقط. لا يمكن للمشتري أو المالك أو المستثمر تأكيد الاستلام بنفسه.',
                          ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _adminConfirmed
                          ? AqariColors.emeraldBg
                          : AqariColors.secondaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _adminConfirmed
                              ? Icons.check_circle
                              : Icons.hourglass_top_rounded,
                          size: 18,
                          color: _adminConfirmed
                              ? AqariColors.emeraldText
                              : AqariColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _adminConfirmed
                                ? tr(
                                    'Confirmed by AQARI Admin',
                                    'تم التأكيد بواسطة الأدمن',
                                  )
                                : tr(
                                    'Awaiting AQARI Admin Confirmation',
                                    'في انتظار تأكيد الأدمن للاستلام',
                                  ),
                            style: AqariTypography.labelMd.copyWith(
                              color: _adminConfirmed
                                  ? AqariColors.emeraldText
                                  : AqariColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AqariColors.error,
                        side: BorderSide(
                            color: AqariColors.error.withValues(alpha: 0.45)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _openIssueSheet,
                      icon: const Icon(Icons.report_problem_outlined, size: 17),
                      label: Text(
                        tr(
                          'Report a Handover Issue',
                          'الإبلاغ عن مشكلة في التسليم',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Governance & Support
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
                    tr('Governance Notice', 'تنويه الحوكمة'),
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.primary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'AQARI Escrow protects final developer payout until possession confirmation or 72-hour post-inspection window.',
                      'يحمي حساب ضمان عقاري الدفعة النهائية للمطور حتى تأكيد الاستلام أو انقضاء مهلة 72 ساعة بعد المعاينة.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Need Assistance?', 'هل تحتاج إلى مساعدة؟'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.helpSupportCenter),
                        icon: const Icon(Icons.support_agent,
                            size: 16, color: AqariColors.secondary),
                        label: Text(
                          tr('Live Support', 'الدعم المباشر'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.secondary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bottom Links
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AqariColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                          color: AqariColors.outlineVariant
                              .withValues(alpha: 0.6)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.purchaseProgress),
                    child: Text(tr('View Progress', 'عرض التقدم')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AqariColors.primaryContainer,
                      foregroundColor: AqariColors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(context)
                        .pushNamedAndRemoveUntil(AqariRouteNames.home, (r) => false),
                    child: Text(tr('Back to Home', 'العودة إلى الرئيسية')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _logisticsRow(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AqariColors.secondaryContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: AqariColors.secondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AqariTypography.labelLg
                    .copyWith(color: AqariColors.primary),
              ),
              Text(
                subtitle,
                style: AqariTypography.bodySm
                    .copyWith(color: AqariColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
