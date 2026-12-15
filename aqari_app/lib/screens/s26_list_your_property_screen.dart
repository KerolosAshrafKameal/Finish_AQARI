import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_property_image.dart';

class ListYourPropertyScreen extends StatelessWidget {
  const ListYourPropertyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> steps = [
      {
        'num': '1',
        'title': tr('Property Information', 'معلومات العقار'),
        'icon': Icons.holiday_village_outlined,
        'desc': tr(
          'Select the category: Residential, Commercial, Standalone Villa, Penthouse, Duplex, or Chalet.',
          'اختر الفئة: سكني، تجاري، فيلا مستقلة، بنتهاوس، دوبلكس، أو شاليه.',
        ),
      },
      {
        'num': '2',
        'title': tr('Location', 'الموقع'),
        'icon': Icons.location_on_outlined,
        'desc': tr(
          'Governorate, designated district, master-planned compound, and precise pinpoint map position.',
          'المحافظة، المنطقة، الكمبوند السكني، وتحديد الموقع بدقة على الخريطة.',
        ),
      },
      {
        'num': '3',
        'title': tr('Property Specifications', 'مواصفات العقار'),
        'icon': Icons.architecture,
        'desc': tr(
          'Built-up area (m²), land size, bedrooms, bathrooms, finishing status (Core & Shell / Fully Finished), and floor level.',
          'مساحة المباني (م²)، مساحة الأرض، غرف النوم، الحمامات، حالة التشطيب (طوب أحمر / تشطيب كامل)، والطابق.',
        ),
      },
      {
        'num': '4',
        'title': tr('Photos & Media', 'الصور والوسائط'),
        'icon': Icons.photo_library_outlined,
        'desc': tr(
          'High-definition exterior, living spaces, garden, and panoramic views. Crisp visuals achieve 3x more views.',
          'صور عالية الدقة للواجهة، مساحات المعيشة، الحديقة، والإطلالات. الصور الواضحة تحقق 3 أضعاف المشاهدات.',
        ),
      },
      {
        'num': '5',
        'title': tr('Asking Price & Terms', 'السعر المطلوب والشروط'),
        'icon': Icons.payments_outlined,
        'desc': tr(
          'Desired listing price in EGP, maintenance deposits, and flexibility on cash or resale installment transfer.',
          'السعر المطلوب بالجنيه المصري، وديعة الصيانة، والمرونة في السداد نقداً أو بالتقسيط.',
        ),
      },
    ];

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.primary,
          onPressed: () => aqariNavigateBack(context),
        ),
        titleSpacing: 0,
        title: Text(
          tr('Seller Flow', 'رحلة البائع'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 15),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('• SELLER PORTAL', '• بوابة البائع'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Reach the right buyers with AQARI.',
                      'صل إلى المشترين المناسبين مع عقاري.',
                    ),
                    style: AqariTypography.bodyMd.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Hero Banner Card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      children: [
                        const AqariPropertyImage(
                          unitId: 10,
                          unitType: 'Villa',
                          title: 'Luxury Egyptian Villa New Cairo',
                          imageUrl: 'assets/images/prop_villa_garden.jpg',
                          width: double.infinity,
                          height: 320,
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
                                  AqariColors.primaryContainer,
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 20,
                          left: 20,
                          right: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tr(
                                    '✓ DIRECT SELLER CONCIERGE',
                                    '✓ خدمة البائع المباشر',
                                  ),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.surfaceBright,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                tr(
                                  'Ready to Sell Your Property?',
                                  'هل أنت مستعد لبيع عقارك؟',
                                ),
                                style: AqariTypography.headlineLg.copyWith(
                                  color: AqariColors.surfaceBright,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                tr(
                                  'Add your property details and make it visible to high-net-worth investors and qualified buyers across Egypt and abroad.',
                                  'أضف تفاصيل عقارك واجعله ظاهراً للمستثمرين والمشترين المؤهلين في مصر والخارج.',
                                ),
                                style: AqariTypography.bodyMd.copyWith(
                                  color: AqariColors.surfaceContainerHigh,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AqariColors.secondaryContainer,
                                    foregroundColor:
                                        AqariColors.onSecondaryFixed,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () {
                                    AqariAppState.instance.ownerDraft.reset();
                                    Navigator.of(context).pushNamed(
                                      AqariRouteNames.addPropertyBasicInfo,
                                    );
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        tr('Start Listing', 'ابدأ الإعلان'),
                                        style: AqariTypography.labelLg,
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward, size: 19),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3 Trust Metrics
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _TrustStat(
                            value: tr('48h', '48 ساعة'),
                            label: tr('Avg. Approval', 'متوسط المراجعة'),
                            valColor: AqariColors.primary,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 34,
                          color: AqariColors.surfaceContainer,
                        ),
                        Expanded(
                          child: _TrustStat(
                            value: tr('100k+', '+100 ألف'),
                            label: tr('Active Buyers', 'مشترون نشطون'),
                            valColor: AqariColors.secondary,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 34,
                          color: AqariColors.surfaceContainer,
                        ),
                        Expanded(
                          child: _TrustStat(
                            value: '0%',
                            label: tr('Hidden Fees', 'رسوم خفية'),
                            valColor: AqariColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 5 Steps Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(
                                'What You\'ll Need to Provide',
                                'ما ستحتاج إلى تقديمه',
                              ),
                              style: AqariTypography.headlineSm.copyWith(
                                color: AqariColors.primary,
                              ),
                            ),
                            Text(
                              tr(
                                '5 simple steps to get your property live',
                                '5 خطوات بسيطة لنشر عقارك',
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
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('5 Steps', '5 خطوات'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  ...List.generate(steps.length, (i) {
                    final s = steps[i];
                    final bool first = i == 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: first
                                    ? AqariColors.primaryContainer
                                    : AqariColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                s['num'] as String,
                                style: AqariTypography.labelLg.copyWith(
                                  color: first
                                      ? Colors.white
                                      : AqariColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        s['title'] as String,
                                        style: AqariTypography.labelLg.copyWith(
                                          color: AqariColors.primary,
                                        ),
                                      ),
                                      Icon(
                                        s['icon'] as IconData,
                                        size: 18,
                                        color: AqariColors.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    s['desc'] as String,
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),

                  // Quality & Verification Notice
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer.withValues(
                        alpha: 0.35,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.fact_check_outlined,
                              color: AqariColors.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              tr(
                                'Quality & Verification Notice',
                                'تنبيه الجودة والتوثيق',
                              ),
                              style: AqariTypography.labelLg.copyWith(
                                color: AqariColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Make sure you provide accurate property information. Genuine specifications and realistic pricing accelerate listing verification, rank higher on search results, and attract high-intent buyers.',
                            'تأكد من تقديم معلومات دقيقة عن العقار. المواصفات الحقيقية والتسعير الواقعي يسرّعان توثيق الإعلان ويرفعان ترتيبه في نتائج البحث لجذب المشترين الجادين.',
                          ),
                          style: AqariTypography.bodySm.copyWith(
                            color: AqariColors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.groups_outlined,
                                color: AqariColors.secondary,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tr('FOR ALL SELLERS', 'لجميع البائعين'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      tr(
                                        'Whether you are an individual homeowner, private owner, or independent real estate consultant, AQARI connects you directly to qualified buyers without assuming you are a primary developer.',
                                        'سواء كنت مالكاً فردياً أو مستشاراً عقارياً مستقلاً، يربطك عقاري مباشرة بالمشترين المؤهلين دون اشتراط أن تكون مطوراً رئيسياً.',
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
                  const SizedBox(height: 14),

                  // Need Help Drafting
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
                          backgroundColor: AqariColors.surfaceContainer,
                          child: const Icon(
                            Icons.support_agent,
                            color: AqariColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('Need help drafting?', 'هل تحتاج مساعدة في الصياغة؟'),
                                style: AqariTypography.labelMd.copyWith(
                                  color: AqariColors.primary,
                                ),
                              ),
                              Text(
                                tr(
                                  'Chat with an AQARI luxury advisor',
                                  'تحدث مع مستشار عقاري المختص',
                                ),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.surfaceContainerHigh,
                            foregroundColor: AqariColors.primary,
                            elevation: 0,
                          ),
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.propertyInquiry),
                          child: Text(tr('Inquire', 'استفسار')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Unified Bottom Bar (Home active = 0)
          const AqariBottomNav(currentIndex: 0),
        ],
      ),
    );
  }
}

class _TrustStat extends StatelessWidget {
  final String value;
  final String label;
  final Color valColor;
  const _TrustStat({
    required this.value,
    required this.label,
    required this.valColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AqariTypography.headlineSm.copyWith(
            color: valColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: AqariTypography.labelSm.copyWith(
            color: AqariColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
