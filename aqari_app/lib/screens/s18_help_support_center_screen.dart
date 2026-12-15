import 'package:flutter/material.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class HelpSupportCenterScreen extends StatefulWidget {
  const HelpSupportCenterScreen({super.key});

  @override
  State<HelpSupportCenterScreen> createState() =>
      _HelpSupportCenterScreenState();
}

class _HelpSupportCenterScreenState extends State<HelpSupportCenterScreen> {
  int _activeTab = 0; // 0 = FAQ & Guides, 1 = Submit Ticket, 2 = My Requests
  final Set<int> _expandedFaqs = {0};
  String _ticketCategory = 'Purchase & Bank Transfer Inquiry';
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _subjectCtrl = TextEditingController(
    text: 'Transaction #PR-89241 Swift Transfer Reference',
  );
  final TextEditingController _assetCtrl = TextEditingController(
    text: 'Lakeview Townhouse Residence (#PR-89241)',
  );
  final TextEditingController _detailsCtrl = TextEditingController(
    text:
        'Our bank initiated the second tranche Swift wire transfer under reference #SW-89211 to the AQARI tripartite escrow account. Kindly verify swift clearance status with Cairo National Bank desk.',
  );

  @override
  void dispose() {
    _searchCtrl.dispose();
    _subjectCtrl.dispose();
    _assetCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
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
          tr('Help & Support Center', 'مركز المساعدة والدعم'),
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
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AqariColors.secondaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified,
                    size: 14,
                    color: AqariColors.onSecondaryFixed,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    tr(
                      'AQARI CLIENT CONCIERGE & CARE',
                      'خدمة ورعاية عملاء عقاري',
                    ),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.onSecondaryFixed,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              tr('How Can We Assist You?', 'كيف يمكننا مساعدتك؟'),
              style: AqariTypography.headlineLg.copyWith(
                color: AqariColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Search our curated knowledge base, track your active inquiries, or connect with our specialized real estate support advisors.',
                'ابحث في قاعدة المعرفة أو تتبع طلباتك النشطة أو تواصل مع مستشاري الدعم العقاري المتخصصين.',
              ),
              style: AqariTypography.bodyMd.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),

            // Search Bar
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.search,
                    color: AqariColors.outline,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: tr(
                          'Search help topics, legal guidance, escrow...',
                          'ابحث في مواضيع المساعدة والإرشادات والضمان...',
                        ),
                        hintStyle: AqariTypography.bodySm.copyWith(
                          color: AqariColors.outline,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.tune,
                      size: 18,
                      color: AqariColors.outline,
                    ),
                    onPressed: () => _searchCtrl.clear(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Quick Help Chips
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _QuickHelpPill(
                    icon: Icons.account_balance_wallet_outlined,
                    label: tr('Escrow & Transfer', 'الضمان والتحويل'),
                  ),
                  const SizedBox(width: 8),
                  _QuickHelpPill(
                    icon: Icons.calendar_month_outlined,
                    label: tr('Viewing Schedule', 'جدول المعاينات'),
                  ),
                  const SizedBox(width: 8),
                  _QuickHelpPill(
                    icon: Icons.verified_user_outlined,
                    label: tr('Listing Verification', 'توثيق الإعلانات'),
                  ),
                  const SizedBox(width: 8),
                  _QuickHelpPill(
                    icon: Icons.shield_outlined,
                    label: tr('Account Security', 'أمان الحساب'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3-Tab Switcher
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  _TabSwitchBtn(
                    label: tr('FAQ & Guides', 'الأسئلة الشائعة'),
                    active: _activeTab == 0,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                  _TabSwitchBtn(
                    label: tr('Submit Ticket', 'إرسال تذكرة'),
                    active: _activeTab == 1,
                    onTap: () => setState(() => _activeTab = 1),
                  ),
                  _TabSwitchBtn(
                    label: tr('My Requests', 'طلباتي'),
                    badge: '1',
                    active: _activeTab == 2,
                    onTap: () => setState(() => _activeTab = 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            if (_activeTab == 0) _buildFaqPanel(),
            if (_activeTab == 1) _buildTicketPanel(),
            if (_activeTab == 2) _buildRequestsPanel(),

            const SizedBox(height: 24),
            // Trust Footer
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AqariColors.surfaceContainerHigh,
                    child: const Icon(
                      Icons.security,
                      color: AqariColors.secondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'AQARI VIP CONCIERGE • 24/7 OPERATIONAL DESK',
                      'خدمة كبار عملاء عقاري • دعم على مدار الساعة',
                    ),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Governed by the Egyptian Real Estate Consumer Protection Standard & Central Bank Tripartite Escrow Protocol.',
                      'خاضع لمعايير حماية المستهلك العقاري المصري وبروتوكول حساب الضمان المصرفي.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqPanel() {
    final categories = [
      {
        'icon': Icons.person_outline,
        'title': tr('Account', 'الحساب'),
        'sub': tr('KYC & Identity', 'التوثيق والهوية'),
      },
      {
        'icon': Icons.insights,
        'title': tr('AI Valuation', 'التقييم الذكي'),
        'sub': tr('Forecast models', 'نماذج التوقع'),
      },
      {
        'icon': Icons.apartment,
        'title': tr('Listings', 'الإعلانات'),
        'sub': tr('Publish & vetting', 'النشر والمراجعة'),
      },
      {
        'icon': Icons.event_seat,
        'title': tr('Viewings', 'المعاينات'),
        'sub': tr('VIP tours & access', 'جولات VIP وتصاريح'),
      },
      {
        'icon': Icons.security,
        'title': tr('Escrow Safe', 'حماية الضمان'),
        'sub': tr('Central bank vault', 'حساب ضمان بنكي'),
      },
      {
        'icon': Icons.description,
        'title': tr('Contracts', 'العقود'),
        'sub': tr('Legal deeds & sign', 'العقود والتوقيع'),
      },
      {
        'icon': Icons.account_balance,
        'title': tr('Bank Swift', 'التحويل البنكي'),
        'sub': tr('Fees & currency', 'الرسوم والعملات'),
      },
      {
        'icon': Icons.vpn_key_outlined,
        'title': tr('Security', 'الأمان'),
        'sub': tr('Privacy & 2FA', 'الخصوصية والتحقق'),
      },
    ];

    final faqs = [
      {
        'q': tr(
          'How does AQARI protect my purchase funds during an escrow transaction?',
          'كيف تحمي عقاري أموال الشراء الخاصة بي أثناء معاملة الضمان؟',
        ),
        'a': tr(
          'All transaction earnest deposits are held in a regulated central bank-compliant escrow account under tripartite protocol #PR-89241 until legal deeds and ownership verification are officially executed.',
          'تُحفظ جميع مبالغ الجدية في حساب ضمان بنكي منظم وفق البروتوكول الثلاثي #PR-89241 حتى إتمام التحقق من الملكية وتوقيع العقود رسمياً.',
        ),
      },
      {
        'q': tr(
          'Can I reschedule an approved VIP property viewing?',
          'هل يمكنني إعادة جدولة موعد معاينة خاصة تمت الموافقة عليه؟',
        ),
        'a': tr(
          'Yes. You can reschedule viewings up to 4 hours prior directly from your Viewing Schedule or by alerting your assigned client concierge advisor.',
          'نعم، يمكنك تعديل موعد المعاينة قبل الموعد بـ 4 ساعات مباشرة من جدول المعاينات أو عبر مستشار العملاء المخصص لك.',
        ),
      },
      {
        'q': tr(
          'What documents are required to list a luxury villa?',
          'ما المستندات المطلوبة لإدراج فيلا للبيع على عقاري؟',
        ),
        'a': tr(
          'Sellers must submit a notarized original title deed, official national ID / passport copy, compound maintenance clearance certificate, and authorized broker representation mandate.',
          'يجب تقديم سند الملكية الموثق وصورة البطاقة الشخصية أو جواز السفر وشهادة خلو مستحقات الصيانة من الكمبوند.',
        ),
      },
      {
        'q': tr(
          'How are AQARI AI price predictions calculated?',
          'كيف يتم حساب توقعات الأسعار بالذكاء الاصطناعي في عقاري؟',
        ),
        'a': tr(
          'Our valuation models synthesize historical land registries in New Cairo, Sheikh Zayed, and North Coast with compound absorption velocity, inflation metrics, and verified developer delivery records.',
          'تحلل نماذج التقييم سجلات الأسعار التاريخية في القاهرة الجديدة والشيخ زايد والساحل الشمالي مع معدلات الطلب والتسليم الموثقة.',
        ),
      },
      {
        'q': tr(
          'What is the commission structure for buyers and sellers?',
          'ما هي هيكلية العمولة للمشترين والبائعين؟',
        ),
        'a': tr(
          'AQARI operates on a transparent, regulated tier structure. Primary developer acquisitions feature 0% buyer commission, while curated resale advisory entails a capped fee disclosed in your digital term sheet.',
          'تعمل عقاري بشفافية كاملة: المبيعات المباشرة من المطورين بعمولة 0% على المشتري، أما إعادة البيع فتكون برسوم واضحة ومحددة مسبقاً في العقد.',
        ),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Browse by Category', 'تصفح حسب التصنيف'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            Text(
              tr('8 CURATED AREAS', '8 أقسام متخصصة'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.25,
          ),
          itemBuilder: (_, i) {
            final c = categories[i];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      c['icon'] as IconData,
                      size: 18,
                      color: AqariColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          c['title'] as String,
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.primary,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          c['sub'] as String,
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Frequently Asked Questions', 'الأسئلة الأكثر شيوعاً'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            Text(
              tr('Updated daily', 'تحديث يومي'),
              style: AqariTypography.bodySm.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(faqs.length, (idx) {
          final expanded = _expandedFaqs.contains(idx);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() {
                    if (expanded) {
                      _expandedFaqs.remove(idx);
                    } else {
                      _expandedFaqs.add(idx);
                    }
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            faqs[idx]['q']!,
                            style: AqariTypography.labelLg.copyWith(
                              color: AqariColors.primary,
                            ),
                          ),
                        ),
                        Icon(
                          expanded ? Icons.expand_less : Icons.expand_more,
                          color: expanded
                              ? AqariColors.secondary
                              : AqariColors.outline,
                        ),
                      ],
                    ),
                  ),
                ),
                if (expanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        faqs[idx]['a']!,
                        style: AqariTypography.bodySm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Specialized Advisory Channels', 'قنوات الاستشارة المتخصصة'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            Text(
              tr('PRIORITY', 'أولوية قصوى'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _AdvisoryTile(
          icon: Icons.confirmation_number_outlined,
          title: tr('Submit a Support Ticket', 'إرسال تذكرة دعم'),
          subtitle: tr(
            'Priority routing to dedicated advisory team',
            'تحويل فوري إلى فريق الاستشارات المتخصص',
          ),
          iconBg: AqariColors.primaryContainer,
          iconColor: Colors.white,
          onTap: () => setState(() => _activeTab = 1),
        ),
        const SizedBox(height: 10),
        _AdvisoryTile(
          icon: Icons.support_agent,
          title: tr('Concierge Private Desk', 'مكتب كبار العملاء'),
          subtitle: tr(
            'Direct liaison for verified luxury investors',
            'تواصل مباشر للمستثمرين والمشترين الموثقين',
          ),
          badge: tr('VIP', 'كبار العملاء'),
          iconBg: AqariColors.secondaryContainer,
          iconColor: AqariColors.onSecondaryFixed,
          onTap: () => setState(() => _activeTab = 2),
        ),
        const SizedBox(height: 10),
        _AdvisoryTile(
          icon: Icons.flag_outlined,
          title: tr('Report Listing Discrepancy', 'الإبلاغ عن بيانات غير دقيقة'),
          subtitle: tr(
            'Flag unverified specs, masterplans, or pricing',
            'الإبلاغ عن مواصفات أو أسعار أو مخططات غير مطابقة',
          ),
          iconBg: AqariColors.surfaceContainerHigh,
          iconColor: AqariColors.onSurfaceVariant,
          onTap: () => setState(() => _activeTab = 1),
        ),
        const SizedBox(height: 10),
        _AdvisoryTile(
          icon: Icons.file_open_outlined,
          title: tr('Security & Fraud Incident', 'بلاغ أمان واحتيال'),
          subtitle: tr(
            'Immediate legal and anti-fraud investigation',
            'تحقيق قانوني وأمني فوري لمكافحة الاحتيال',
          ),
          iconBg: AqariColors.errorContainer,
          iconColor: AqariColors.onErrorContainer,
          onTap: () => setState(() => _activeTab = 1),
        ),
      ],
    );
  }

  Widget _buildTicketPanel() {
    final categories = const [
      'Purchase & Bank Transfer Inquiry',
      'Escrow Protocol & Vault Verification',
      'Deed Notarization & Legal Signatures',
      'Private VIP Tour Reschedule',
      'Developer Delivery Dispute',
    ];

    String ticketCatLabel(String c) {
      switch (c) {
        case 'Escrow Protocol & Vault Verification':
          return tr(
            'Escrow Protocol & Vault Verification',
            'بروتوكول الضمان وتوثيق الحساب',
          );
        case 'Deed Notarization & Legal Signatures':
          return tr(
            'Deed Notarization & Legal Signatures',
            'توثيق العقود والتوقيعات القانونية',
          );
        case 'Private VIP Tour Reschedule':
          return tr(
            'Private VIP Tour Reschedule',
            'إعادة جدولة معاينة خاصة',
          );
        case 'Developer Delivery Dispute':
          return tr(
            'Developer Delivery Dispute',
            'نزاع تسليم مع المطور',
          );
        default:
          return tr(
            'Purchase & Bank Transfer Inquiry',
            'استفسار شراء وتحويل بنكي',
          );
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Submit Support Ticket', 'إرسال تذكرة دعم'),
            style: AqariTypography.headlineSm.copyWith(
              color: AqariColors.primary,
            ),
          ),
          Text(
            tr(
              'Avg. VIP response duration: 25 minutes',
              'متوسط زمن الرد: 25 دقيقة',
            ),
            style: AqariTypography.bodySm.copyWith(
              color: AqariColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            tr('Inquiry Classification', 'تصنيف الاستفسار'),
            style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _ticketCategory,
            decoration: InputDecoration(
              filled: true,
              fillColor: AqariColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: categories
                .map(
                  (c) => DropdownMenuItem(
                    value: c,
                    child: Text(ticketCatLabel(c)),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _ticketCategory = v);
            },
          ),
          const SizedBox(height: 12),
          Text(
            tr('Ticket Subject', 'عنوان التذكرة'),
            style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _subjectCtrl,
            decoration: InputDecoration(
              filled: true,
              fillColor: AqariColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              'Related Property Asset (Optional)',
              'العقار المرتبط بالطلب (اختياري)',
            ),
            style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _assetCtrl,
            decoration: InputDecoration(
              filled: true,
              fillColor: AqariColors.surfaceContainerLow,
              suffixIcon: const Icon(
                Icons.villa_outlined,
                color: AqariColors.secondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tr('Inquiry Details', 'تفاصيل الاستفسار'),
            style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _detailsCtrl,
            maxLines: 4,
            decoration: InputDecoration(
              filled: true,
              fillColor: AqariColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_upload_outlined,
                  color: AqariColors.secondary,
                  size: 28,
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Upload deed draft or transfer swift',
                    'ارفع مسودة العقد أو إيصال التحويل البنكي',
                  ),
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                Text(
                  tr(
                    'PDF, JPG, or PNG up to 10MB',
                    'PDF أو JPG أو PNG بحد أقصى 10 ميجابايت',
                  ),
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AqariColors.primaryContainer,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                setState(() => _activeTab = 2);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      tr(
                        'Support Ticket #TK-48210 opened with Treasury & Concierge desk.',
                        'تم فتح تذكرة الدعم #TK-48210 مع مكتب الخزينة وخدمة العملاء.',
                      ),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.send, size: 18),
              label: Text(tr('Submit Support Ticket', 'إرسال التذكرة')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Your Active Inquiries', 'طلباتك النشطة'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AqariColors.secondaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tr('1 Active Case', 'حالة واحدة نشطة'),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onSecondaryFixed,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer.withValues(
                        alpha: 0.55,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tr(
                        'In Progress • Ticket #TK-48209',
                        'قيد المعالجة • تذكرة #TK-48209',
                      ),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onSecondaryFixed,
                      ),
                    ),
                  ),
                  Text(
                    tr('Today, 11:30 AM', 'اليوم، 11:30 ص'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tr(
                  'Bank Swift Transfer Clearance for Swan Lake Villa',
                  'مراجعة التحويل البنكي السريع لفيلا سوان ليك',
                ),
                style: AqariTypography.headlineSm.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr(
                  'Last Update: 35 mins ago by AQARI Treasury Desk',
                  'آخر تحديث: منذ 35 دقيقة بواسطة خزينة عقاري',
                ),
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('Tripartite Escrow Audit', 'مراجعة حساب الضمان'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                        Text(
                          tr('Step 2 of 3', 'الخطوة 2 من 3'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: AqariColors.secondary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: AqariColors.secondary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('Received ✓', 'تم الاستلام ✓'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                        Text(
                          tr('Under Review (Active)', 'قيد المراجعة (نشط)'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                        Text(
                          tr('Resolution Pending', 'بانتظار الاعتماد'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: AqariColors.secondary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(
                              'Advisor Karim El-Sayed (Treasury Lead)',
                              'المستشار كريم السيد (مسؤول الخزينة)',
                            ),
                            style: AqariTypography.labelMd.copyWith(
                              color: AqariColors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr(
                              '"Your Swift reference is logged with our central vault team. Clearance notification is currently undergoing legal ledger stamp."',
                              '"تم تسجيل مرجع التحويل لدى فريق الخزينة المركزي، وجارٍ اعتماد إشعار المقاصة القانوني حالياً."',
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
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickHelpPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _QuickHelpPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AqariColors.secondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
          ),
        ],
      ),
    );
  }
}

class _TabSwitchBtn extends StatelessWidget {
  final String label;
  final String? badge;
  final bool active;
  final VoidCallback onTap;

  const _TabSwitchBtn({
    required this.label,
    required this.active,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AqariColors.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: AqariTypography.labelSm.copyWith(
                  color: active ? Colors.white : AqariColors.onSurfaceVariant,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 5),
                Container(
                  width: 16,
                  height: 16,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AqariColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    badge!,
                    style: AqariTypography.labelSm.copyWith(
                      color: Colors.white,
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AdvisoryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback onTap;

  const _AdvisoryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconBg,
    required this.iconColor,
    required this.onTap,
    this.badge,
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
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                      ),
                      if (badge != null) ...[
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
                            badge!,
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.onSecondaryFixed,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    subtitle,
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AqariColors.outline),
          ],
        ),
      ),
    );
  }
}
