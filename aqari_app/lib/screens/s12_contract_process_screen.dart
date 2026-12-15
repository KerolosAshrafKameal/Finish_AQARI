import 'package:flutter/material.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_property_image.dart';

class ContractProcessScreen extends StatelessWidget {
  const ContractProcessScreen({super.key});

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AqariColors.primaryContainer,
          behavior: SnackBarBehavior.floating,
          content: Text(
            msg,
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
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.primary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Text(
          tr('Contract Process', 'إجراءات العقد'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
            fontWeight: FontWeight.w700,
          ),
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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stage Progress Banner
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer.withValues(
                        alpha: 0.55,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.gavel_outlined,
                          size: 14,
                          color: AqariColors.onSecondaryFixed,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tr(
                            'STAGE 3 OF 5 • CONTRACT PROCESS',
                            'المرحلة 3 من 5 • إجراءات العقد',
                          ),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSecondaryFixed,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Property Hero Card
                  Container(
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AqariColors.primaryContainer.withValues(
                            alpha: 0.06,
                          ),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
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
                              height: 150,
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
                                      AqariColors.primaryContainer.withValues(
                                        alpha: 0.72,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AqariColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${tr('Reference', 'المرجع')} #PR-89241',
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.secondaryFixed,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              left: 14,
                              right: 14,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(
                                      'Modern Lakeview Townhouse',
                                      'تاون هاوس حديث مطل على البحيرة',
                                    ),
                                    style: AqariTypography.headlineSm.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 14,
                                        color: AqariColors.secondaryFixed,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        tr(
                                          'Swan Lake, New Cairo',
                                          'سوان ليك، القاهرة الجديدة',
                                        ),
                                        style: AqariTypography.bodySm.copyWith(
                                          color: Colors.white.withValues(
                                            alpha: 0.9,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr('Property Value', 'قيمة العقار'),
                                        style: AqariTypography.bodySm.copyWith(
                                          color: AqariColors.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        '16,500,000 ${tr('EGP', 'ج.م')}',
                                        style: AqariTypography.labelLg.copyWith(
                                          color: AqariColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        tr(
                                          'With Brokerage (2.5%)',
                                          'شامل الوساطة (2.5%)',
                                        ),
                                        style: AqariTypography.bodySm.copyWith(
                                          color: AqariColors.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        '16,912,500 ${tr('EGP', 'ج.م')}',
                                        style: AqariTypography.labelLg.copyWith(
                                          color: AqariColors.secondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AqariColors.secondaryContainer
                                      .withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.pending_actions,
                                      size: 16,
                                      color: AqariColors.secondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        tr(
                                          'Awaiting Legal Appointment Scheduling',
                                          'بانتظار تحديد موعد التوقيع القانوني',
                                        ),
                                        style: AqariTypography.labelMd.copyWith(
                                          color: AqariColors.onSecondaryFixed,
                                        ),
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
                  const SizedBox(height: 18),

                  // Associated Agreements
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Associated Agreements', 'الاتفاقيات المرتبطة'),
                        style: AqariTypography.headlineSm.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tr('2 Documents', 'مستندين'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _AgreementCard(
                    title: tr('Sale Contract', 'عقد البيع'),
                    docId: 'SC-89241-EG',
                    status: tr('Pending Signing', 'بانتظار التوقيع'),
                    subtitle: tr(
                      'Tripartite transfer deed between Developer/Seller & Buyer.',
                      'سند نقل ملكية ثلاثي الأطراف بين المطور/البائع والمشتري.',
                    ),
                    onTap: () => _showSnack(
                      context,
                      tr(
                        'Previewing Sale Contract SC-89241-EG draft...',
                        'جاري معاينة مسودة عقد البيع...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _AgreementCard(
                    title: tr('Purchase Contract', 'عقد الشراء والوساطة'),
                    docId: 'PC-89241-EG',
                    status: tr('Pending Signing', 'بانتظار التوقيع'),
                    subtitle: tr(
                      'AQARI regulated brokerage & escrow facilitation agreement.',
                      'اتفاقية الوساطة وتسهيل الضمان المعتمدة من عقاري.',
                    ),
                    onTap: () => _showSnack(
                      context,
                      tr(
                        'Previewing Purchase Contract PC-89241-EG draft...',
                        'جاري معاينة مسودة عقد الشراء...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Contract Signing Meeting
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AqariColors.outlineVariant.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(
                                'Contract Signing Meeting',
                                'اجتماع توقيع العقود',
                              ),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primary,
                                fontSize: 16,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.secondaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tr('To Be Scheduled', 'قيد الجدولة'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSecondaryFixed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _MeetingInfoRow(
                          icon: Icons.calendar_today_outlined,
                          label: tr('Proposed Date', 'التاريخ المقترح'),
                          value: tr(
                            'Oct 28, 2024 (Tentative) • 11:00 AM',
                            '28 أكتوبر 2024 (مبدئي) • 11:00 صباحاً',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _MeetingInfoRow(
                          icon: Icons.location_city_outlined,
                          label: tr('Location', 'الموقع'),
                          value: tr(
                            'AQARI Executive HQ, New Cairo • Legal Boardroom 3, North 90th Street',
                            'المقر التنفيذي لعقاري، القاهرة الجديدة • قاعة الشؤون القانونية 3، شارع التسعين الشمالي',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _MeetingInfoRow(
                          icon: Icons.badge_outlined,
                          label: tr(
                            'Assigned Legal Counsel',
                            'المستشار القانوني المختص',
                          ),
                          value: tr(
                            'Counselor Tarek Mansour',
                            'المستشار طارق منصور',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 4-step Signing & Validation Flow
                  Text(
                    tr(
                      'Signing & Validation Flow',
                      'مسار التوقيع والتوثيق',
                    ),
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
                        _TimelineStepTile(
                          stepNumber: '1',
                          title: tr(
                            'Legal Draft Preparation',
                            'إعداد المسودة القانونية',
                          ),
                          subtitle: tr(
                            'Title deed & corporate registry cross-verified.',
                            'تم التحقق من سند الملكية والسجل التجاري.',
                          ),
                          stateLabel: tr('Completed', 'مكتمل'),
                          isDone: true,
                        ),
                        _TimelineStepTile(
                          stepNumber: '2',
                          title: tr(
                            'Appointment Scheduling',
                            'تحديد موعد التوقيع',
                          ),
                          subtitle: tr(
                            'Coordinating boardroom slot with buyer, seller & counsel.',
                            'تنسيق موعد قاعة الاجتماعات مع المشتري والبائع والمستشار.',
                          ),
                          stateLabel: tr('Active', 'نشط'),
                          isActive: true,
                        ),
                        _TimelineStepTile(
                          stepNumber: '3',
                          title: tr(
                            'Dual Party Physical Signatures',
                            'التوقيع الفعلي للطرفين',
                          ),
                          subtitle: tr(
                            'Notarized execution of SC-89241-EG & PC-89241-EG.',
                            'التوقيع الموثق لعقد البيع وعقد الشراء والوساطة.',
                          ),
                          stateLabel: tr('Both Signed', 'توقيع الطرفين'),
                        ),
                        _TimelineStepTile(
                          stepNumber: '4',
                          title: tr(
                            'Institutional Seal & Escrow Release',
                            'الختم المؤسسي وإطلاق الضمان',
                          ),
                          subtitle: tr(
                            'AQARI treasury authorization & ownership handover.',
                            'اعتماد خزانة عقاري وتسليم الملكية رسمياً.',
                          ),
                          stateLabel: tr('Institutional Seal', 'الختم المؤسسي'),
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Governance & Settlement Safeguard Dark Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.verified_user_outlined,
                            color: AqariColors.secondaryFixed,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'Governance & Settlement Safeguard',
                                  'حماية الحوكمة والتسوية',
                                ),
                                style: AqariTypography.labelLg.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tr(
                                  'All funds remain secured inside AQARI CIB Tripartite Escrow until final signatures and Egyptian Real Estate Registry verification are stamped.',
                                  'تبقى جميع الأموال محفوظة داخل حساب الضمان الثلاثي لعقاري حتى إتمام التوقيعات النهائية وتوثيق الشهر العقاري المصري.',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Need Legal Clarifications Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.support_agent,
                          color: AqariColors.secondary,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr(
                                  'Need Legal Clarifications?',
                                  'هل تحتاج إلى توضيحات قانونية؟',
                                ),
                                style: AqariTypography.labelLg.copyWith(
                                  color: AqariColors.primary,
                                ),
                              ),
                              Text(
                                tr(
                                  'Daily 9 AM - 6 PM • Direct Counsel Desk',
                                  'يومياً 9 صباحاً - 6 مساءً • مكتب المستشار المباشر',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showSnack(
                            context,
                            tr(
                              'Connecting to Counselor Tarek Mansour...',
                              'جاري التواصل مع المستشار طارق منصور...',
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                tr('Contact', 'تواصل'),
                                style: AqariTypography.labelMd.copyWith(
                                  color: AqariColors.secondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward,
                                size: 15,
                                color: AqariColors.secondary,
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

          // Sticky Footer CTA
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            color: AqariColors.surface.withValues(alpha: 0.96),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AqariColors.primaryContainer,
                    side: const BorderSide(color: AqariColors.primaryContainer),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: Text(
                    tr(
                      'Back to Purchase Progress',
                      'العودة إلى مراحل الشراء',
                    ),
                    style: AqariTypography.labelLg,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgreementCard extends StatelessWidget {
  final String title;
  final String docId;
  final String status;
  final String subtitle;
  final VoidCallback onTap;

  const _AgreementCard({
    required this.title,
    required this.docId,
    required this.status,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AqariColors.primaryContainer.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AqariColors.secondary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          status,
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSecondaryFixed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${tr('Doc ID:', 'رقم المستند:')} $docId',
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.secondary,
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
        ),
      ),
    );
  }
}

class _MeetingInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MeetingInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AqariColors.secondary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: AqariTypography.bodyMd.copyWith(
                  color: AqariColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineStepTile extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String subtitle;
  final String stateLabel;
  final bool isDone;
  final bool isActive;
  final bool isLast;

  const _TimelineStepTile({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.stateLabel,
    this.isDone = false,
    this.isActive = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color circleColor = isDone
        ? AqariColors.emeraldText
        : isActive
            ? AqariColors.secondary
            : AqariColors.surfaceContainerHigh;
    final Color textColor = (isDone || isActive)
        ? Colors.white
        : AqariColors.onSurfaceVariant;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
                child: isDone
                    ? const Icon(Icons.check, size: 15, color: Colors.white)
                    : Text(
                        stepNumber,
                        style: AqariTypography.labelSm.copyWith(
                          color: textColor,
                        ),
                      ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isDone
                        ? AqariColors.emeraldText.withValues(alpha: 0.4)
                        : AqariColors.surfaceContainerHigh,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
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
                            color: AqariColors.primary,
                          ),
                        ),
                      ),
                      Text(
                        stateLabel,
                        style: AqariTypography.labelSm.copyWith(
                          color: isDone
                              ? AqariColors.emeraldText
                              : isActive
                                  ? AqariColors.secondary
                                  : AqariColors.outline,
                        ),
                      ),
                    ],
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
          ),
        ],
      ),
    );
  }
}
