import 'package:flutter/material.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class DeveloperDashboardScreen extends StatefulWidget {
  const DeveloperDashboardScreen({super.key});

  @override
  State<DeveloperDashboardScreen> createState() =>
      _DeveloperDashboardScreenState();
}

class _DeveloperDashboardScreenState extends State<DeveloperDashboardScreen> {
  String _projectFilter = 'All';
  String _drawerSection = 'Overview';

  String _drawerSectionLabel(String key) {
    switch (key) {
      case 'Overview':
        return tr('Overview', 'نظرة عامة');
      case 'Portfolio & Inventory':
        return tr('Portfolio & Inventory', 'المحفظة والمخزون');
      case 'Actions & Sales':
        return tr('Actions & Sales', 'الإجراءات والمبيعات');
      case 'Intelligence & System':
        return tr('Intelligence & System', 'الذكاء التحليلي والنظام');
      default:
        return key;
    }
  }

  void _openQuickAddUnitModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: const BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AqariColors.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                tr('Quick-Add Portfolio Unit', 'إضافة سريعة لوحدة جديدة'),
                style: AqariTypography.headlineSm.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr(
                  'Publish an approved Emaar Misr unit directly into AQARI live inventory.',
                  'انشر وحدة معتمدة من إعمار مصر مباشرة إلى مخزون عقاري المباشر.',
                ),
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: '#EMA-MIV-V209',
                decoration: InputDecoration(
                  labelText: tr('Unit Code', 'كود الوحدة'),
                  filled: true,
                  fillColor: AqariColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: tr('24,900,000 EGP', '24,900,000 ج.م'),
                decoration: InputDecoration(
                  labelText: tr('Asking Price', 'السعر المطلوب'),
                  filled: true,
                  fillColor: AqariColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.primaryContainer,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          tr(
                            'Unit #EMA-MIV-V209 staged for QA audit.',
                            'تم تجهيز الوحدة #EMA-MIV-V209 للمراجعة والجودة.',
                          ),
                        ),
                      ),
                    );
                  },
                  child: Text(tr('Publish Unit to Inventory', 'نشر الوحدة بالمخزون')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> projects = [
      {
        'name': tr('Mivida Master Community', 'مجتمع ميفيدا الرئيسي'),
        'location': tr('New Cairo • 5th Settlement', 'القاهرة الجديدة • التجمع الخامس'),
        'status': 'Delivered',
        'statusLabel': tr('Delivered', 'تم التسليم'),
        'units': tr('420 Total • 385 Sold • 35 Avail', '420 إجمالي • 385 مباعة • 35 متاحة'),
        'progress': '92%',
        'progressVal': '0.92',
      },
      {
        'name': tr('Cairo Gate Urban Living', 'كايرو جيت للمعيشة العصرية'),
        'location': tr('Sheikh Zayed • West Cairo', 'الشيخ زايد • غرب القاهرة'),
        'status': 'Under Construction',
        'statusLabel': tr('Under Construction', 'قيد الإنشاء'),
        'units': tr('310 Total • 240 Sold • 70 Avail', '310 إجمالي • 240 مباعة • 70 متاحة'),
        'progress': '65%',
        'progressVal': '0.65',
      },
      {
        'name': tr('Marassi Redefining Coastal', 'مراسي الساحلي'),
        'location': tr('Sidi Abdel Rahman • North Coast', 'سيدي عبد الرحمن • الساحل الشمالي'),
        'status': 'Delivered',
        'statusLabel': tr('Delivered', 'تم التسليم'),
        'units': tr('510 Total • 440 Sold • 70 Avail', '510 إجمالي • 440 مباعة • 70 متاحة'),
        'progress': '88%',
        'progressVal': '0.88',
      },
    ];

    final filteredProjects = projects.where((p) {
      if (_projectFilter == 'All') return true;
      return p['status'] == _projectFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AqariColors.surface,
      drawer: _buildDeveloperDrawer(context),
      appBar: AppBar(
        backgroundColor: AqariColors.surface,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Developer Portal', 'بوابة المطور العقاري'),
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                Text(
                  tr('Emaar Misr Developments', 'إعمار مصر للتطوير العقاري'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openQuickAddUnitModal,
            icon: const Icon(
              Icons.add_box_outlined,
              color: AqariColors.primaryContainer,
            ),
            tooltip: tr('Quick Add Unit', 'إضافة وحدة سريعة'),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.close,
              color: AqariColors.onSurfaceVariant,
            ),
            tooltip: tr('Back to Gallery', 'العودة'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting & Tier Badge
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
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
                          color: AqariColors.emeraldBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified,
                              size: 13,
                              color: AqariColors.emeraldText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tr('Verified Tier-1 Developer', 'مطور معتمد - فئة 1'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.emeraldText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        tr('Q4 2024 Portfolio Overview', 'نظرة عامة لمحفظة ر4 2024'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AqariAppState.instance.greetingWithName(
                      tr(
                        'Emaar Misr Developments',
                        'إعمار مصر للتطوير العقاري',
                      ),
                    ),
                    style: AqariTypography.headlineMd.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Active Workspace: ${_drawerSectionLabel(_drawerSection)} • Live inventory & tripartite pipeline metrics.',
                      'مساحة العمل النشطة: ${_drawerSectionLabel(_drawerSection)} • مؤشرات المخزون والصفقات الثلاثية المباشرة.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 7 KPI Cards Grid (2 columns + highlighted full-width Offer KPI)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.7,
              children: [
                _DevKpiCard(
                  label: tr('Master Compounds', 'المشروعات الرئيسية'),
                  value: tr('8 Master', '8 مشروعات'),
                  delta: tr('All Active', 'جميعها نشطة'),
                  icon: Icons.domain,
                ),
                _DevKpiCard(
                  label: tr('Total Inventory', 'إجمالي المخزون'),
                  value: tr('1,240 Units', '1,240 وحدة'),
                  delta: tr('+4.2% YoY', '+4.2% سنوياً'),
                  icon: Icons.apartment,
                ),
                _DevKpiCard(
                  label: tr('Units Sold', 'الوحدات المباعة'),
                  value: tr('892 Units', '892 وحدة'),
                  delta: tr('71.9% Sold', '71.9% مباعة'),
                  icon: Icons.sell_outlined,
                ),
                _DevKpiCard(
                  label: tr('Under Contract', 'قيد التعاقد'),
                  value: tr('264 Units', '264 وحدة'),
                  delta: tr('Escrow Tracked', 'بمتابعة الضمان'),
                  icon: Icons.assignment_turned_in_outlined,
                ),
                _DevKpiCard(
                  label: tr('Available Inventory', 'المخزون المتاح'),
                  value: tr('84 Units', '84 وحدة'),
                  delta: tr('Ready & Off-Plan', 'جاهز وتحت الإنشاء'),
                  icon: Icons.key_outlined,
                ),
                _DevKpiCard(
                  label: tr('VIP Viewing Appts', 'مواعيد معاينات VIP'),
                  value: tr('19 Appts', '19 موعداً'),
                  delta: tr('This Week', 'هذا الأسبوع'),
                  icon: Icons.event_available,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('TRIPARTITE PURCHASE OFFERS', 'عروض الشراء الثلاثية'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondaryFixed,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tr('12 Offers / EGP 218M', '12 عرضاً / 218 مليون ج.م'),
                        style: AqariTypography.headlineMd.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AqariColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _openQuickAddUnitModal,
                    child: Text(tr('Add Unit', 'إضافة وحدة')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Projects Overview + Filter Tabs
            Text(
              tr('Projects Overview', 'نظرة عامة على المشروعات'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterTabChip(
                    label: tr('All Projects (8)', 'كل المشروعات (8)'),
                    selected: _projectFilter == 'All',
                    onTap: () => setState(() => _projectFilter = 'All'),
                  ),
                  const SizedBox(width: 8),
                  _FilterTabChip(
                    label: tr('Under Construction (5)', 'قيد الإنشاء (5)'),
                    selected: _projectFilter == 'Under Construction',
                    onTap: () =>
                        setState(() => _projectFilter = 'Under Construction'),
                  ),
                  const SizedBox(width: 8),
                  _FilterTabChip(
                    label: tr('Delivered (3)', 'تم تسليمها (3)'),
                    selected: _projectFilter == 'Delivered',
                    onTap: () => setState(() => _projectFilter = 'Delivered'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...filteredProjects.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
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
                          Expanded(
                            child: Text(
                              p['name']!,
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
                              color: p['status'] == 'Delivered'
                                  ? AqariColors.emeraldBg
                                  : AqariColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              p['statusLabel']!,
                              style: AqariTypography.labelSm.copyWith(
                                color: p['status'] == 'Delivered'
                                    ? AqariColors.emeraldText
                                    : AqariColors.onSecondaryFixed,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p['location']!,
                        style: AqariTypography.bodySm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            p['units']!,
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.primary,
                            ),
                          ),
                          Text(
                            tr(
                              'Absorption ${p['progress']!}',
                              'نسبة الاستيعاب ${p['progress']!}',
                            ),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: double.parse(p['progressVal']!),
                          minHeight: 6,
                          backgroundColor: AqariColors.surfaceContainerHigh,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AqariColors.primaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Unit Management Inventory (5 unit rows)
            Text(
              tr('Unit Management Inventory', 'إدارة مخزون الوحدات'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _UnitRowTile(
                    code: '#EMA-MIV-V204',
                    title: tr('Standalone Garden Villa • Mivida', 'فيلا مستقلة بحديقة • ميفيدا'),
                    price: '28,500,000 ${tr('EGP', 'ج.م')}',
                    status: tr('Available', 'متاح'),
                  ),
                  const Divider(height: 1),
                  _UnitRowTile(
                    code: '#EMA-CG-P802',
                    title: tr('Sky Penthouse • Cairo Gate', 'سكاي بنتهاوس • كايرو جيت'),
                    price: '16,800,000 ${tr('EGP', 'ج.م')}',
                    status: tr('Reserved', 'محجوز'),
                  ),
                  const Divider(height: 1),
                  _UnitRowTile(
                    code: '#EMA-MAR-C110',
                    title: tr('Marina Chalet • Marassi', 'شاليه مارينا • مراسي'),
                    price: '14,200,000 ${tr('EGP', 'ج.م')}',
                    status: tr('Under Contract', 'قيد التعاقد'),
                  ),
                  const Divider(height: 1),
                  _UnitRowTile(
                    code: '#EMA-MIV-TH09',
                    title: tr('Lake Townhouse • Mivida', 'تاون هاوس بالبحيرة • ميفيدا'),
                    price: '19,400,000 ${tr('EGP', 'ج.م')}',
                    status: tr('Sold', 'مباع'),
                  ),
                  const Divider(height: 1),
                  _UnitRowTile(
                    code: '#EMA-CG-A304',
                    title: tr('Park Apartment • Cairo Gate', 'شقة بارك • كايرو جيت'),
                    price: '11,200,000 ${tr('EGP', 'ج.م')}',
                    status: tr('Available', 'متاح'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Viewing Requests & Tripartite Purchase Requests
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Viewing Requests', 'طلبات المعاينة'),
                  style: AqariTypography.headlineSm.copyWith(
                    color: AqariColors.primary,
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
                    tr('19 In Queue', '19 في الانتظار'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.onSecondaryFixed,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _QueueItemRow(
                    name: tr('Dr. Tarek Mansour', 'د. طارق منصور'),
                    detail: tr('Mivida V204 • Tomorrow, 11:00 AM', 'ميفيدا V204 • غداً، 11:00 ص'),
                    badge: tr('Confirmed', 'مؤكد'),
                  ),
                  const Divider(height: 18),
                  _QueueItemRow(
                    name: tr('Eng. Karim El-Sayed', 'م. كريم السيد'),
                    detail: tr('Cairo Gate P802 • Thu, 3:30 PM', 'كايرو جيت P802 • الخميس، 3:30 م'),
                    badge: tr('VIP Tour', 'جولة VIP'),
                  ),
                  const Divider(height: 18),
                  _QueueItemRow(
                    name: tr('Laila Rostom', 'ليلى رستم'),
                    detail: tr('Marassi C110 • Sat, 1:00 PM', 'مراسي C110 • السبت، 1:00 م'),
                    badge: tr('Pending', 'معلّق'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Purchase Requests (Tripartite)', 'طلبات الشراء (الثلاثية)'),
                  style: AqariTypography.headlineSm.copyWith(
                    color: AqariColors.primary,
                    fontSize: 17,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr('12 In Progress', '12 قيد التنفيذ'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.secondaryFixed,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _QueueItemRow(
                    name: '16,800,000 ${tr('EGP', 'ج.م')} • #PR-89241',
                    detail: tr('Cairo Gate P802 • Escrow Audit Active', 'كايرو جيت P802 • تدقيق الضمان نشط'),
                    badge: tr('Stage 3', 'المرحلة 3'),
                  ),
                  const Divider(height: 18),
                  _QueueItemRow(
                    name: '14,200,000 ${tr('EGP', 'ج.م')} • #PR-89104',
                    detail: tr('Marassi C110 • Contract Drafting', 'مراسي C110 • صياغة العقد'),
                    badge: tr('Stage 2', 'المرحلة 2'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Developer Intelligence (3 analytics cards)
            Text(
              tr('Developer Intelligence', 'الذكاء التحليلي للمطور'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            const SizedBox(height: 10),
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
                      Text(
                        tr('Inquiries vs Visits (Jul–Dec)', 'الاستفسارات مقابل الزيارات (يوليو–ديسمبر)'),
                        style: AqariTypography.labelLg.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                      Text(
                        tr('+24.6% vs Q3', '+24.6% مقارنة بالربع الثالث'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.emeraldText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _MiniBar(month: tr('Jul', 'يول'), heightFactor: 0.45),
                      _MiniBar(month: tr('Aug', 'أغس'), heightFactor: 0.58),
                      _MiniBar(month: tr('Sep', 'سبت'), heightFactor: 0.62),
                      _MiniBar(month: tr('Oct', 'أكت'), heightFactor: 0.78),
                      _MiniBar(month: tr('Nov', 'نوف'), heightFactor: 0.88),
                      _MiniBar(month: tr('Dec', 'ديس'), heightFactor: 1.0, active: true),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    tr('Inventory Absorption Split', 'توزيع استيعاب المخزون'),
                    style: AqariTypography.labelLg.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      '71% Absorbed • 22% Under Contract • 7% Available',
                      '71% مستوعب • 22% قيد التعاقد • 7% متاح',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 71,
                          child: Container(
                            height: 8,
                            color: AqariColors.primaryContainer,
                          ),
                        ),
                        Expanded(
                          flex: 22,
                          child: Container(
                            height: 8,
                            color: AqariColors.secondary,
                          ),
                        ),
                        Expanded(
                          flex: 7,
                          child: Container(
                            height: 8,
                            color: AqariColors.outlineVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 24),
                  Text(
                    tr('Demand by Typology', 'الطلب حسب نوع الوحدة'),
                    style: AqariTypography.labelLg.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Villas 35% • Penthouses 25% • Chalets 20% • Apartments 20%',
                      'فيلات 35% • بنتهاوس 25% • شاليهات 20% • شقق 20%',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Legal & Statutory Standing
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AqariColors.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user,
                    color: AqariColors.emeraldText,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Legal & Statutory Standing', 'الوضع القانوني والتنظيمي'),
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                        Text(
                          tr(
                            'Reg #8920194 • NUCA & Real Estate Registry Compliant',
                            'سجل #8920194 • متوافق مع هيئة المجتمعات العمرانية والسجل العقاري',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.emeraldBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tr('ACTIVE LICENSE', 'ترخيص سارٍ'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.emeraldText,
                      ),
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

  Drawer _buildDeveloperDrawer(BuildContext context) {
    final sections = [
      'Overview',
      'Portfolio & Inventory',
      'Actions & Sales',
      'Intelligence & System',
    ];
    return Drawer(
      backgroundColor: AqariColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('AQARI DEVELOPER', 'عقاري للمطورين'),
                        style: AqariTypography.labelLg.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                      Text(
                        tr('Enterprise Workspace', 'مساحة عمل الشركات'),
                        style: AqariTypography.bodySm.copyWith(
                          color: AqariColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            ...sections.map(
              (s) => ListTile(
                selected: _drawerSection == s,
                selectedTileColor: AqariColors.secondaryContainer.withValues(
                  alpha: 0.4,
                ),
                leading: Icon(
                  s == 'Overview'
                      ? Icons.dashboard_outlined
                      : s.contains('Portfolio')
                          ? Icons.apartment_outlined
                          : s.contains('Actions')
                              ? Icons.handshake_outlined
                              : Icons.insights_outlined,
                  color: AqariColors.primaryContainer,
                ),
                title: Text(
                  _drawerSectionLabel(s),
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                ),
                onTap: () {
                  setState(() => _drawerSection = s);
                  Navigator.of(context).pop();
                },
              ),
            ),
            const Spacer(),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: AqariColors.primaryContainer,
                    child: Icon(
                      Icons.business,
                      color: AqariColors.secondaryFixed,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Emaar Misr', 'إعمار مصر'),
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                        Text(
                          tr('Verified Tier-1 Partner', 'شريك مطور معتمد - فئة 1'),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.emeraldText,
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
    );
  }
}

class _DevKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String delta;
  final IconData icon;

  const _DevKpiCard({
    required this.label,
    required this.value,
    required this.delta,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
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
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 16, color: AqariColors.secondary),
            ],
          ),
          Text(
            value,
            style: AqariTypography.headlineSm.copyWith(
              color: AqariColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          Text(
            delta,
            style: AqariTypography.labelSm.copyWith(
              color: AqariColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AqariColors.primaryContainer
              : AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AqariTypography.labelMd.copyWith(
            color: selected ? Colors.white : AqariColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _UnitRowTile extends StatelessWidget {
  final String code;
  final String title;
  final String price;
  final String status;

  const _UnitRowTile({
    required this.code,
    required this.title,
    required this.price,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final bool available = status == tr('Available', 'متاح');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  code,
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: AqariTypography.labelMd.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: available
                      ? AqariColors.emeraldBg
                      : AqariColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status,
                  style: AqariTypography.labelSm.copyWith(
                    color: available
                        ? AqariColors.emeraldText
                        : AqariColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QueueItemRow extends StatelessWidget {
  final String name;
  final String detail;
  final String badge;

  const _QueueItemRow({
    required this.name,
    required this.detail,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AqariTypography.labelLg.copyWith(
                  color: AqariColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: AqariTypography.bodySm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            badge,
            style: AqariTypography.labelSm.copyWith(
              color: AqariColors.secondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniBar extends StatelessWidget {
  final String month;
  final double heightFactor;
  final bool active;

  const _MiniBar({
    required this.month,
    required this.heightFactor,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 54 * heightFactor,
          decoration: BoxDecoration(
            color: active
                ? AqariColors.secondary
                : AqariColors.primaryContainer.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          month,
          style: AqariTypography.labelSm.copyWith(
            color: AqariColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
