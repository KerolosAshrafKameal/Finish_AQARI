import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class ViewingRequestDetailsScreen extends StatefulWidget {
  const ViewingRequestDetailsScreen({super.key});

  @override
  State<ViewingRequestDetailsScreen> createState() =>
      _ViewingRequestDetailsScreenState();
}

class _ViewingRequestDetailsScreenState
    extends State<ViewingRequestDetailsScreen> {
  late bool _cancelled =
      AqariAppState.instance.selectedViewing.status == 'declined';

  @override
  void initState() {
    super.initState();
    AqariAppState.instance.addListener(_onStateChanged);
    Future.microtask(() => AqariSupabaseService.instance.loadCatalogAndUserData());
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AqariAppState.instance.removeListener(_onStateChanged);
    super.dispose();
  }

  void _confirmCancel() {
    final viewing = AqariAppState.instance.selectedViewing;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Cancel Viewing Request?', 'إلغاء طلب المعاينة؟')),
        content: Text(
          tr(
            'Are you sure you want to cancel this viewing request (#VR-${viewing.viewingId}) for ${viewing.unitTitle}?',
            'هل أنت متأكد من رغبتك في إلغاء طلب المعاينة (#VR-${viewing.viewingId}) لـ ${viewing.unitTitleAr}؟',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('Keep', 'إبقاء')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AqariColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await AqariSupabaseService.instance
                  .updateViewingStatus(viewing.viewingId, 'declined');
              if (!mounted) return;
              setState(() => _cancelled = true);
              if (ctx.mounted) Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    tr(
                      'Your request #VR-${viewing.viewingId} has been cancelled.',
                      'تم إلغاء طلبك #VR-${viewing.viewingId} بنجاح.',
                    ),
                  ),
                ),
              );
            },
            child: Text(tr('Cancel Request', 'إلغاء الطلب')),
          ),
        ],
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
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.primaryContainer),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          tr('Viewing Request Details', 'تفاصيل طلب المعاينة'),
          style: AqariTypography.headlineSm
              .copyWith(color: AqariColors.primaryContainer, fontSize: 17),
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
            // Status Banner Card
            Container(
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _cancelled
                              ? AqariColors.errorContainer
                              : AqariColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _cancelled ? Icons.cancel : Icons.schedule,
                              size: 15,
                              color: _cancelled
                                  ? AqariColors.error
                                  : AqariColors.secondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _cancelled
                                  ? tr('Cancelled', 'ملغى')
                                  : tr('Pending Confirmation', 'بانتظار التأكيد'),
                              style: AqariTypography.labelMd.copyWith(
                                color: _cancelled
                                    ? AqariColors.error
                                    : AqariColors.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text('#VR-9104',
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline,
                            size: 18, color: AqariColors.secondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tr(
                              'This appointment is currently a submitted request. The appointment is not confirmed until the host or compound representative confirms availability.',
                              'هذا الموعد حالياً قيد المراجعة، ولن يُؤكد إلا بعد موافقة المالك أو ممثل الكمبوند على التوقيت.',
                            ),
                            style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('Submitted:', 'تاريخ التقديم:'),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant)),
                      Text(tr('Oct 24, 2024 • 02:45 PM', '24 أكتوبر 2024 • 02:45 م'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.onSurface)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Property Under Consideration
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    tr('PROPERTY UNDER CONSIDERATION', 'العقار قيد المعاينة'),
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.onSurfaceVariant)),
                const Icon(Icons.verified,
                    size: 18, color: AqariColors.secondary),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AqariPropertyImage(
                          unit: AqariAppState.instance.selectedUnit,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          left: 10,
                          right: 10,
                          bottom: 10,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AqariColors.surfaceContainerLowest
                                      .withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr(
                                    'Swan Lake, Fifth Settlement',
                                    'سوان ليك، التجمع الخامس',
                                  ),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.primaryContainer,
                                      fontSize: 10),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AqariColors.primaryContainer
                                      .withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr('Exclusive', 'حصري'),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onPrimary,
                                      fontSize: 10),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            tr(
                              'Modern Lakeview Townhouse',
                              'تاون هاوس حديث مطل على البحيرة',
                            ),
                            style: AqariTypography.headlineSm
                                .copyWith(color: AqariColors.primaryContainer)),
                        Text(
                            tr(
                              'Swan Lake, Fifth Settlement, New Cairo',
                              'سوان ليك، التجمع الخامس، القاهرة الجديدة',
                            ),
                            style: AqariTypography.bodySm.copyWith(
                                color: AqariColors.onSurfaceVariant)),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tr('ASKING PRICE', 'السعر المطلوب'),
                                    style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                        fontSize: 9)),
                                Text(tr('16,500,000 EGP', '16,500,000 ج.م'),
                                    style: AqariTypography.headlineSm.copyWith(
                                        color: AqariColors.primaryContainer)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 6),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                  tr(
                                    '340 m² • 4 Beds • Lake View',
                                    '340 م² • 4 غرف • إطلالة بحيرة',
                                  ),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurface,
                                      fontSize: 10)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: AqariColors.surfaceContainerLow,
                              foregroundColor: AqariColors.primaryContainer,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.of(
                              context,
                            ).pushNamed(AqariRouteNames.propertyDetails),
                            icon: const Icon(Icons.north_east, size: 16),
                            label: Text(
                                tr('View Full Property Listing', 'عرض تفاصيل العقار الكاملة')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Appointment Details
            Text(tr('Appointment Details', 'تفاصيل الموعد'),
                style: AqariTypography.headlineSm
                    .copyWith(color: AqariColors.primaryContainer)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailBox(
                    Icons.calendar_today,
                    tr('REQUESTED DATE', 'التاريخ المطلوب'),
                    tr('Saturday, October 26, 2024', 'السبت، 26 أكتوبر 2024'),
                    null,
                  ),
                  const SizedBox(height: 8),
                  _detailBox(
                    Icons.schedule,
                    tr('REQUESTED WINDOW', 'الفترة الزمنية'),
                    tr(
                      '01:00 PM – 03:00 PM (Afternoon Window)',
                      '01:00 م – 03:00 م (فترة الظهيرة)',
                    ),
                    tr(
                      'Preferred slot only. Final arrival time will be confirmed by host.',
                      'توقيت مفضل فقط، سيتم تأكيد ساعة الوصول النهائية من المالك.',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 17,
                        backgroundColor: AqariColors.surfaceContainerLow,
                        child: Icon(Icons.person,
                            size: 18, color: AqariColors.primaryContainer),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('GUEST CONTACT', 'بيانات الزائر'),
                              style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                  fontSize: 9)),
                          Text(
                              AqariAppState.instance.currentUserPhone.isNotEmpty
                                  ? '${AqariAppState.instance.displayName} • ${AqariAppState.instance.currentUserPhone}'
                                  : AqariAppState.instance.displayName,
                              style: AqariTypography.labelMd
                                  .copyWith(color: AqariColors.primaryContainer)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer
                          .withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.vpn_key,
                                size: 16, color: AqariColors.secondary),
                            const SizedBox(width: 5),
                            Text(
                                tr('Buyer\'s Clearance Notes',
                                    'ملاحظات تصريح المشتري'),
                                style: AqariTypography.labelMd
                                    .copyWith(color: AqariColors.secondary)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            '“Would prefer compound gate clearance instructions in advance and viewing the private garden area.”',
                            '“أفضل إرسال تعليمات تصريح بوابة الكمبوند مسبقاً ومعاينة الحديقة الخاصة.”',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurface,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Request Timeline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tr('Request Timeline', 'الجدول الزمني للطلب'),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.primaryContainer)),
                Text(tr('Step 2 of 3', 'الخطوة 2 من 3'),
                    style: AqariTypography.labelSm
                        .copyWith(color: AqariColors.onSurfaceVariant)),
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
                  _TimelineStep(
                    tr('Request Submitted', 'تم تقديم الطلب'),
                    tr('Oct 24, 02:45 PM', '24 أكتوبر، 02:45 م'),
                    tr(
                      'Your viewing request was sent to the property representative.',
                      'تم إرسال طلب المعاينة إلى ممثل العقار.',
                    ),
                    done: true,
                  ),
                  _TimelineStep(
                    tr('Appointment Confirmation', 'تأكيد الموعد'),
                    tr('In Progress', 'قيد المراجعة'),
                    tr(
                      'Waiting for host / compound security clearance and schedule approval.',
                      'بانتظار موافقة المالك وتصريح أمن الكمبوند.',
                    ),
                    active: true,
                  ),
                  _TimelineStep(
                    tr('Viewing Completed', 'اكتمال المعاينة'),
                    '',
                    tr(
                      'Physical visit, property inspection, and on-site walkthrough.',
                      'الزيارة الميدانية ومعاينة العقار وفحصه بالكامل.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Private Concierge Mini Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 19,
                    backgroundColor: AqariColors.surfaceContainerLowest,
                    child: Icon(Icons.support_agent,
                        size: 19, color: AqariColors.secondary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            tr('AQARI Private Concierge',
                                'خدمة عقاري الخاصة'),
                            style: AqariTypography.labelLg
                                .copyWith(color: AqariColors.primaryContainer)),
                        Text(
                            tr(
                              'Direct assistance with gate entry & schedules',
                              'مساعدة مباشرة في تصاريح الدخول والمواعيد',
                            ),
                            style: AqariTypography.bodySm
                                .copyWith(color: AqariColors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AqariColors.surfaceContainerLowest,
                      foregroundColor: AqariColors.primaryContainer,
                      elevation: 0,
                    ),
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.propertyInquiry),
                    child: Text(tr('Contact', 'تواصل')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bottom Actions
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AqariRouteNames.propertyDetails),
                icon: const Icon(Icons.apartment, size: 18),
                label: Text(tr('View Property Details', 'عرض تفاصيل العقار')),
              ),
            ),
            const SizedBox(height: 8),
            if (!_cancelled)
              Center(
                child: TextButton.icon(
                  onPressed: _confirmCancel,
                  icon: const Icon(Icons.cancel_outlined,
                      size: 17, color: AqariColors.error),
                  label: Text(tr('Cancel Request', 'إلغاء الطلب'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.error)),
                ),
              ),
            Center(
              child: Text(
                tr(
                  'You can cancel anytime before appointment confirmation',
                  'يمكنك الإلغاء في أي وقت قبل تأكيد الموعد',
                ),
                style: AqariTypography.bodySm
                    .copyWith(color: AqariColors.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainerLowest,
                  foregroundColor: AqariColors.primaryContainer,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back, size: 17),
                label: Text(
                  tr('Return to My Viewing Requests', 'العودة إلى طلبات المعاينة'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailBox(IconData icon, String label, String val, String? sub) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: AqariColors.surfaceContainerLowest,
            child: Icon(icon, size: 18, color: AqariColors.secondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onSurfaceVariant, fontSize: 9)),
                Text(val,
                    style: AqariTypography.labelLg
                        .copyWith(color: AqariColors.primaryContainer)),
                if (sub != null)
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

class _TimelineStep extends StatelessWidget {
  final String title;
  final String trailing;
  final String desc;
  final bool done;
  final bool active;

  const _TimelineStep(
    this.title,
    this.trailing,
    this.desc, {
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
                    ? AqariColors.secondaryContainer
                    : AqariColors.surfaceContainerHigh,
            child: Icon(
              done
                  ? Icons.check
                  : active
                      ? Icons.circle
                      : Icons.meeting_room,
              size: active ? 9 : 14,
              color: done
                  ? Colors.white
                  : active
                      ? AqariColors.secondary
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
                    Text(
                      title,
                      style: AqariTypography.labelLg.copyWith(
                        color: active
                            ? AqariColors.secondary
                            : AqariColors.primaryContainer,
                      ),
                    ),
                    if (trailing.isNotEmpty)
                      Text(
                        trailing,
                        style: AqariTypography.labelSm.copyWith(
                          color: active
                              ? AqariColors.secondary
                              : AqariColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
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
}
