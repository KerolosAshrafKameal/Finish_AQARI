import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class AddPropertyBasicInfoScreen extends StatefulWidget {
  const AddPropertyBasicInfoScreen({super.key});

  @override
  State<AddPropertyBasicInfoScreen> createState() =>
      _AddPropertyBasicInfoScreenState();
}

class _AddPropertyBasicInfoScreenState
    extends State<AddPropertyBasicInfoScreen> {
  String _usage = 'residential';
  String _selectedType = 'apartment';
  String _selectedSeller = 'individual';
  bool _attemptedContinue = false;

  final TextEditingController _titleController = TextEditingController(
    text: tr(
      'Furnished Skyline Suite with Panoramic Garden Views',
      'جناح سكني مفروش بإطلالة بانورامية على الحديقة',
    ),
  );
  final TextEditingController _compoundController = TextEditingController(
    text: tr('Mivida by Emaar', 'ميفيدا من إعمار'),
  );
  final TextEditingController _descController = TextEditingController(
    text: tr(
      "Designed by international consultants, this contemporary apartment features triple-exposure floor-to-ceiling glass, Italian marble floors, integrated smart automation, and an expansive terrace overlooking Mivida's central park.",
      'شقة عصرية بتصميم استشاريين دوليين، تتميز بواجهات زجاجية ثلاثية الاتجاهات من الأرضية للسقف، وأرضيات رخام إيطالي، ونظام تحكم ذكي متكامل، وتراس واسع يطل على الحديقة المركزية لميفيدا.',
    ),
  );

  List<Map<String, dynamic>> get _propertyTypes => [
        {
          'id': 'apartment',
          'title': tr('Apartment', 'شقة'),
          'subtitle': tr('Single-flat unit', 'وحدة سكنية من طابق واحد'),
          'icon': Icons.apartment,
        },
        {
          'id': 'villa',
          'title': tr('Villa', 'فيلا'),
          'subtitle': tr('Private estate & garden', 'منزل مستقل وحديقة خاصة'),
          'icon': Icons.villa,
        },
        {
          'id': 'duplex',
          'title': tr('Duplex', 'دوبلكس'),
          'subtitle': tr('Two-level residence', 'وحدة سكنية من طابقين'),
          'icon': Icons.layers,
        },
        {
          'id': 'studio',
          'title': tr('Studio', 'استوديو'),
          'subtitle': tr('Open-plan pied-à-terre', 'مساحة مفتوحة متكاملة'),
          'icon': Icons.meeting_room,
        },
        {
          'id': 'commercial',
          'title': tr('Office / Retail', 'مكتب / تجاري'),
          'subtitle': tr('Commercial floor', 'وحدة أو طابق تجاري'),
          'icon': Icons.storefront,
        },
        {
          'id': 'other',
          'title': tr('Penthouse / Other', 'بنتهاوس / أخرى'),
          'subtitle': tr('Chalet, rooftop, or land', 'شاليه أو روف أو أرض'),
          'icon': Icons.vpn_key,
        },
      ];

  @override
  void initState() {
    super.initState();
    final draft = AqariAppState.instance.ownerDraft;
    if (draft.editingUnitId != null) {
      if (draft.title.trim().isNotEmpty) {
        _titleController.text =
            AqariAppState.instance.isArabic && draft.titleAr.trim().isNotEmpty
                ? draft.titleAr.trim()
                : draft.title.trim();
      }
      if (draft.district.trim().isNotEmpty) {
        _compoundController.text = draft.district.trim();
      }
      if (draft.description.trim().isNotEmpty) {
        _descController.text = draft.description.trim();
      }
      final t = draft.unitType.toLowerCase();
      if (t.contains('villa') || t.contains('town')) {
        _selectedType = 'villa';
      } else if (t.contains('duplex')) {
        _selectedType = 'duplex';
      } else if (t.contains('studio')) {
        _selectedType = 'studio';
      } else if (t.contains('commercial') || t.contains('office')) {
        _selectedType = 'commercial';
      } else if (t.contains('penthouse') || t.contains('chalet')) {
        _selectedType = 'other';
      } else {
        _selectedType = 'apartment';
      }
      _selectedSeller =
          draft.sellerCapacity.toLowerCase().contains('developer')
              ? 'developer'
              : 'individual';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _compoundController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AqariColors.onSurface),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Text(
              tr('AQARI', 'عقاري'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: AqariColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: AqariColors.secondary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              tr('SELLER HUB', 'مركز البائع'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: AqariColors.secondary,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Brand Watermark & Step Progress Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            width: 40,
                            height: 40,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('NEW LISTING PORTAL', 'بوابة إضافة عقار جديد'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondary,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Text(
                                tr('Step 1 of 5: Basic Overview', 'الخطوة 1 من 5: النظرة الأساسية'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer
                              .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AqariColors.secondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tr('Draft Saved', 'تم حفظ المسودة'),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AqariColors.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title & 20% Progress
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Add Your Property', 'أضف عقارك'),
                        style: AqariTypography.headlineSm.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        '20%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AqariColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Introduce the essence, type, and foundational details of your premium listing.',
                      'قدّم التفاصيل الأساسية ونوع العقار لإعلانك المميز.',
                    ),
                    style: AqariTypography.bodyMd.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(5, (index) {
                      return Expanded(
                        child: Container(
                          height: 6,
                          margin: EdgeInsets.only(right: index < 4 ? 6 : 0),
                          decoration: BoxDecoration(
                            color: index == 0
                                ? AqariColors.secondary
                                : AqariColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // Section 1: Primary Usage Category
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.domain,
                            size: 18,
                            color: AqariColors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tr('Primary Usage Category', 'فئة الاستخدام الرئيسية'),
                            style: AqariTypography.labelLg,
                          ),
                        ],
                      ),
                      Text(
                        tr('REQUIRED', 'مطلوب'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.secondary,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _UsageToggleButton(
                            label: tr('Residential', 'سكني'),
                            icon: Icons.cottage_outlined,
                            isSelected: _usage == 'residential',
                            onTap: () => setState(() => _usage = 'residential'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _UsageToggleButton(
                            label: tr('Commercial', 'تجاري'),
                            icon: Icons.corporate_fare,
                            isSelected: _usage == 'commercial',
                            onTap: () => setState(() => _usage = 'commercial'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Section 2: Property Type Grid
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.apartment,
                            size: 18,
                            color: AqariColors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tr('Property Type', 'نوع العقار'),
                            style: AqariTypography.labelLg,
                          ),
                        ],
                      ),
                      Text(
                        tr('Tap to select archetype', 'اضغط لاختيار النوع'),
                        style: AqariTypography.bodySm,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _propertyTypes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      mainAxisExtent: 112,
                    ),
                    itemBuilder: (context, index) {
                      final item = _propertyTypes[index];
                      final isSelected = _selectedType == item['id'];
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedType = item['id'] as String),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AqariColors.surfaceContainerLow
                                : AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AqariColors.primaryContainer
                                    .withValues(alpha: isSelected ? 0.08 : 0.04),
                                blurRadius: isSelected ? 10 : 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AqariColors.surfaceContainerHigh
                                          : AqariColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      item['icon'] as IconData,
                                      size: 20,
                                      color: isSelected
                                          ? AqariColors.secondary
                                          : AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? AqariColors.primaryContainer
                                          : AqariColors.surfaceContainerHigh,
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            size: 13,
                                            color: AqariColors.onPrimary,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['title'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AqariTypography.labelLg,
                                  ),
                                  Text(
                                    item['subtitle'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AqariTypography.bodySm,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Section 3: Listing Narrative
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Listing Narrative', 'وصف العقار'),
                        style: AqariTypography.headlineSm,
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.verified,
                            size: 14,
                            color: AqariColors.secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tr('High Visibility Fields', 'حقول عالية الظهور'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Property Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: tr('Property Title ', 'عنوان الإعلان '),
                          style: AqariTypography.labelLg,
                          children: const [
                            TextSpan(
                              text: '*',
                              style: TextStyle(color: AqariColors.error),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_titleController.text.length} / 80',
                        style: AqariTypography.labelSm,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildWhiteInput(
                    controller: _titleController,
                    maxLength: 80,
                    hint: tr(
                      'e.g., Luxury 3-Bedroom Apartment in Mivida',
                      'مثال: شقة فاخرة 3 غرف نوم في ميفيدا',
                    ),
                    hasError:
                        _attemptedContinue && _titleController.text.trim().isEmpty,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline,
                        size: 14,
                        color: AqariColors.secondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          tr(
                            'A catchy, descriptive title highlighting key attributes attracts verified buyers faster.',
                            'العنوان الجذاب والوصفي الذي يبرز أهم المزايا يجذب المشترين الجادين بشكل أسرع.',
                          ),
                          style: AqariTypography.bodySm,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Project or Compound Name
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Project or Compound Name', 'اسم المشروع أو الكمبوند'),
                        style: AqariTypography.labelLg,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('Optional', 'اختياري'),
                          style: AqariTypography.labelSm,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildWhiteInput(
                    controller: _compoundController,
                    hint: tr(
                      'e.g., Mivida, Swan Lake, Palm Hills, SODIC West',
                      'مثال: ميفيدا، سوان ليك، بالم هيلز، سوديك ويست',
                    ),
                    prefixIcon: Icons.location_city,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Leave blank if this is an independent standalone property outside a master community.',
                      'اتركه فارغاً إذا كان العقار مستقلاً خارج كمبوند سكني.',
                    ),
                    style: AqariTypography.bodySm,
                  ),
                  const SizedBox(height: 16),

                  // Property Description
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: tr('Property Description ', 'وصف العقار '),
                          style: AqariTypography.labelLg,
                          children: const [
                            TextSpan(
                              text: '*',
                              style: TextStyle(color: AqariColors.error),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_descController.text.length} / 1000',
                        style: AqariTypography.labelSm,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildWhiteInput(
                    controller: _descController,
                    maxLength: 1000,
                    maxLines: 4,
                    hint: tr(
                      'Describe the architectural view, interior layout, unique finishes...',
                      'صف الإطلالة المعمارية، التقسيم الداخلي، والتشطيبات المميزة...',
                    ),
                    hasError:
                        _attemptedContinue && _descController.text.trim().isEmpty,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        size: 14,
                        color: AqariColors.secondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          tr(
                            'AI Description Assistant available in Step 4',
                            'مساعد الوصف الذكي متاح في الخطوة 4',
                          ),
                          style: AqariTypography.bodySm,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section 4: I am listing as
                  Text(
                    tr('I am listing as:', 'أعرض العقار بصفتي:'),
                    style: AqariTypography.headlineSm,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr(
                      'Select your representative accreditation level',
                      'اختر صفة المعلن المناسبة',
                    ),
                    style: AqariTypography.bodySm,
                  ),
                  const SizedBox(height: 10),

                  _SellerTypeCard(
                    isSelected: _selectedSeller == 'individual',
                    icon: Icons.person_outline,
                    title: tr('Individual Owner', 'مالك فردي'),
                    badge: tr('Direct Owner', 'مالك مباشر'),
                    badgeHighlight: true,
                    subtitle: tr(
                      'Private homeowner or personal legal power of attorney',
                      'مالك العقار أو وكيل بتوكيل رسمي شخصي',
                    ),
                    onTap: () =>
                        setState(() => _selectedSeller = 'individual'),
                  ),
                  const SizedBox(height: 8),
                  _SellerTypeCard(
                    isSelected: _selectedSeller == 'brokerage',
                    icon: Icons.business,
                    title: tr('Company / Brokerage', 'شركة / وساطة عقارية'),
                    subtitle: tr(
                      'Certified real estate agency or corporate portfolio broker',
                      'شركة وساطة عقارية معتمدة أو مدير محفظة عقارية',
                    ),
                    onTap: () => setState(() => _selectedSeller = 'brokerage'),
                  ),
                  const SizedBox(height: 8),
                  _SellerTypeCard(
                    isSelected: _selectedSeller == 'developer',
                    icon: Icons.foundation,
                    title: tr('Real Estate Developer', 'مطور عقاري'),
                    badge: tr('Primary Master', 'مطور رئيسي'),
                    badgeHighlight: false,
                    subtitle: tr(
                      'Primary compound developer or constructor entity',
                      'المطور الرئيسي للمشروع أو الجهة المنشئة',
                    ),
                    onTap: () => setState(() => _selectedSeller = 'developer'),
                  ),
                  const SizedBox(height: 20),

                  // Verified Listing Guarantee Callout
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          size: 20,
                          color: AqariColors.secondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('Verified Listing Guarantee', 'ضمان توثيق الإعلان'),
                                style: AqariTypography.labelMd,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                tr(
                                  'Your seller classification sets the compliance protocol for title verification in Step 5, ensuring trust among verified expatriate & domestic investors.',
                                  'يحدد تصنيف البائع إجراءات التحقق من الملكية في الخطوة 5، مما يعزز الثقة لدى المستثمرين المحليين والمغتربين.',
                                ),
                                style: AqariTypography.bodySm,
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

          // Fixed Bottom Footer (رجوع / متابعة)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              color: AqariColors.surface.withValues(alpha: 0.94),
              boxShadow: [
                BoxShadow(
                  color: AqariColors.primaryContainer.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: Text(
                          tr('Back', 'رجوع'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.surfaceContainerLow,
                          foregroundColor: AqariColors.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          final draft = AqariAppState.instance.ownerDraft;
                          final title = _titleController.text.trim();
                          final desc = _descController.text.trim();
                          if (title.isEmpty || desc.isEmpty) {
                            setState(() => _attemptedContinue = true);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  backgroundColor: AqariColors.error,
                                  content: Text(
                                    tr(
                                      'Please complete all required (*) fields before continuing.',
                                      'يرجى إدخال جميع الحقول المطلوبة (*) قبل المتابعة.',
                                    ),
                                  ),
                                ),
                              );
                            return;
                          }
                          draft.title = title;
                          draft.titleAr = title;
                          draft.description = desc;
                          draft.unitType = _selectedType == 'villa'
                              ? 'Villa'
                              : _selectedType == 'duplex'
                                  ? 'Duplex'
                                  : _selectedType == 'studio'
                                      ? 'Studio'
                                      : _selectedType == 'commercial'
                                          ? 'Commercial'
                                          : _selectedType == 'other'
                                              ? 'Penthouse'
                                              : 'Apartment';
                          draft.sellerCapacity = _selectedSeller == 'developer'
                              ? 'Developer'
                              : 'Direct Owner';
                          draft.purpose = 'For Sale';
                          Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.propertyLocation);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primaryContainer,
                          foregroundColor: AqariColors.onPrimary,
                          elevation: 4,
                          shadowColor: AqariColors.primaryContainer
                              .withValues(alpha: 0.25),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              tr('Continue', 'متابعة'),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                      ),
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

  Widget _buildWhiteInput({
    required TextEditingController controller,
    required String hint,
    IconData? prefixIcon,
    int maxLines = 1,
    int? maxLength,
    bool hasError = false,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: hasError
            ? Border.all(color: AqariColors.error, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: AqariColors.primaryContainer.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        onChanged: onChanged,
        style: AqariTypography.bodyLg,
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: const TextStyle(color: AqariColors.outlineVariant),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: AqariColors.onSurfaceVariant, size: 20)
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: maxLines > 1 ? 14 : 15,
          ),
        ),
      ),
    );
  }
}

class _UsageToggleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _UsageToggleButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AqariColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? AqariColors.secondary
                  : AqariColors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AqariTypography.labelLg.copyWith(
                color: isSelected
                    ? AqariColors.onSurface
                    : AqariColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SellerTypeCard extends StatelessWidget {
  final bool isSelected;
  final IconData icon;
  final String title;
  final String? badge;
  final bool badgeHighlight;
  final String subtitle;
  final VoidCallback onTap;

  const _SellerTypeCard({
    required this.isSelected,
    required this.icon,
    required this.title,
    this.badge,
    this.badgeHighlight = false,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AqariColors.surfaceContainerLow
              : AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AqariColors.primaryContainer
                  .withValues(alpha: isSelected ? 0.08 : 0.04),
              blurRadius: isSelected ? 10 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? AqariColors.secondaryContainer.withValues(alpha: 0.45)
                    : AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 24,
                color: isSelected
                    ? AqariColors.onSecondaryContainer
                    : AqariColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(title, style: AqariTypography.labelLg),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeHighlight
                                ? AqariColors.secondaryContainer
                                : AqariColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge!,
                            style: AqariTypography.labelSm.copyWith(
                              color: badgeHighlight
                                  ? AqariColors.onSecondaryContainer
                                  : AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: AqariTypography.bodySm),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AqariColors.primaryContainer
                    : AqariColors.surfaceContainerHigh,
              ),
              child: isSelected
                  ? const Icon(Icons.done, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
