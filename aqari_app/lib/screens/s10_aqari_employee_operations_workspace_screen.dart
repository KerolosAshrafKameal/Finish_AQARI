import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_property_image.dart';

class AqariEmployeeOperationsWorkspaceScreen extends StatefulWidget {
  const AqariEmployeeOperationsWorkspaceScreen({super.key});

  @override
  State<AqariEmployeeOperationsWorkspaceScreen> createState() =>
      _AqariEmployeeOperationsWorkspaceScreenState();
}

class _AqariEmployeeOperationsWorkspaceScreenState
    extends State<AqariEmployeeOperationsWorkspaceScreen> {
  int _selectedFilter = 0;

  List<String> get _filters => [
    tr('All (18)', 'الكل (18)'),
    tr('Verification (5)', 'التحقق (5)'),
    tr('Contracts (7)', 'العقود (7)'),
    tr('On Hold (2)', 'معلّق (2)'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      endDrawer: _buildOperationsRtlDrawer(),
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AqariColors.onSurface),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Senior Operations Officer', 'مسؤول العمليات الأول'),
              style: AqariTypography.labelLg,
            ),
            Text(
              tr(
                'Audit System: Active • ID: #OP-8821',
                'نظام التدقيق: نشط • ID: #OP-8821',
              ),
              style: const TextStyle(fontSize: 11, color: AqariColors.secondary),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu, color: AqariColors.primaryContainer),
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Executive Header Badges
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryFixed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr(
                      '● Central Cairo Operations Hub • Zone 1',
                      '● مركز عمليات وسط القاهرة • المنطقة 1',
                    ),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.onSecondaryFixed,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.shield, size: 13, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        tr(
                          'Role: Tier-1 Authorized Officer',
                          'الدور: ضابط عمليات معتمد - فئة 1',
                        ),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              tr('Operations Command Workspace', 'مساحة قيادة العمليات'),
              style: AqariTypography.headlineLg,
            ),
            const SizedBox(height: 4),
            Text(
              tr(
                'Tarek Mansour • Senior Escrow & Closing Officer (ID: #OP-8821) • Session Active (CBE Protocol V4.2)',
                'طارق منصور • مسؤول الضمان والإغلاق الأول (ID: #OP-8821) • الجلسة نشطة (بروتوكول المركزي V4.2)',
              ),
              style: AqariTypography.bodySm.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _actionBtn(
                  Icons.calendar_today,
                  tr('Today, Dec 16, 2024', 'اليوم، 16 ديسمبر 2024'),
                ),
                _actionBtn(
                  Icons.download,
                  tr('Export Daily Audit', 'تصدير التدقيق اليومي'),
                ),
                _actionBtn(
                  Icons.sync,
                  tr('Refresh Bank Feeds', 'تحديث بيانات البنوك'),
                ),
                _actionBtn(
                  Icons.add_circle,
                  tr('Log New Operation', 'تسجيل عملية جديدة'),
                  dark: true,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 7 KPI Overview Cards
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.5,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _kpiBox(
                  tr('ASSIGNED REQUESTS', 'الطلبات المسندة'),
                  '18',
                  tr('4 close today', '4 تغلق اليوم'),
                  Icons.inbox,
                ),
                _kpiBox(
                  tr('PENDING BANK AUDIT', 'بانتظار تدقيق البنك'),
                  '5',
                  tr('48.6M EGP Swift', '48.6م ج.م سويفت'),
                  Icons.hourglass_top,
                  valColor: AqariColors.secondary,
                ),
                _kpiBox(
                  tr('VERIFIED ESCROW', 'حساب ضمان موثّق'),
                  '29',
                  tr('Central Bank Vaults', 'خزائن البنك المركزي'),
                  Icons.verified,
                  valColor: AqariColors.onTertiaryContainer,
                ),
                _kpiBox(
                  tr('CONTRACT REVIEWS', 'مراجعات العقود'),
                  '7',
                  tr('3 Buyer • 4 Notary', '3 مشتري • 4 شهر عقاري'),
                  Icons.edit_document,
                ),
                _kpiBox(
                  tr('SCHEDULED HANDOVER', 'تسليمات مجدولة'),
                  '4',
                  tr('Snagging inspections', 'معاينات فحص الاستلام'),
                  Icons.key,
                ),
                _kpiBox(
                  tr('ACTIVE HOLDS', 'تعليقات نشطة'),
                  '2',
                  tr('Payouts Blocked', 'المدفوعات محجوزة'),
                  Icons.gavel,
                  bg: AqariColors.errorContainer.withValues(alpha: 0.45),
                  valColor: AqariColors.error,
                ),
                _kpiBox(
                  tr('ACTION REQUIRED', 'يتطلب إجراءً'),
                  '6',
                  tr('< 4 hr SLA target', 'الحد المستهدف < 4 ساعات'),
                  Icons.bolt,
                  bg: AqariColors.secondaryContainer.withValues(alpha: 0.5),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Urgent Hold Alert Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AqariColors.errorContainer.withValues(alpha: 0.85),
                    AqariColors.surfaceContainerHigh,
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AqariColors.error,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.lock,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AqariColors.error,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('OPERATIONAL HOLD ACTIVE', 'تعليق عملياتي نشط'),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr('Ref: #TR-89241', 'مرجع: #TR-89241'),
                            style: AqariTypography.labelSm,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(
                      'Discrepancy in Seller Tax Clearance Certificate (Real Estate Disposition Tax Form 14). Seller Net Payout (15,960,000 EGP) is strictly blocked until Central Cairo Notary signoff.',
                      'تباين في شهادة براءة الذمة الضريبية للبائع (نموذج 14 تصرفات عقارية). صافي مستحقات البائع (15,960,000 ج.م) محجوز لحين اعتماد الشهر العقاري بوسط القاهرة.',
                    ),
                    style: AqariTypography.bodyMd,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.sellerTransactionsEarnings),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.surfaceContainerLowest,
                            foregroundColor: AqariColors.onSurface,
                            elevation: 0,
                          ),
                          child: Text(tr('View Audit Trail', 'عرض سجل التدقيق')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.contractProcess),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.error,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(tr('Review Dispute Hold', 'مراجعة تعليق النزاع')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Purchase Requests & Escrow Registry
            _whiteSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'Purchase Requests & Escrow Registry',
                      'سجل طلبات الشراء وحسابات الضمان',
                    ),
                    style: AqariTypography.headlineSm,
                  ),
                  Text(
                    tr(
                      'Live operations tracking with CBE regulatory compliance filters',
                      'متابعة العمليات الحية مع فلاتر الامتثال للبنك المركزي',
                    ),
                    style: AqariTypography.bodySm,
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_filters.length, (i) {
                        final active = _selectedFilter == i;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedFilter = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.surfaceContainerLowest
                                  : AqariColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _filters[i],
                              style: AqariTypography.labelSm.copyWith(
                                color: i == 3
                                    ? AqariColors.error
                                    : AqariColors.primary,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _registryRow(
                    '#TR-89241',
                    tr('Cairo Gate Penthouse P802', 'بنتهاوس كايرو جيت P802'),
                    tr(
                      'Sheikh Zayed (285 m²) • Eng. Karim El-Sayed',
                      'الشيخ زايد (285 م²) • م. كريم السيد',
                    ),
                    tr('16,800,000 EGP', '16,800,000 ج.م'),
                    tr('Operational Hold', 'تعليق عملياتي'),
                    tr('URGENT', 'عاجل'),
                    isUrgent: true,
                  ),
                  _registryRow(
                    '#TR-89104',
                    tr('Mivida Type A Villa', 'فيلا ميفيدا نموذج A'),
                    tr(
                      'New Cairo (440 m²) • Dr. Mona Zaki',
                      'القاهرة الجديدة (440 م²) • د. منى زكي',
                    ),
                    tr('28,500,000 EGP', '28,500,000 ج.م'),
                    tr('Contract Processing', 'مراجعة العقود'),
                    tr('HIGH', 'مرتفع'),
                  ),
                  _registryRow(
                    '#TR-89055',
                    tr('Marassi Coastal Chalet C110', 'شاليه مراسي الساحلي C110'),
                    tr(
                      'North Coast (140 m²) • Tamer Hosny',
                      'الساحل الشمالي (140 م²) • تامر حسني',
                    ),
                    tr('14,200,000 EGP', '14,200,000 ج.م'),
                    tr('Pending Bank Audit', 'بانتظار تدقيق البنك'),
                    tr('STANDARD', 'قياسي'),
                  ),
                  _registryRow(
                    '#TR-88992',
                    tr('Swan Lake Townhouse', 'تاون هاوس سوان ليك'),
                    tr(
                      'First Settlement (220 m²) • Youssef Mansour',
                      'التجمع الأول (220 م²) • يوسف منصور',
                    ),
                    tr('19,400,000 EGP', '19,400,000 ج.م'),
                    tr('Ready for Handover', 'جاهز للتسليم'),
                    tr('HIGH', 'مرتفع'),
                    isReady: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Transaction Workspace Header (#TR-89241)
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AqariColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.analytics, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            tr(
                              'Transaction Workspace: #TR-89241',
                              'مساحة عمل الصفقة: #TR-89241',
                            ),
                            style: AqariTypography.headlineSm,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AqariColors.error,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('OPERATIONAL HOLD', 'تعليق عملياتي'),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        tr(
                          'Official Tripartite Escrow Supervision • Central Bank of Egypt Regulatory Protocol',
                          'إشراف ثلاثي رسمي على حساب الضمان • بروتوكول البنك المركزي المصري',
                        ),
                        style: AqariTypography.bodySm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Featured Property + Buyer/Seller + Tripartite Escrow Ledger
            _whiteSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AqariPropertyImage(
                            unit: AqariAppState.instance.selectedUnit,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.primary.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                tr('Penthouse P802', 'بنتهاوس P802'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('CAIRO GATE COMMUNITY', 'مجتمع كايرو جيت'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                      Text(
                        tr('Unit #P-802', 'وحدة #P-802'),
                        style: AqariTypography.labelSm,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Cairo Gate Luxury Penthouse',
                      'بنتهاوس فاخر بكايرو جيت',
                    ),
                    style: AqariTypography.headlineMd,
                  ),
                  Text(
                    tr(
                      'Sheikh Zayed, West Cairo Corridor • Masterplan Phase 2',
                      'الشيخ زايد، غرب القاهرة • المرحلة الثانية من المخطط العام',
                    ),
                    style: AqariTypography.bodySm,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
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
                            Text(tr('Built Area', 'المساحة البنائية'), style: AqariTypography.labelSm),
                            Text(tr('285 m²', '285 م²'), style: AqariTypography.labelMd),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Bedrooms', 'غرف النوم'), style: AqariTypography.labelSm),
                            Text(tr('4 Beds + Maid', '4 غرف + مربية'), style: AqariTypography.labelMd),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Finishing', 'التشطيب'), style: AqariTypography.labelSm),
                            Text(tr('Core & Shell+', 'نصف تشطيب+'), style: AqariTypography.labelMd),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 24),
                  Text(
                    tr('Tripartite Escrow Ledger', 'دفتر حساب الضمان الثلاثي'),
                    style: AqariTypography.headlineSm,
                  ),
                  const SizedBox(height: 8),
                  _ledgerLine(
                    tr('Agreed Property Value', 'قيمة العقار المتفق عليها'),
                    tr('16,800,000 EGP', '16,800,000 ج.م'),
                  ),
                  _ledgerLine(
                    tr('Buyer Commission (2.5%)', 'عمولة المشتري (2.5%)'),
                    tr('+ 420,000 EGP', '+ 420,000 ج.م'),
                  ),
                  _ledgerLine(
                    tr('Buyer Total Escrow Due', 'إجمالي المستحق بالضمان على المشتري'),
                    tr('17,220,000 EGP', '17,220,000 ج.م'),
                    valColor: AqariColors.onTertiaryContainer,
                  ),
                  _ledgerLine(
                    tr('Seller Commission + Tax (5%)', 'عمولة البائع والضريبة (5%)'),
                    tr('- 840,000 EGP', '- 840,000 ج.م'),
                    valColor: AqariColors.error,
                  ),
                  _ledgerLine(
                    tr('Seller Net Settlement', 'صافي تسوية البائع'),
                    tr('15,960,000 EGP', '15,960,000 ج.م'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 12-Step Master Timeline
            _whiteSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tr(
                            'Master Chronological Transaction Timeline',
                            'الجدول الزمني الموحد لمراحل الصفقة',
                          ),
                          style: AqariTypography.headlineSm,
                        ),
                      ),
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
                          tr('Step 9 of 12', 'الخطوة 9 من 12'),
                          style: AqariTypography.labelSm,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _timelineStep(tr('1. Request', '1. الطلب'), tr('Dec 12', '12 ديسمبر'), done: true),
                        _timelineStep(tr('2. Financials', '2. المالية'), tr('Dec 12', '12 ديسمبر'), done: true),
                        _timelineStep(tr('3. Swift Issued', '3. إصدار سويفت'), tr('Dec 13', '13 ديسمبر'), done: true),
                        _timelineStep(tr('4. Notice', '4. الإشعار'), tr('Dec 14', '14 ديسمبر'), done: true),
                        _timelineStep(tr('5. Bank Audit', '5. تدقيق البنك'), tr('T. Mansour', 'ط. منصور'), done: true),
                        _timelineStep(tr('6. Contracts', '6. العقود'), tr('Dec 15', '15 ديسمبر'), done: true),
                        _timelineStep(tr('7. Buyer Sign', '7. توقيع المشتري'), tr('Dec 15', '15 ديسمبر'), done: true),
                        _timelineStep(tr('8. Seller Seal', '8. ختم البائع'), tr('Dec 15', '15 ديسمبر'), done: true),
                        _timelineStep(tr('9. Officer Cert', '9. اعتماد المسؤول'), tr('Dec 16', '16 ديسمبر'), done: true),
                        _timelineStep(tr('10. Handover', '10. التسليم'), tr('Dec 18', '18 ديسمبر'), current: true),
                        _timelineStep(tr('11. Deed Sign', '11. توقيع الصك'), tr('Pending', 'قيد الانتظار')),
                        _timelineStep(tr('12. Release', '12. صرف المستحقات'), tr('Gated / Hold', 'محجوز / معلّق'), locked: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Bank Transfer Verification + Contract Tracking
            _whiteSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Bank Transfer Verification Console', 'وحدة التحقق من التحويلات البنكية'),
                        style: AqariTypography.labelLg,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.emeraldBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('FUNDS AUDITED ✓', 'الأموال مدقّقة ✓'),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AqariColors.emeraldText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _ledgerLine(tr('Expected Wire Total', 'إجمالي الحوالة المتوقع'), tr('17,220,000.00 EGP', '17,220,000.00 ج.م')),
                  _ledgerLine(tr('Bank', 'البنك'), tr('CIB Egypt', 'البنك التجاري الدولي CIB')),
                  _ledgerLine(tr('IBAN', 'رقم الآيبان'), 'EG88001000000000123456789'),
                  _ledgerLine(tr('Swift Ref', 'مرجع سويفت'), 'CIB-EGY-20241214-998240'),
                  const Divider(height: 22),
                  Text(
                    tr('Seller Payout Gatekeeper Engine', 'بوابة التحقق لصرف مستحقات البائع'),
                    style: AqariTypography.labelLg,
                  ),
                  const SizedBox(height: 8),
                  _gateItem(
                    tr('Escrow Funds verified against CBE ledger', 'تم مطابقة أموال الضمان مع سجل البنك المركزي'),
                    tr('Audited', 'مدقّق'),
                    done: true,
                  ),
                  _gateItem(
                    tr('Buyer tripartite contract verified', 'تم التحقق من عقد المشتري الثلاثي'),
                    tr('Confirmed', 'مؤكّد'),
                    done: true,
                  ),
                  _gateItem(
                    tr('Seller tripartite contract stamped', 'تم ختم عقد البائع الثلاثي'),
                    tr('Confirmed', 'مؤكّد'),
                    done: true,
                  ),
                  _gateItem(
                    tr('Officer certification recorded', 'تم تسجيل شهادة اعتماد مسؤول العمليات'),
                    tr('Executed', 'منفَّذ'),
                    done: true,
                  ),
                  _gateItem(
                    tr('No unresolved tax documentation holds', 'عدم وجود تعليقات للمستندات الضريبية'),
                    tr('BLOCKED (HOLD #HLD-102)', 'محجوب (تعليق #HLD-102)'),
                    blocked: true,
                  ),
                  _gateItem(
                    tr('Final handover inspection certificate', 'شهادة فحص التسليم النهائي'),
                    tr('Pending (Dec 18)', 'قيد الانتظار (18 ديسمبر)'),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.lock, size: 17),
                      label: Text(
                        tr(
                          'Initiate Payout Process (Blocked)',
                          'بدء إجراءات صرف المستحقات (محجوب)',
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Audit Stream
            _whiteSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'Real-Time Employee Activity & Audit Stream',
                      'سجل نشاط الموظفين والتدقيق الفوري',
                    ),
                    style: AqariTypography.headlineSm,
                  ),
                  const SizedBox(height: 10),
                  _streamTile(
                    'TM',
                    tr(
                      'Tarek Mansour (#OP-8821) certified Tripartite Contract execution for #TR-89241.',
                      'اعتمد طارق منصور (#OP-8821) تنفيذ العقد الثلاثي للصفقة #TR-89241.',
                    ),
                    tr('Today, 09:30 AM', 'اليوم، 09:30 صباحاً'),
                  ),
                  _streamTile(
                    'SYS',
                    tr(
                      'Compliance Bot placed Operational Hold #HLD-102 on #TR-89241 (Tax Form 14 missing).',
                      'فرض نظام الامتثال تعليقاً عملياتياً #HLD-102 على #TR-89241 (نموذج 14 ضريبي مفقود).',
                    ),
                    tr('Dec 15, 05:12 PM', '15 ديسمبر، 05:12 مساءً'),
                    isError: true,
                  ),
                  _streamTile(
                    'TM',
                    tr(
                      'Tarek Mansour cleared official bank ledger verification for 17,220,000 EGP in CIB Escrow.',
                      'أتم طارق منصور المطابقة البنكية الرسمية لمبلغ 17,220,000 ج.م في حساب ضمان CIB.',
                    ),
                    tr('Dec 14, 03:45 PM', '14 ديسمبر، 03:45 مساءً'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildOperationsRtlDrawer() {
    final isAr = AqariAppState.instance.isArabic;
    final items = [
      (tr('Overview', 'نظرة عامة'), Icons.grid_view, null, true),
      (tr('Assigned Purchase Requests', 'طلبات الشراء المسندة'), Icons.shopping_cart_checkout, '14', false),
      (tr('Field Viewings Schedule', 'مواعيد المعاينات الميدانية'), Icons.calendar_month, tr('6 Today', '6 اليوم'), false),
      (tr('Payment & Wire Verification', 'التحقق من الدفعات والتحويلات'), Icons.verified_user, tr('3 Pending', '3 معلقة'), false),
      (tr('Contracts & Notarization', 'متابعة وتوثيق العقود'), Icons.history_edu, null, false),
      (tr('Property Handover Reports', 'محاضر استلام العقارات'), Icons.key, null, false),
      (tr('Disputes & Escrow Holds', 'النزاعات والتجميد العملياتي'), Icons.gavel, '1', false),
      (tr('Client & Broker Desk', 'دعم العملاء والوسطاء'), Icons.support_agent, null, false),
      (tr('Activity & Audit Log', 'سجل النشاط والتدقيق'), Icons.receipt_long, null, false),
    ];

    return Drawer(
      backgroundColor: AqariColors.surfaceContainerLow,
      child: Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AqariColors.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.domain, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('AQARI Ops', 'عقاري AQARI'), style: AqariTypography.headlineSm),
                        Text(
                          tr(
                            'Operations & Deals Desk • ID: AQ-8921',
                            'منظومة العمليات والصفقات • ID: AQ-8921',
                          ),
                          style: AqariTypography.labelSm,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: items.map((e) {
                    final active = e.$4;
                    return ListTile(
                      selected: active,
                      selectedTileColor: AqariColors.primaryContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        e.$2,
                        color: active
                            ? Colors.white
                            : AqariColors.onSurfaceVariant,
                      ),
                      title: Text(
                        e.$1,
                        style: AqariTypography.bodyMd.copyWith(
                          color: active
                              ? Colors.white
                              : AqariColors.onSurfaceVariant,
                        ),
                      ),
                      trailing: e.$3 != null
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.secondaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(e.$3!, style: AqariTypography.labelSm),
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(),
                    );
                  }).toList(),
                ),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AqariColors.primaryContainer,
                  child: Text(tr('MA', 'م ع'), style: const TextStyle(color: Colors.white)),
                ),
                title: Text(tr('Mohamed Abdelrahman', 'محمد عبد الرحمن'), style: AqariTypography.labelMd),
                subtitle: Text(tr('Senior Operations Lead', 'مسؤول عمليات أول'), style: AqariTypography.labelSm),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, {bool dark = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: dark ? AqariColors.primary : AqariColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: dark ? Colors.white : AqariColors.secondary,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AqariTypography.labelSm.copyWith(
              color: dark ? Colors.white : AqariColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiBox(
    String title,
    String val,
    String sub,
    IconData icon, {
    Color? bg,
    Color? valColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg ?? AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelSm,
                ),
              ),
              Icon(
                icon,
                size: 18,
                color: valColor ?? AqariColors.primary,
              ),
            ],
          ),
          Text(
            val,
            style: AqariTypography.headlineLg.copyWith(
              color: valColor ?? AqariColors.primary,
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AqariTypography.labelSm,
          ),
        ],
      ),
    );
  }

  Widget _whiteSection({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _registryRow(
    String refId,
    String property,
    String meta,
    String price,
    String status,
    String priority, {
    bool isUrgent = false,
    bool isReady = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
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
                  '$refId • $property',
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isUrgent
                        ? AqariColors.error
                        : AqariColors.secondaryFixed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    priority,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: isUrgent
                          ? Colors.white
                          : AqariColors.onSecondaryFixed,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(meta, style: AqariTypography.bodySm),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(price, style: AqariTypography.labelMd),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isUrgent
                        ? AqariColors.errorContainer
                        : (isReady
                            ? AqariColors.tertiaryFixed
                            : AqariColors.surfaceContainerHigh),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(status, style: AqariTypography.labelSm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _ledgerLine(String label, String value, {Color? valColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: AqariTypography.bodySm)),
          Text(
            value,
            style: AqariTypography.labelMd.copyWith(
              color: valColor ?? AqariColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineStep(
    String title,
    String sub, {
    bool done = false,
    bool current = false,
    bool locked = false,
  }) {
    final bg = done
        ? AqariColors.onTertiaryContainer
        : (current
            ? AqariColors.secondary
            : (locked
                ? AqariColors.errorContainer
                : AqariColors.surfaceContainerHighest));
    return Container(
      width: 90,
      margin: const EdgeInsets.only(right: 6),
      child: Column(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: bg,
            child: locked
                ? const Icon(
                    Icons.lock,
                    size: 14,
                    color: AqariColors.onErrorContainer,
                  )
                : Text(
                    done ? '✓' : (current ? '10' : title.split('.').first),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: (done || current)
                          ? Colors.white
                          : AqariColors.onSurfaceVariant,
                    ),
                  ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AqariTypography.labelSm,
          ),
          Text(
            sub,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AqariTypography.labelSm.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gateItem(
    String title,
    String status, {
    bool done = false,
    bool blocked = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: blocked
              ? AqariColors.errorContainer.withValues(alpha: 0.6)
              : AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 10,
              backgroundColor: done
                  ? AqariColors.onTertiaryContainer
                  : (blocked
                      ? AqariColors.error
                      : AqariColors.surfaceVariant),
              child: Text(
                done ? '✓' : (blocked ? '!' : '○'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: (done || blocked)
                      ? Colors.white
                      : AqariColors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: AqariTypography.bodySm)),
            Text(
              status,
              style: AqariTypography.labelSm.copyWith(
                color: blocked
                    ? AqariColors.error
                    : (done
                        ? AqariColors.onTertiaryContainer
                        : AqariColors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _streamTile(
    String code,
    String text,
    String time, {
    bool isError = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor:
                  isError ? AqariColors.error : AqariColors.primaryContainer,
              child: Text(
                code,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: AqariTypography.bodySm),
                  const SizedBox(height: 2),
                  Text(time, style: AqariTypography.labelSm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
