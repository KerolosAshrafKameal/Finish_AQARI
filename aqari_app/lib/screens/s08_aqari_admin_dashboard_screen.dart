import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class AqariAdminDashboardScreen extends StatefulWidget {
  const AqariAdminDashboardScreen({super.key});

  @override
  State<AqariAdminDashboardScreen> createState() =>
      _AqariAdminDashboardScreenState();
}

class _AqariAdminDashboardScreenState extends State<AqariAdminDashboardScreen> {
  int _selectedDirectoryTab = 0;

  List<String> get _dirTabs => [
    tr('All Entities (42,850)', 'كل الكيانات (42,850)'),
    tr('HNW Buyers (28.4k)', 'مشترون كبار (28.4أ)'),
    tr('Developers (2.3k)', 'المطورون (2.3أ)'),
    tr('Closing Staff (32)', 'فريق الإغلاق (32)'),
    tr('Flagged / Suspended (6)', 'مُبلَّغ عنه / موقوف (6)'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.background,
      drawer: _buildAdminDrawer(),
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('AQARI • Enterprise HQ', 'عقاري • المقر الرئيسي للمؤسسة'),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AqariColors.primaryContainer,
              ),
            ),
            Text(
              tr(
                'Tarek El-Mansoury • Principal Admin',
                'طارق المنصوري • المدير العام للنظام',
              ),
              style: const TextStyle(
                fontSize: 11,
                color: AqariColors.secondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: AqariColors.onSurfaceVariant,
            ),
            onPressed: () => Navigator.of(
              context,
            ).pushNamed(AqariRouteNames.notificationsCenter),
          ),
          IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: AqariColors.onSurfaceVariant,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AqariColors.outline, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr(
                        'Search MLS IDs, developers, investors, escrows...',
                        'ابحث بأكواد الوحدات أو المطورين أو المستثمرين أو حسابات الضمان...',
                      ),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AqariColors.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Executive Control Center Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AqariColors.tertiaryFixedDim,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tr('Executive Control Center', 'مركز التحكم التنفيذي'),
                        style: AqariTypography.headlineSm,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tr(
                        'Gateway: CBE-EG Production Sandbox • TLS 1.3 Active • Uptime: 99.98%',
                        'البوابة: بيئة البنك المركزي CBE-EG • تشفير TLS 1.3 نشط • التوافر: 99.98%',
                      ),
                      style: AqariTypography.labelSm,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _actionPill(
                        Icons.calendar_month,
                        tr(
                          'FY2024 / Q4 (Oct 1 - Dec 31)',
                          'السنة المالية 2024 / ر4 (أكتوبر - ديسمبر)',
                        ),
                        bg: AqariColors.surfaceContainerLow,
                      ),
                      _actionPill(Icons.tune, tr('System Config', 'إعدادات النظام')),
                      _actionPill(
                        Icons.file_download,
                        tr('Export Audit (.CSV)', 'تصدير سجل التدقيق (.CSV)'),
                      ),
                      _actionPill(
                        Icons.person_add,
                        tr('+ Provision Admin/Staff', '+ إضافة مدير / موظف'),
                        dark: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 12 Executive KPI Cards (2-column grid on mobile)
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.32,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _kpiTile(
                  tr('TOTAL USERS', 'إجمالي المستخدمين'),
                  '42,850',
                  tr('+18.4% MoM', '+18.4% شهرياً'),
                  tr('Egypt & Diaspora accounts', 'حسابات داخل مصر والمغتربين'),
                  Icons.groups,
                ),
                _kpiTile(
                  tr('VERIFIED BUYERS', 'المشترون الموثّقون'),
                  '28,410',
                  tr('66.3% KYC Conversion', '66.3% توثيق الهوية KYC'),
                  tr('With verified funds proof', 'بإثبات ملاءة مالية موثّقة'),
                  Icons.how_to_reg,
                ),
                _kpiTile(
                  tr('SELLERS & DEVS', 'البائعون والمطورون'),
                  '14,440',
                  tr('2,300 Tier-1 Master Devs', '2,300 مطور رئيسي - فئة 1'),
                  tr('12,140 Verified Resellers', '12,140 بائع إعادة بيع موثّق'),
                  Icons.domain,
                ),
                _kpiTile(
                  tr('TOTAL PLATFORM GMV', 'إجمالي حجم التعاملات'),
                  tr('68.4B EGP', '68.4 مليار ج.م'),
                  tr('+4.2B this quarter', '+4.2 مليار هذا الربع'),
                  tr('8,490 registered properties', '8,490 عقاراً مسجلاً'),
                  Icons.account_balance,
                ),
                _kpiTile(
                  tr('ACTIVE PUBLIC', 'الإعلانات النشطة'),
                  '6,820',
                  tr('Live on Mobile & Web', 'مباشرة على التطبيق والويب'),
                  tr('80.3% publication rate', '80.3% معدل النشر'),
                  Icons.real_estate_agent,
                ),
                _kpiTile(
                  tr('PENDING REVIEW', 'بانتظار المراجعة'),
                  '142',
                  tr('Immediate Action Required', 'يتطلب إجراءً فورياً'),
                  tr('Title & notary clearance', 'تدقيق السند والشهر العقاري'),
                  Icons.assignment_late,
                  bg: AqariColors.secondaryContainer.withValues(alpha: 0.35),
                  valueColor: AqariColors.onSecondaryContainer,
                ),
                _kpiTile(
                  tr('ACTIVE DEALS', 'الصفقات النشطة'),
                  '86',
                  tr('Tripartite pipeline', 'مسار الصفقات الثلاثية'),
                  tr('In settlement workflow', 'قيد إجراءات التسوية'),
                  Icons.handshake,
                ),
                _kpiTile(
                  tr('PENDING WIRES', 'حوالات معلّقة'),
                  '14',
                  tr('128.5M EGP inbound', '128.5م ج.م واردة'),
                  tr('Awaiting Swift MT103', 'بانتظار مطابقة Swift MT103'),
                  Icons.pending_actions,
                ),
                _kpiTile(
                  tr('COMPLETED DEALS', 'الصفقات المكتملة'),
                  '412',
                  tr('100% Notary Signed', '100% موثّقة بالشهر العقاري'),
                  tr('Zero chargebacks YTD', 'صفر استردادات منذ بداية العام'),
                  Icons.task_alt,
                ),
                _kpiTile(
                  tr('TOTAL CBE ESCROW', 'إجمالي حسابات ضمان المركزي'),
                  tr('486.2M EGP', '486.2 مليون ج.م'),
                  tr('Segregated Custody Vault', 'حفظ بنكي مستقل ومفصول'),
                  tr('National Bank of Egypt #CBE-88', 'البنك الأهلي المصري #CBE-88'),
                  Icons.shield_outlined,
                  bg: AqariColors.primaryContainer,
                  isDark: true,
                ),
                _kpiTile(
                  tr('GROSS COMMISSION', 'إجمالي العمولات'),
                  tr('32.45M EGP', '32.45 مليون ج.م'),
                  tr('+24.1% YoY', '+24.1% سنوياً'),
                  tr('Platform fee collected', 'رسوم المنصة المحصّلة'),
                  Icons.monetization_on,
                ),
                _kpiTile(
                  tr('ACTIVE FREEZES', 'التجميدات النشطة'),
                  tr('4 Holds', '4 تعليقات'),
                  tr('1 Legal Discrepancy', '1 تباين قانوني'),
                  tr('Escrow disbursement locked', 'صرف الضمان محجوز'),
                  Icons.gavel,
                  bg: AqariColors.errorContainer.withValues(alpha: 0.45),
                  valueColor: AqariColors.error,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // CBE Segregated Escrow Clearing
            _panelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AqariColors.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.assured_workload,
                          color: AqariColors.secondaryFixed,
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
                                'CBE Segregated Escrow Clearing & Disbursements',
                                'مقاصة وصرف حسابات الضمان المفصولة (CBE)',
                              ),
                              style: AqariTypography.labelLg,
                            ),
                            Text(
                              tr(
                                'Central Bank of Egypt Tripartite Compliance Protocol',
                                'بروتوكول الامتثال الثلاثي للبنك المركزي المصري',
                              ),
                              style: AqariTypography.bodySm,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.tertiaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tr(
                        '● Direct NBE/CIB Real-Time Bridge Connected',
                        '● الربط المباشر الفوري مع البنك الأهلي وCIB متصل',
                      ),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.55,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _escrowPanel(
                        tr('FUNDS CLEARED TODAY', 'أموال مسوّاة اليوم'),
                        tr('45,720,000 EGP', '45,720,000 ج.م'),
                        tr('16 Transactions Reconciled', '16 معاملة تمت مطابقتها'),
                      ),
                      _escrowPanel(
                        tr('PENDING BANK CLEARING', 'قيد المقاصة البنكية'),
                        tr('18,900,000 EGP', '18,900,000 ج.م'),
                        tr('3 SWIFT MT103 Awaiting Audit', '3 حوالات SWIFT بانتظار التدقيق'),
                      ),
                      _escrowPanel(
                        tr('PENDING PAYOUT', 'مدفوعات مستحقة الصرف'),
                        tr('112,800,000 EGP', '112,800,000 ج.م'),
                        tr('18 Eligible / Handover', '18 مؤهلة / مرحلة التسليم'),
                      ),
                      _escrowPanel(
                        tr('FUNDS ON FREEZE', 'أموال مجمّدة'),
                        tr('33,600,000 EGP', '33,600,000 ج.م'),
                        tr('4 Deals Legal/Tax Hold', '4 صفقات بتعليق قانوني/ضريبي'),
                        isError: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Listing Moderation Queue
            _panelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.gavel, color: AqariColors.secondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Listing Moderation Queue', 'قائمة مراجعة الإعلانات'),
                                    style: AqariTypography.headlineSm,
                                  ),
                                  Text(
                                    tr(
                                      'Deed authentication & surveyor checklist',
                                      'توثيق العقود وقائمة فحص المعاين الهندسي',
                                    ),
                                    style: AqariTypography.bodySm,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('142 In Queue', '142 في الانتظار'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _moderationItem(
                    id: '#LST-9844',
                    title: tr('Swan Lake Standalone Lake Villa', 'فيلا مستقلة بسوان ليك على البحيرة'),
                    price: tr('34,500,000 EGP', '34,500,000 ج.م'),
                    meta: tr('Hassan Allam • New Cairo • Dec 15, 2024', 'حسن علام • القاهرة الجديدة • 15 ديسمبر 2024'),
                    status: tr('Pending Notary Authentication', 'بانتظار توثيق الشهر العقاري'),
                    actions: [
                      tr('Deed Docs', 'مستندات الملكية'),
                      tr('Reject', 'رفض'),
                      tr('Approve', 'اعتماد'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _moderationItem(
                    id: '#LST-9850',
                    title: tr('Marassi Chalet C110', 'شاليه مراسي C110'),
                    price: tr('14,200,000 EGP', '14,200,000 ج.م'),
                    meta: tr('Private Individual • North Coast • Dec 16, 2024', 'مالك فردي • الساحل الشمالي • 16 ديسمبر 2024'),
                    status: tr(
                      'Flagged: Missing Real Estate Tax Clearance (Form 14)',
                      'مُنبَّه: نقص شهادة التصرفات العقارية (نموذج 14)',
                    ),
                    isError: true,
                    actions: [
                      tr('Contact Seller', 'التواصل مع البائع'),
                      tr('Operational Hold', 'تعليق عملياتي'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _moderationItem(
                    id: '#LST-9821',
                    title: tr('Cairo Gate Penthouse P802', 'بنتهاوس كايرو جيت P802'),
                    price: tr('16,800,000 EGP', '16,800,000 ج.م'),
                    meta: tr('Emaar Misr • Sheikh Zayed • Dec 12, 2024', 'إعمار مصر • الشيخ زايد • 12 ديسمبر 2024'),
                    status: tr(
                      'Public Listing Active • Verified Title Deed',
                      'إعلان عام نشط • عقد ملكية موثّق',
                    ),
                    isSuccess: true,
                    actions: [tr('View Live Card', 'عرض البطاقة المباشرة')],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tripartite Escrow Ledger
            _panelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.balance, color: AqariColors.secondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('Tripartite Escrow Ledger', 'سجل حساب الضمان الثلاثي'),
                                    style: AqariTypography.headlineSm,
                                  ),
                                  Text(
                                    tr(
                                      'Active buyer deposits & legal escrow holds',
                                      'ودائع المشترين النشطة وتعليقات الضمان القانونية',
                                    ),
                                    style: AqariTypography.bodySm,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('86 Active Escrows', '86 حساب ضمان نشط'),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _escrowLedgerCard(
                    refId: tr('Ref #TR-89241', 'مرجع #TR-89241'),
                    title: tr('Cairo Gate Penthouse P802', 'بنتهاوس كايرو جيت P802'),
                    price: tr('16,800,000 EGP', '16,800,000 ج.م'),
                    details: tr(
                      'Buyer: Eng. Karim El-Sayed • Escrow: 17,220,000 EGP (CIB)',
                      'المشتري: م. كريم السيد • الضمان: 17,220,000 ج.م (CIB)',
                    ),
                    tag1: tr('Funds Cleared', 'تمت تسوية الأموال'),
                    tag2: tr('Disbursement Locked (Hold #HLD-102)', 'الصرف محجوب (تعليق #HLD-102)'),
                    cta: tr('Escrow Dossier', 'ملف الضمان'),
                  ),
                  const SizedBox(height: 10),
                  _escrowLedgerCard(
                    refId: tr('Ref #TR-89104', 'مرجع #TR-89104'),
                    title: tr('Mivida Villa Type A', 'فيلا ميفيدا نموذج A'),
                    price: tr('28,500,000 EGP', '28,500,000 ج.م'),
                    details: tr(
                      'Buyer: Dr. Mona Zaki • Seller: Palm Hills • Officer: Salma Nader',
                      'المشتري: د. منى زكي • البائع: بالم هيلز • المسؤول: سلمى نادر',
                    ),
                    tag1: tr('Swift Verification In Progress', 'جارٍ التحقق من سويفت'),
                    tag2: tr('Contract Drafted', 'تمت صياغة العقد'),
                    cta: tr('Verify Bank Wire', 'تأكيد الحوالة البنكية'),
                  ),
                  const SizedBox(height: 10),
                  _escrowLedgerCard(
                    refId: tr('Ref #TR-89055', 'مرجع #TR-89055'),
                    title: tr('Marassi Ground Chalet', 'شاليه مراسي أرضي'),
                    price: tr('14,200,000 EGP', '14,200,000 ج.م'),
                    details: tr(
                      'Buyer: Tamer Hosny • Escrow: 14,555,000 EGP In CBE',
                      'المشتري: تامر حسني • الضمان: 14,555,000 ج.م بالبنك المركزي',
                    ),
                    tag1: tr('Funds Cleared', 'تمت تسوية الأموال'),
                    tag2: tr('Handover Notary Inspection', 'معاينة التوثيق والتسليم'),
                    cta: tr('Audit Signatures', 'تدقيق التوقيعات'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Platform Commission Schedules
            _panelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'Platform Commission Schedules & Governance',
                      'جداول عمولات المنصة والحوكمة',
                    ),
                    style: AqariTypography.headlineSm,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Last Modified: Nov 14, 2023 by Dr. Sherif El-Gazzar',
                      'آخر تعديل: 14 نوفمبر 2023 بواسطة د. شريف الجزار',
                    ),
                    style: AqariTypography.bodySm,
                  ),
                  const SizedBox(height: 12),
                  _commissionBox(
                    tr('Standard Buyer Fee', 'رسوم المشتري القياسية'),
                    tr('Rule #R-BUY-01', 'قاعدة #R-BUY-01'),
                    '2.50%',
                    tr('of Gross Purchase Price', 'من إجمالي سعر الشراء'),
                  ),
                  const SizedBox(height: 8),
                  _commissionBox(
                    tr('Standard Seller Fee', 'رسوم البائع القياسية'),
                    tr('Rule #R-SEL-01', 'قاعدة #R-SEL-01'),
                    '2.50%',
                    tr('Deducted from Escrow Payout', 'تُخصم من مستحقات البائع بالضمان'),
                  ),
                  const SizedBox(height: 8),
                  _commissionBox(
                    tr('Tier-1 Master Developer Volume Tier', 'شريحة المطورين الكبار فئة 1'),
                    tr('Rule #R-DEV-TIER1', 'قاعدة #R-DEV-TIER1'),
                    '1.75%',
                    tr('Buyer / 1.75% Seller', 'للمشتري / 1.75% للبائع'),
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Platform User & Identity Directory
            _panelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Platform User & Identity Directory', 'دليل مستخدمي المنصة والهويات'),
                    style: AqariTypography.headlineSm,
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_dirTabs.length, (i) {
                        final active = _selectedDirectoryTab == i;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedDirectoryTab = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.primaryContainer
                                  : AqariColors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _dirTabs[i],
                              style: AqariTypography.labelSm.copyWith(
                                color: active
                                    ? Colors.white
                                    : AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _directoryRow(
                    'KE',
                    tr('Eng. Karim El-Sayed', 'م. كريم السيد'),
                    tr('HNW VIP Buyer', 'مشتري كبار الشخصيات'),
                    tr('Verified KYC', 'هوية KYC موثّقة'),
                    tr('2 Active Deals (45.3M EGP)', 'صفقتان نشطتان (45.3م ج.م)'),
                  ),
                  _directoryRow(
                    'EM',
                    tr('Emaar Misr Official', 'إعمار مصر الرسمي'),
                    tr('Tier-1 Master Dev', 'مطور رئيسي فئة 1'),
                    tr('Commercial Reg #8920194', 'سجل تجاري #8920194'),
                    tr('8 Master Compounds (1.4B EGP)', '8 مشروعات كبرى (1.4 مليار ج.م)'),
                  ),
                  _directoryRow(
                    'MZ',
                    tr('Mona Zaki', 'منى زكي'),
                    tr('Private Seller', 'بائع خاص'),
                    tr('Verified Title Deed', 'سند ملكية موثّق'),
                    tr('1 Active Listing (28.5M EGP)', 'إعلان نشط واحد (28.5م ج.م)'),
                  ),
                  _directoryRow(
                    'TM',
                    tr('Tarek Mansour', 'طارق منصور'),
                    tr('Senior Escrow Officer', 'مسؤول ضمان أول'),
                    tr('Internal Staff Cleared', 'موظف داخلي معتمد'),
                    tr('18 Assigned Deals', '18 صفقة مسندة'),
                  ),
                  _directoryRow(
                    'SG',
                    tr('Samir El-Gohary', 'سمير الجوهري'),
                    tr('Broker (Suspended)', 'وسيط (موقوف)'),
                    tr('License Expired', 'الترخيص منتهٍ'),
                    tr('0 Active Deals', '0 صفقات نشطة'),
                    isError: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Closing Staff Workload & Disputes
            _panelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Closing Staff Workload', 'عبء عمل فريق الإغلاق'),
                        style: AqariTypography.headlineSm,
                      ),
                      Text(
                        tr('100% On-Duty', '100% بالخدمة'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AqariColors.tertiaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _staffProgress(
                    tr('Tarek Mansour', 'طارق منصور'),
                    tr('Escrow & Closing Desk • 18 Deals', 'مكتب الضمان والإغلاق • 18 صفقة'),
                    tr('94% SLA', '94% التزام بالوقت'),
                    0.82,
                    AqariColors.primaryContainer,
                  ),
                  const SizedBox(height: 8),
                  _staffProgress(
                    tr('Salma Nader', 'سلمى نادر'),
                    tr('Contract Legal Notary • 14 Deals', 'التوثيق القانوني للعقود • 14 صفقة'),
                    tr('98% SLA', '98% التزام بالوقت'),
                    0.68,
                    AqariColors.secondary,
                  ),
                  const SizedBox(height: 8),
                  _staffProgress(
                    tr('Amr Diab', 'عمرو دياب'),
                    tr('Field Inspection & Snagging • 9 Units', 'المعاينة الميدانية والفحص • 9 وحدات'),
                    tr('91% SLA', '91% التزام بالوقت'),
                    0.48,
                    AqariColors.tertiaryContainer,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Cryptographic Audit Trail
            _panelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Cryptographic Platform Audit Trail', 'سجل التدقيق المشفر للمنصة'),
                    style: AqariTypography.headlineSm,
                  ),
                  Text(
                    tr('Last Chain Hash: 8f9a2e...b410', 'آخر بصمة سلسلة: 8f9a2e...b410'),
                    style: AqariTypography.labelSm,
                  ),
                  const SizedBox(height: 10),
                  _auditItem(
                    '2024-12-16 11:42:08',
                    tr('Dr. Sherif El-Gazzar', 'د. شريف الجزار'),
                    'ESCROW_HOLD_APPLIED',
                    tr('#TR-89241 • CLEARED → FROZEN', '#TR-89241 • مسوّى ← مجمّد'),
                  ),
                  _auditItem(
                    '2024-12-16 09:15:32',
                    tr('Tarek Mansour', 'طارق منصور'),
                    'PROPERTY_APPROVED',
                    tr('#LST-9821 • PENDING → ACTIVE', '#LST-9821 • معلّق ← نشط'),
                  ),
                  _auditItem(
                    '2024-12-15 17:50:11',
                    tr('System Automator', 'مُشغّل النظام الآلي'),
                    'WIRE_RECONCILED',
                    tr('#TR-89241 • 0 → 17,220,000 EGP', '#TR-89241 • 0 ← 17,220,000 ج.م'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildAdminDrawer() {
    final navItems = [
      (tr('Overview', 'نظرة عامة'), Icons.analytics, null, true),
      (tr('Property Moderation', 'مراجعة العقارات'), Icons.gavel, '24', false),
      (tr('Developer Vetting', 'اعتماد المطورين'), Icons.verified, null, false),
      (tr('User Directory', 'دليل المستخدمين'), Icons.group, null, false),
      (tr('Transactions', 'المعاملات'), Icons.payments, null, false),
      (tr('Commissions', 'العمولات'), Icons.tune, null, false),
      (tr('Disputes & Escrow', 'النزاعات وحسابات الضمان'), Icons.balance, null, false),
      (tr('Roles & Staff', 'الأدوار والموظفون'), Icons.badge, null, false),
      (tr('Audit Trails', 'سجلات التدقيق'), Icons.history_edu, null, false),
    ];

    return Drawer(
      backgroundColor: AqariColors.surfaceContainerLow,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AqariColors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.apartment,
                          color: AqariColors.secondaryFixed,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('AQARI', 'عقاري'), style: AqariTypography.headlineSm),
                          Text(
                            tr('ENTERPRISE HQ', 'المقر الرئيسي للمؤسسة'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AqariColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(tr('ADMIN', 'مدير النظام'), style: AqariTypography.labelSm),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: navItems.map((item) {
                  final active = item.$4;
                  return ListTile(
                    selected: active,
                    selectedTileColor: AqariColors.primaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: Icon(
                      item.$2,
                      color: active ? Colors.white : AqariColors.onSurfaceVariant,
                    ),
                    title: Text(
                      item.$1,
                      style: AqariTypography.labelLg.copyWith(
                        color: active ? Colors.white : AqariColors.onSurfaceVariant,
                      ),
                    ),
                    trailing: item.$3 != null
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AqariColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.$3!,
                              style: AqariTypography.labelSm,
                            ),
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('Live Network', 'الشبكة المباشرة'), style: AqariTypography.labelMd),
                        Text(
                          tr('Egypt Node 01 • Active', 'عقدة مصر 01 • نشطة'),
                          style: AqariTypography.bodySm,
                        ),
                      ],
                    ),
                    const CircleAvatar(
                      radius: 5,
                      backgroundColor: AqariColors.tertiaryFixedDim,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionPill(IconData icon, String label, {bool dark = false, Color? bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: dark
            ? AqariColors.primaryContainer
            : (bg ?? AqariColors.surfaceContainerHigh),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: dark ? Colors.white : AqariColors.onSurface,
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

  Widget _kpiTile(
    String label,
    String value,
    String delta,
    String footer,
    IconData icon, {
    Color? bg,
    Color? valueColor,
    bool isDark = false,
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
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelSm.copyWith(
                    color: isDark
                        ? AqariColors.secondaryFixed
                        : AqariColors.outline,
                  ),
                ),
              ),
              Icon(
                icon,
                size: 18,
                color: isDark
                    ? AqariColors.secondaryFixed
                    : (valueColor ?? AqariColors.secondary),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AqariTypography.headlineMd.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? Colors.white
                      : (valueColor ?? AqariColors.primary),
                ),
              ),
              Text(
                delta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AqariTypography.labelSm.copyWith(
                  color: isDark
                      ? AqariColors.tertiaryFixed
                      : AqariColors.onTertiaryContainer,
                ),
              ),
            ],
          ),
          Text(
            footer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AqariTypography.bodySm.copyWith(
              color: isDark
                  ? AqariColors.onPrimaryContainer
                  : AqariColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _panelCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  Widget _escrowPanel(
    String title,
    String amount,
    String sub, {
    bool isError = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isError
            ? AqariColors.errorContainer.withValues(alpha: 0.35)
            : AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AqariTypography.labelSm.copyWith(
              color: isError ? AqariColors.onErrorContainer : AqariColors.outline,
            ),
          ),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AqariTypography.labelLg.copyWith(
              fontWeight: FontWeight.w700,
              color: isError ? AqariColors.error : AqariColors.primary,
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

  Widget _moderationItem({
    required String id,
    required String title,
    required String price,
    required String meta,
    required String status,
    bool isError = false,
    bool isSuccess = false,
    required List<String> actions,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError
            ? AqariColors.errorContainer.withValues(alpha: 0.25)
            : AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isError
                      ? AqariColors.errorContainer
                      : AqariColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(id, style: AqariTypography.labelSm),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelLg,
                ),
              ),
              Text(
                price,
                style: AqariTypography.labelMd.copyWith(
                  color: AqariColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(meta, style: AqariTypography.bodySm),
          const SizedBox(height: 6),
          Text(
            status,
            style: AqariTypography.labelSm.copyWith(
              color: isError
                  ? AqariColors.onErrorContainer
                  : (isSuccess
                      ? AqariColors.onTertiaryContainer
                      : AqariColors.onSecondaryContainer),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: actions.map((a) {
              final dark = a == tr('Approve', 'اعتماد');
              final red = a == tr('Reject', 'رفض') || a == tr('Operational Hold', 'تعليق عملياتي');
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: dark
                      ? AqariColors.primaryContainer
                      : (red
                          ? AqariColors.errorContainer
                          : AqariColors.surfaceContainerHigh),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  a,
                  style: AqariTypography.labelSm.copyWith(
                    color: dark
                        ? Colors.white
                        : (red
                            ? AqariColors.onErrorContainer
                            : AqariColors.onSurface),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _escrowLedgerCard({
    required String refId,
    required String title,
    required String price,
    required String details,
    required String tag1,
    required String tag2,
    required String cta,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AqariColors.primaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  refId,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AqariTypography.labelLg,
                ),
              ),
              Text(
                price,
                style: AqariTypography.labelMd.copyWith(
                  color: AqariColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(details, style: AqariTypography.bodySm),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AqariColors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  tag1,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AqariColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(tag2, style: AqariTypography.labelSm),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(cta, style: AqariTypography.labelSm),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _commissionBox(
    String title,
    String ruleId,
    String rate,
    String subtitle, {
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AqariTypography.labelMd),
                Text(
                  '$ruleId • $subtitle',
                  style: AqariTypography.bodySm,
                ),
              ],
            ),
          ),
          Text(
            rate,
            style: AqariTypography.headlineMd.copyWith(
              fontWeight: FontWeight.w700,
              color: highlight ? AqariColors.secondary : AqariColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _directoryRow(
    String initials,
    String name,
    String role,
    String kyc,
    String volume, {
    bool isError = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: isError
                ? AqariColors.errorContainer
                : AqariColors.primaryContainer,
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color:
                    isError ? AqariColors.onErrorContainer : AqariColors.secondaryFixed,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AqariTypography.labelMd),
                Text('$role • $kyc', style: AqariTypography.bodySm),
              ],
            ),
          ),
          Text(
            volume,
            style: AqariTypography.labelSm.copyWith(
              color: isError ? AqariColors.outline : AqariColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _staffProgress(
    String name,
    String role,
    String sla,
    double pct,
    Color color,
  ) {
    return Container(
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
              Text(name, style: AqariTypography.labelLg),
              Text(
                sla,
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onTertiaryContainer,
                ),
              ),
            ],
          ),
          Text(role, style: AqariTypography.bodySm),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: pct,
            backgroundColor: AqariColors.surfaceContainerHighest,
            color: color,
            minHeight: 7,
            borderRadius: BorderRadius.circular(999),
          ),
        ],
      ),
    );
  }

  Widget _auditItem(String time, String actor, String action, String detail) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(actor, style: AqariTypography.labelMd),
                Text(time, style: AqariTypography.labelSm),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '$action • $detail',
              style: AqariTypography.bodySm,
            ),
          ],
        ),
      ),
    );
  }
}
