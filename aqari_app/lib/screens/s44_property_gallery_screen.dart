import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PropertyGalleryScreen extends StatefulWidget {
  const PropertyGalleryScreen({super.key});

  @override
  State<PropertyGalleryScreen> createState() => _PropertyGalleryScreenState();
}

class _PropertyGalleryScreenState extends State<PropertyGalleryScreen> {
  int _selectedFilter = 0;
  int _currentIndex = 2; // 03 / 18
  bool _zoomed = false;

  List<String> get _filters => [
    tr('All (18)', 'الكل (18)'),
    tr('Exterior & Pool (6)', 'الخارج والمسبح (6)'),
    tr('Living & Salon (4)', 'المعيشة والصالون (4)'),
    tr('Master Suites (5)', 'الأجنحة الرئيسية (5)'),
    tr('Video & 360° (3)', 'فيديو و360° (3)'),
  ];

  List<_GallerySlide> get _slides => [
    _GallerySlide(
      tr('Facade', 'الواجهة'),
      tr(
        'Limestone South Facade & Motor Court • 420 m²',
        'الواجهة الجنوبية الحجرية وساحة السيارات • 420 م²',
      ),
    ),
    _GallerySlide(
      tr('Pier & Boat', 'المرسى والقارب'),
      tr(
        'Private Lagoon Pier & Heated Infinity Edge Deck',
        'مرسى بحيرة خاص وتراس حمام السباحة المدفأ',
      ),
    ),
    _GallerySlide(
      tr('Living Atrium', 'بهو المعيشة'),
      tr(
        'Triple-Height Reception & Italian Marble Gallery • 185 m²',
        'استقبال ثلاثي الارتفاع وصالة رخام إيطالي • 185 م²',
      ),
    ),
    _GallerySlide(
      tr('Pergola', 'البرجولا'),
      tr(
        'Shaded Botanical Lounge & Outdoor Bar',
        'استراحة نباتية مظللة ومشرب خارجي',
      ),
    ),
    _GallerySlide(
      tr('Floor Plan', 'المخطط'),
      tr(
        'Ground & First Level Architectural Blueprint',
        'المخطط المعماري للدور الأرضي والأول',
      ),
    ),
  ];

  void _openGridModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AqariColors.primaryContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr(
                      'All Spatial Captures (18)',
                      'جميع اللقطات المعمارية (18)',
                    ),
                    style: AqariTypography.headlineSm
                        .copyWith(color: AqariColors.onPrimary),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, color: AqariColors.onPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                itemCount: _slides.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.2,
                ),
                itemBuilder: (_, i) {
                  return GestureDetector(
                    onTap: () {
                      setState(() => _currentIndex = i);
                      Navigator.pop(ctx);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AqariPropertyImage(
                            unitId: i + 1,
                            unitType: i.isOdd
                                ? 'interior'
                                : AqariAppState.instance.selectedUnit.unitType,
                            title: _slides[i].label,
                            imageUrl: i < AqariAppState.instance.selectedUnit.galleryUrls.length
                                ? AqariAppState.instance.selectedUnit.galleryUrls[i]
                                : null,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            color: Colors.black.withValues(alpha: 0.35),
                            alignment: Alignment.bottomLeft,
                            padding: const EdgeInsets.all(6),
                            child: Text(
                              _slides[i].label,
                              style: AqariTypography.labelSm.copyWith(
                                  color: Colors.white, fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeSlide = _slides[_currentIndex % _slides.length];
    final displayNum = (_currentIndex + 1).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: AqariColors.primary,
      appBar: AppBar(
        backgroundColor: AqariColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.onPrimary),
          onPressed: () => Navigator.maybePop(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('AQARI LUXURY', 'عقاري الفاخرة'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondaryFixed,
                letterSpacing: 1.8,
                fontSize: 9,
              ),
            ),
            Text(
              tr('Full Screen Gallery Viewer', 'عارض المعرض بملء الشاشة'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.onPrimary,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 108),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // VIP Portfolio + Ref Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AqariColors.secondaryFixed,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tr('VIP PORTFOLIO', 'محفظة كبار الشخصيات'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondaryFixed,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${tr('Ref:', 'المرجع:')} AQ-NC-88241',
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tr('The Palm Sanctuary Villa', 'فيلا ذا بالم سانكتشواري'),
                  style: AqariTypography.headlineMd
                      .copyWith(color: AqariColors.onPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  '$displayNum / 18 • ${tr('Interior & Living', 'التصميم الداخلي والمعيشة')}',
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.secondaryFixed),
                ),
                const SizedBox(height: 12),

                // Filter Pills
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final active = _selectedFilter == i;
                      return ChoiceChip(
                        label: Text(_filters[i]),
                        selected: active,
                        selectedColor: AqariColors.secondaryFixed,
                        backgroundColor: AqariColors.primaryContainer,
                        side: BorderSide(
                          color: AqariColors.onPrimaryContainer
                              .withValues(alpha: 0.25),
                        ),
                        labelStyle: AqariTypography.labelSm.copyWith(
                          color: active
                              ? AqariColors.primary
                              : AqariColors.onPrimary,
                        ),
                        onSelected: (_) => setState(() => _selectedFilter = i),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Zoomable Spatial Viewer
                GestureDetector(
                  onDoubleTap: () => setState(() => _zoomed = !_zoomed),
                  child: Container(
                    height: 320,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AqariColors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedScale(
                          scale: _zoomed ? 1.55 : 1.0,
                          duration: const Duration(milliseconds: 220),
                          child: AqariPropertyImage(
                            unitId: _currentIndex + 1,
                            unitType: _currentIndex.isOdd
                                ? 'interior'
                                : AqariAppState.instance.selectedUnit.unitType,
                            title: _slides[_currentIndex].label,
                            imageUrl: _currentIndex <
                                    AqariAppState
                                        .instance.selectedUnit.galleryUrls.length
                                ? AqariAppState.instance.selectedUnit
                                    .galleryUrls[_currentIndex]
                                : null,
                            fit: BoxFit.cover,
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.35),
                                Colors.transparent,
                                AqariColors.primary.withValues(alpha: 0.9),
                              ],
                            ),
                          ),
                        ),
                        // Top Right Utility Buttons
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Row(
                            children: [
                              _circleAction(
                                  _zoomed ? Icons.zoom_out : Icons.zoom_in, () {
                                setState(() => _zoomed = !_zoomed);
                              }),
                              const SizedBox(width: 6),
                              _circleAction(Icons.download_outlined, () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      tr(
                                        'Downloading HDR image...',
                                        'جاري تحميل الصورة عالية المدى...',
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        // Left & Right Navigation Arrows
                        Positioned(
                          left: 10,
                          top: 135,
                          child: _circleAction(Icons.chevron_left, () {
                            setState(() {
                              _currentIndex =
                                  (_currentIndex - 1 + _slides.length) %
                                      _slides.length;
                            });
                          }),
                        ),
                        Positioned(
                          right: 10,
                          top: 135,
                          child: _circleAction(Icons.chevron_right, () {
                            setState(() {
                              _currentIndex =
                                  (_currentIndex + 1) % _slides.length;
                            });
                          }),
                        ),
                        // Zoom hint chip
                        Positioned(
                          top: 14,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _zoomed
                                  ? tr(
                                      'Double tap to reset',
                                      'انقر مرتين لإعادة الضبط',
                                    )
                                  : tr(
                                      'Double tap to 2x zoom',
                                      'انقر مرتين للتكبير مرتين',
                                    ),
                              style: AqariTypography.labelSm.copyWith(
                                  color: Colors.white, fontSize: 10),
                            ),
                          ),
                        ),
                        // Bottom Caption
                        Positioned(
                          left: 14,
                          right: 14,
                          bottom: 14,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    tr(
                                      'VERIFIED SPATIAL CAPTURE',
                                      'لقطة مكانية موثقة',
                                    ),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.secondaryFixed,
                                      fontSize: 9,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AqariColors.secondaryFixed
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      tr('4K HDR', 'دقة فائقة'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.secondaryFixed,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                activeSlide.caption,
                                style: AqariTypography.labelLg
                                    .copyWith(color: AqariColors.onPrimary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Gallery Filmstrip
                Text(
                  tr('GALLERY FILMSTRIP', 'شريط صور المعرض'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onPrimaryContainer,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _slides.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final active = _currentIndex == i;
                      return GestureDetector(
                        onTap: () => setState(() => _currentIndex = i),
                        child: Container(
                          width: 96,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: active
                                  ? AqariColors.secondaryFixed
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AqariPropertyImage(
                                unitId: i + 1,
                                unitType: i.isOdd
                                    ? 'interior'
                                    : AqariAppState
                                        .instance.selectedUnit.unitType,
                                title: _slides[i].label,
                                imageUrl: i <
                                        AqariAppState.instance.selectedUnit
                                            .galleryUrls.length
                                    ? AqariAppState
                                        .instance.selectedUnit.galleryUrls[i]
                                    : null,
                                fit: BoxFit.cover,
                              ),
                              Container(
                                color: Colors.black.withValues(alpha: 0.4),
                                alignment: Alignment.bottomLeft,
                                padding: const EdgeInsets.all(6),
                                child: Text(
                                  _slides[i].label,
                                  style: AqariTypography.labelSm.copyWith(
                                    color: active
                                        ? AqariColors.secondaryFixed
                                        : Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Virtual Walkthroughs
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr('Virtual Walkthroughs', 'الجولات الافتراضية'),
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.onPrimary),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AqariColors.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tr('DIRECT 4K', 'بث فائق الدقة'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.secondaryFixed),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AqariColors.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AqariColors.secondaryFixed
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.play_arrow_rounded,
                                size: 28, color: AqariColors.secondaryFixed),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      tr(
                                        'Architectural Reel • 03:45',
                                        'عرض معماري • 03:45',
                                      ),
                                      style: AqariTypography.labelMd.copyWith(
                                          color: AqariColors.onPrimary),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AqariColors.secondaryFixed,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        tr('DOLBY VISION', 'رؤية فائقة'),
                                        style: AqariTypography.labelSm.copyWith(
                                            color: AqariColors.primary,
                                            fontSize: 8),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  tr(
                                    'Cinematic Twilight Walkthrough',
                                    'جولة سينمائية عند الغسق',
                                  ),
                                  style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onPrimaryContainer),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AqariColors.onPrimary,
                                side: BorderSide(
                                  color: AqariColors.onPrimaryContainer
                                      .withValues(alpha: 0.4),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {},
                              icon: const Icon(Icons.view_in_ar,
                                  size: 16, color: AqariColors.secondaryFixed),
                              label: Text(
                                tr('3D Dollhouse', 'نموذج ثلاثي الأبعاد'),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AqariColors.onPrimary,
                                side: BorderSide(
                                  color: AqariColors.onPrimaryContainer
                                      .withValues(alpha: 0.4),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {},
                              icon: const Icon(Icons.flight_takeoff,
                                  size: 16, color: AqariColors.secondaryFixed),
                              label: Text(
                                tr('Drone Aerial', 'تصوير جوي بالدرون'),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Captured Space Highlights
                Text(
                  tr('Captured Space Highlights', 'أبرز المساحات المصوّرة'),
                  style: AqariTypography.headlineSm
                      .copyWith(color: AqariColors.onPrimary, fontSize: 16),
                ),
                const SizedBox(height: 8),
                _highlightRow(
                  Icons.pool,
                  tr('Infinity Pool 90 m² Heated', 'حمام سباحة لا متناهي مدفأ 90 م²'),
                ),
                const SizedBox(height: 8),
                _highlightRow(
                  Icons.directions_boat,
                  tr('Private Pier Lagoon Access', 'مرسى خاص على البحيرة'),
                ),
                const SizedBox(height: 8),
                _highlightRow(
                  Icons.wb_sunny_outlined,
                  tr('South Facade Natural Light', 'إضاءة طبيعية من الواجهة الجنوبية'),
                ),
              ],
            ),
          ),

          // Sticky Bottom Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: AqariColors.primary.withValues(alpha: 0.94),
                border: Border(
                  top: BorderSide(
                    color: AqariColors.onPrimaryContainer.withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AqariColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      side: BorderSide(
                        color: AqariColors.onPrimaryContainer
                            .withValues(alpha: 0.45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _openGridModal,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: Text(tr('Grid', 'الشبكة')),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.secondaryFixed,
                        foregroundColor: AqariColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.schedulePropertyViewing);
                      },
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        tr('Schedule Private Inspection', 'حجز معاينة خاصة'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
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

  Widget _circleAction(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }

  Widget _highlightRow(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AqariColors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AqariColors.secondaryFixed),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style:
                  AqariTypography.bodyMd.copyWith(color: AqariColors.onPrimary),
            ),
          ),
          const Icon(Icons.verified,
              size: 16, color: AqariColors.secondaryFixed),
        ],
      ),
    );
  }
}

class _GallerySlide {
  final String label;
  final String caption;

  const _GallerySlide(this.label, this.caption);
}
