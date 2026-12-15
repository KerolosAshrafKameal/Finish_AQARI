import 'package:flutter/material.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class ReviewPropertyListingScreen extends StatefulWidget {
  const ReviewPropertyListingScreen({super.key});

  @override
  State<ReviewPropertyListingScreen> createState() =>
      _ReviewPropertyListingScreenState();
}

class _ReviewPropertyListingScreenState
    extends State<ReviewPropertyListingScreen> {
  bool _confirmed = true;
  bool _saving = false;

  String _formatNumber(double value) {
    final s = value.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final fromRight = s.length - i;
      if (i > 0 && fromRight % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  Future<void> _submitListing(String status) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await AqariSupabaseService.instance.saveOwnerUnitListing(
        AqariAppState.instance.ownerDraft,
        status: status,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      if (status == 'pending' || status == 'published') {
        AqariAppState.instance.ownerDraft.editingUnitId = null;
        _openSuccessModal();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'Listing saved as draft in database and appears for Admin review.',
                'تم حفظ الإعلان كمسودة في قاعدة البيانات ويظهر لمراجعة الإدارة.',
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AqariColors.error,
          content: Text(
            tr(
              'Failed to save listing to database: $e',
              'تعذر حفظ الإعلان في قاعدة البيانات: $e',
            ),
          ),
        ),
      );
    }
  }

  void _openSuccessModal() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AqariColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AqariColors.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.verified,
                  size: 36, color: AqariColors.secondary),
            ),
            const SizedBox(height: 14),
            Text(
              tr(
                'Submitted for Admin Approval',
                'تم إرسال الإعلان لمراجعة الإدارة',
              ),
              textAlign: TextAlign.center,
              style:
                  AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Your listing has been submitted and is pending admin review. Once approved by the admin, it will appear to all buyers in Search and Recommendations.',
                'تم إرسال إعلانك وهو قيد مراجعة الإدارة حالياً. فور قبول الأدمن للإعلان سيظهر للمشترين في البحث والمقترحات.',
              ),
              textAlign: TextAlign.center,
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AqariRouteNames.myProperties,
                    (r) => false,
                  );
                },
                icon: const Icon(Icons.arrow_forward, size: 17),
                label: Text(tr('Go to My Listings', 'الانتقال إلى عقاراتي')),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainer,
                  foregroundColor: AqariColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(tr('View Listing Summary', 'عرض ملخص الإعلان')),
              ),
            ),
          ],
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
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.primary),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          tr('REVIEW LISTING', 'مراجعة الإعلان'),
          style: AqariTypography.labelLg.copyWith(
            color: AqariColors.primary,
            letterSpacing: 1.2,
          ),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset('assets/images/logo.png', height: 28),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AqariColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        tr('READY TO SUBMIT', 'جاهز للإرسال'),
                        style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  tr('STEP 5 OF 5 • FINAL REVIEW', 'الخطوة 5 من 5 • المراجعة النهائية'),
                  style: AqariTypography.labelMd
                      .copyWith(color: AqariColors.secondary, fontSize: 11),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AqariColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(tr('Review Your Listing', 'راجع إعلانك'),
                style: AqariTypography.headlineMd
                    .copyWith(color: AqariColors.primary)),
            const SizedBox(height: 2),
            Text(
              tr(
                'Make sure all property details are correct before submitting.',
                'تأكد من صحة جميع بيانات العقار قبل الإرسال.',
              ),
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),

            // Top Hero Summary Card
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: Builder(
                      builder: (_) {
                        final draft = AqariAppState.instance.ownerDraft;
                        final orderedPhotos = <PickedPropertyPhoto>[
                          if (draft.pickedPhotos.isNotEmpty) ...[
                            draft.pickedPhotos[draft.coverPhotoIndex <
                                    draft.pickedPhotos.length
                                ? draft.coverPhotoIndex
                                : 0],
                            for (var i = 0; i < draft.pickedPhotos.length; i++)
                              if (i != draft.coverPhotoIndex)
                                draft.pickedPhotos[i],
                          ],
                        ];
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            AqariPropertyImage(
                              memoryBytes: orderedPhotos.isNotEmpty
                                  ? orderedPhotos.first.bytes
                                  : null,
                              imageUrl: orderedPhotos.isNotEmpty
                                  ? orderedPhotos.first.url
                                  : (draft.imageUrls.isNotEmpty
                                      ? draft.imageUrls.first
                                      : null),
                              unitType: draft.unitType,
                              title: draft.title.isNotEmpty
                                  ? draft.title
                                  : '${draft.unitType} ${draft.city}',
                              fit: BoxFit.cover,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    AqariColors.primary.withValues(alpha: 0.8),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AqariColors.primaryContainer
                                      .withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.photo_camera,
                                        size: 13,
                                        color: AqariColors.secondaryFixed),
                                    const SizedBox(width: 4),
                                    Text(
                                      tr('COVER PHOTO', 'صورة الغلاف'),
                                      style: AqariTypography.labelSm.copyWith(
                                          color: AqariColors.onPrimary,
                                          fontSize: 9),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 10,
                              bottom: 10,
                              child: Wrap(
                                spacing: 6,
                                children: [
                                  _tag(
                                    draft.unitType,
                                    AqariColors.surfaceContainerLowest,
                                    AqariColors.primary,
                                  ),
                                  _tag(
                                    draft.handoverLabel,
                                    AqariColors.surfaceContainerLowest,
                                    AqariColors.primary,
                                  ),
                                  _tag(
                                    draft.purpose,
                                    AqariColors.secondaryContainer,
                                    AqariColors.onSecondaryContainer,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Builder(
                    builder: (_) {
                      final draft = AqariAppState.instance.ownerDraft;
                      final displayTitle = draft.title.trim().isNotEmpty
                          ? draft.title.trim()
                          : tr(
                              '${draft.unitType} in ${draft.city}',
                              '${draft.unitType} في ${draft.city}',
                            );
                      final paymentSummary = draft.paymentMode == 0
                          ? tr(
                              'ASKING PRICE • CASH ONLY',
                              'السعر المطلوب • كاش فقط',
                            )
                          : tr(
                              'ASKING PRICE • INSTALLMENTS',
                              'السعر المطلوب • تقسيط',
                            );
                      return Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayTitle,
                              style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 15, color: AqariColors.secondary),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${draft.district}, ${draft.city}, ${draft.governorate}',
                                    style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.onSurfaceVariant),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        paymentSummary,
                                        style: AqariTypography.labelSm.copyWith(
                                            color: AqariColors.onSurfaceVariant,
                                            fontSize: 9),
                                      ),
                                      Text(
                                        '${_formatNumber(draft.listedPrice)} ${tr('EGP', 'ج.م')}',
                                        style: AqariTypography.headlineMd
                                            .copyWith(
                                                color: AqariColors.primary),
                                      ),
                                    ],
                                  ),
                                  const Icon(Icons.verified,
                                      size: 28, color: AqariColors.secondary),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 1. Basic Information
            _reviewCard(
              num: '1',
              title: tr('Basic Information', 'المعلومات الأساسية'),
              onEdit: () => Navigator.of(context)
                  .pushNamed(AqariRouteNames.addPropertyBasicInfo),
              child: Builder(
                builder: (_) {
                  final draft = AqariAppState.instance.ownerDraft;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _twoCol(
                        tr('Purpose', 'الغرض'),
                        draft.purpose,
                        tr('Property Type', 'نوع العقار'),
                        draft.unitType,
                      ),
                      const SizedBox(height: 10),
                      _twoCol(
                        tr('Compound / District', 'الكمبوند / الحي'),
                        draft.district,
                        tr('Seller Type', 'صفة البائع'),
                        draft.sellerCapacity,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Description', 'الوصف'),
                                style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.onSurfaceVariant)),
                            const SizedBox(height: 3),
                            Text(
                              draft.description.trim().isNotEmpty
                                  ? draft.description.trim()
                                  : tr(
                                      'No additional description provided.',
                                      'لم يتم إضافة وصف إضافي.',
                                    ),
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurface),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // 2. Location
            _reviewCard(
              num: '2',
              title: tr('Location', 'الموقع'),
              onEdit: () => Navigator.of(context)
                  .pushNamed(AqariRouteNames.propertyLocation),
              child: Builder(
                builder: (_) {
                  final draft = AqariAppState.instance.ownerDraft;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _twoCol(
                        tr('Governorate', 'المحافظة'),
                        draft.governorate,
                        tr('City', 'المدينة'),
                        draft.city,
                      ),
                      const SizedBox(height: 10),
                      _twoCol(
                        tr('Area / District', 'المنطقة / الحي'),
                        draft.district,
                        tr('Map Pin', 'موقع الخريطة'),
                        (draft.latitude != null && draft.longitude != null)
                            ? '${draft.latitude!.toStringAsFixed(4)}, ${draft.longitude!.toStringAsFixed(4)}'
                            : tr('Dataset Verified', 'موثق من البيانات'),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // 3. Specifications
            _reviewCard(
              num: '3',
              title: tr('Specifications', 'المواصفات'),
              onEdit: () => Navigator.of(context)
                  .pushNamed(AqariRouteNames.propertySpecifications),
              child: Builder(
                builder: (_) {
                  final draft = AqariAppState.instance.ownerDraft;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: _specBox(
                            Icons.square_foot,
                            tr('Area', 'المساحة'),
                            '${draft.areaSqm.round()} ${tr('m²', 'م²')}',
                          )),
                          const SizedBox(width: 8),
                          Expanded(
                              child: _specBox(
                            Icons.bed_outlined,
                            tr('Bedrooms', 'غرف النوم'),
                            '${draft.bedrooms}',
                          )),
                          const SizedBox(width: 8),
                          Expanded(
                              child: _specBox(
                            Icons.bathtub_outlined,
                            tr('Bathrooms', 'الحمامات'),
                            '${draft.bathrooms}',
                          )),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _twoCol(
                        tr('Handover Status', 'حالة التسليم'),
                        draft.handoverLabel,
                        tr('Finishing', 'التشطيب'),
                        draft.finishing,
                      ),
                      const SizedBox(height: 8),
                      Text(tr('Furnishing', 'حالة الفرش'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.onSurfaceVariant)),
                      Text(draft.furnishing,
                          style: AqariTypography.bodyMd
                              .copyWith(color: AqariColors.primary)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: draft.amenities
                            .map((a) => _AmenityPill(a))
                            .toList(),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // 4. Photos & Media
            _reviewCard(
              num: '4',
              title: tr('Photos & Media', 'الصور والوسائط'),
              onEdit: () => Navigator.of(context)
                  .pushNamed(AqariRouteNames.propertyPhotosMedia),
              child: Builder(
                builder: (_) {
                  final draft = AqariAppState.instance.ownerDraft;
                  final orderedPhotos = <PickedPropertyPhoto>[
                    if (draft.pickedPhotos.isNotEmpty) ...[
                      draft.pickedPhotos[draft.coverPhotoIndex <
                              draft.pickedPhotos.length
                          ? draft.coverPhotoIndex
                          : 0],
                      for (var i = 0; i < draft.pickedPhotos.length; i++)
                        if (i != draft.coverPhotoIndex) draft.pickedPhotos[i],
                    ],
                  ];
                  final urls = orderedPhotos.isEmpty
                      ? draft.imageUrls
                      : const <String>[];
                  final count = orderedPhotos.isNotEmpty
                      ? orderedPhotos.length
                      : urls.length;

                  if (count == 0) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.photo_library_outlined,
                              size: 20, color: AqariColors.onSurfaceVariant),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tr(
                                'No property photos uploaded yet. Tap Edit to upload photos in Step 4.',
                                'لم يتم رفع صور للعقار بعد. اضغط تعديل لرفع الصور في الخطوة 4.',
                              ),
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 88,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: count,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final photo = orderedPhotos.isNotEmpty
                                ? orderedPhotos[i]
                                : null;
                            final url = photo != null ? photo.url : urls[i];
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 104,
                                    height: 88,
                                    child: AqariPropertyImage(
                                      memoryBytes: photo?.bytes,
                                      imageUrl: url,
                                      unitType: draft.unitType,
                                      title: photo?.name ?? draft.title,
                                      width: 104,
                                      height: 88,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                if (i == 0)
                                  Positioned(
                                    top: 5,
                                    left: 5,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AqariColors.secondaryContainer,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        tr('★ Cover', '★ الغلاف'),
                                        style: AqariTypography.labelSm.copyWith(
                                            color: AqariColors
                                                .onSecondaryContainer,
                                            fontSize: 9),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.check_circle,
                              size: 15, color: AqariColors.secondary),
                          const SizedBox(width: 5),
                          Text(
                            tr(
                              '$count uploaded photo(s) • Cover photo set',
                              'تم رفع $count صورة • تم تعيين صورة الغلاف',
                            ),
                            style: AqariTypography.bodySm
                                .copyWith(color: AqariColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // 5. Price & Payment
            _reviewCard(
              num: '5',
              title: tr('Price & Payment', 'السعر والدفع'),
              onEdit: () => Navigator.of(context)
                  .pushNamed(AqariRouteNames.propertyPricePaymentDetails),
              child: Builder(
                builder: (_) {
                  final draft = AqariAppState.instance.ownerDraft;
                  final dpPct = draft.listedPrice > 0
                      ? ((draft.downPayment / draft.listedPrice) * 100)
                          .toStringAsFixed(1)
                      : '0.0';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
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
                                Text(tr('Asking Price', 'السعر المطلوب'),
                                    style: AqariTypography.labelMd.copyWith(
                                        color: AqariColors.onSurfaceVariant)),
                                Text(
                                    '${_formatNumber(draft.listedPrice)} ${tr('EGP', 'ج.م')}',
                                    style: AqariTypography.headlineSm.copyWith(
                                        color: AqariColors.primary,
                                        fontSize: 16)),
                              ],
                            ),
                            Text(
                              draft.paymentMode == 0
                                  ? tr('Cash Only', 'كاش فقط')
                                  : tr('Installments Plan', 'نظام التقسيط'),
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.secondary),
                            ),
                          ],
                        ),
                      ),
                      if (draft.paymentMode == 1) ...[
                        const SizedBox(height: 10),
                        _twoCol(
                          tr('Down Payment', 'المقدم'),
                          '${_formatNumber(draft.downPayment)} ${tr('EGP', 'ج.م')} ($dpPct%)',
                          tr('Installment Plan', 'خطة التقسيط'),
                          '${_formatNumber(draft.monthlyInstallment)} ${tr('EGP/mo', 'ج.م/شهر')} • ${draft.durationMonths} ${tr('mos', 'شهر')}',
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Confirmation Toggle
            Material(
              color: AqariColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: CheckboxListTile(
                value: _confirmed,
                activeColor: AqariColors.primaryContainer,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  tr(
                    'I confirm that the information I provided is accurate and represents the genuine property status.',
                    'أقر بأن جميع البيانات المقدمة صحيحة وتعبر عن الحالة الفعلية والحقيقية للعقار.',
                  ),
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.onSurface),
                ),
                onChanged: (v) => setState(() => _confirmed = v ?? false),
              ),
            ),
            const SizedBox(height: 16),

            // Submit & Draft
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: (_confirmed && !_saving)
                    ? () => _submitListing('pending')
                    : null,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.arrow_forward,
                        size: 18, color: AqariColors.secondaryFixed),
                label: Text(
                  _saving
                      ? tr('Submitting...', 'جاري الإرسال...')
                      : tr('Submit for Review', 'إرسال لمراجعة الإدارة'),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainer,
                  foregroundColor: AqariColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _saving ? null : () => _submitListing('draft'),
                icon: const Icon(Icons.bookmark_border, size: 17),
                label: Text(tr('Save as Draft', 'حفظ كمسودة')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Text(
        text,
        style: AqariTypography.labelSm.copyWith(color: fg, fontSize: 10),
      ),
    );
  }

  Widget _reviewCard({
    required String num,
    required String title,
    required Widget child,
    VoidCallback? onEdit,
  }) {
    return Container(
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AqariColors.surfaceContainerLow,
                    child: Text(num,
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary)),
                  ),
                  const SizedBox(width: 8),
                  Text(title,
                      style: AqariTypography.headlineSm
                          .copyWith(color: AqariColors.primary, fontSize: 16)),
                ],
              ),
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.edit,
                          size: 13, color: AqariColors.primary),
                      const SizedBox(width: 4),
                      Text(tr('Edit', 'تعديل'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.primary)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _twoCol(String k1, String v1, String k2, String v2) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k1,
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.onSurfaceVariant)),
              Text(v1,
                  style: AqariTypography.bodyMd.copyWith(
                      color: AqariColors.primary, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k2,
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.onSurfaceVariant)),
              Text(v2,
                  style: AqariTypography.bodyMd.copyWith(
                      color: AqariColors.primary, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _specBox(IconData icon, String label, String val) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: AqariColors.secondary),
          const SizedBox(height: 3),
          Text(label,
              style: AqariTypography.labelSm
                  .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 10)),
          Text(val,
              style: AqariTypography.labelLg
                  .copyWith(color: AqariColors.primary)),
        ],
      ),
    );
  }
}

class _AmenityPill extends StatelessWidget {
  final String text;

  const _AmenityPill(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: AqariTypography.bodySm.copyWith(color: AqariColors.primary),
      ),
    );
  }
}
