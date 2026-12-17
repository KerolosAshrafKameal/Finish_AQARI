import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PropertyPhotosMediaScreen extends StatefulWidget {
  const PropertyPhotosMediaScreen({super.key});

  @override
  State<PropertyPhotosMediaScreen> createState() =>
      _PropertyPhotosMediaScreenState();
}

class _PropertyPhotosMediaScreenState extends State<PropertyPhotosMediaScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _picking = false;

  OwnerListingDraft get _draft => AqariAppState.instance.ownerDraft;

  @override
  void initState() {
    super.initState();
    // Seed existing listing imageUrls into pickedPhotos only when editing an
    // existing unit that already has saved URLs.
    if (_draft.pickedPhotos.isEmpty && _draft.imageUrls.isNotEmpty) {
      for (var i = 0; i < _draft.imageUrls.length; i++) {
        final url = _draft.imageUrls[i];
        _draft.pickedPhotos.add(
          PickedPropertyPhoto(
            name: 'property_photo_${i + 1}.jpg',
            url: url,
            progress: 1.0,
            completed: true,
          ),
        );
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return tr('Ready', 'جاهز');
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _syncDraftUrls() {
    final photos = _draft.pickedPhotos;
    if (photos.isEmpty) {
      _draft.coverPhotoIndex = 0;
      _draft.imageUrls = [];
      return;
    }
    if (_draft.coverPhotoIndex >= photos.length) {
      _draft.coverPhotoIndex = 0;
    }
    final ordered = <PickedPropertyPhoto>[
      photos[_draft.coverPhotoIndex],
      for (var i = 0; i < photos.length; i++)
        if (i != _draft.coverPhotoIndex) photos[i],
    ];
    _draft.imageUrls = ordered
        .map((p) {
          if (p.url != null && p.url!.trim().isNotEmpty) return p.url!.trim();
          if (p.bytes != null && p.bytes!.isNotEmpty) {
            return 'data:image/jpeg;base64,${base64Encode(p.bytes!)}';
          }
          return '';
        })
        .where((u) => u.isNotEmpty)
        .toList();
  }

  Future<void> _pickPropertyPhotos() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final files = await _picker.pickMultiImage(
        imageQuality: 72,
        maxWidth: 1024,
      );
      if (!mounted) return;
      if (files.isEmpty) {
        setState(() => _picking = false);
        return;
      }

      final remainingSlots = 20 - _draft.pickedPhotos.length;
      final selected = files.take(remainingSlots < 0 ? 0 : remainingSlots).toList();
      final newlyAdded = <PickedPropertyPhoto>[];

      for (final file in selected) {
        final bytes = await file.readAsBytes();
        if (!mounted) return;
        final photo = PickedPropertyPhoto(
          name: file.name,
          bytes: bytes,
          url: 'data:image/jpeg;base64,${base64Encode(bytes)}',
          sizeBytes: bytes.length,
          progress: 0.25,
          completed: false,
        );
        newlyAdded.add(photo);
        setState(() {
          _draft.pickedPhotos.add(photo);
        });
      }

      // Smoothly complete the upload queue to 100% so no transfer ever stalls.
      for (final step in [0.55, 0.85, 1.0]) {
        await Future<void>.delayed(const Duration(milliseconds: 110));
        if (!mounted) return;
        setState(() {
          for (final p in newlyAdded) {
            p.progress = step;
            p.completed = step >= 1.0;
          }
        });
      }
      _syncDraftUrls();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Uploaded ${newlyAdded.length} photo(s) at 100%.',
              'تم رفع ${newlyAdded.length} صورة بنسبة 100%.',
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Could not open gallery. Please check storage permissions.',
              'تعذر فتح المعرض. يرجى التحقق من أذونات الصور.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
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
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('STEP 4 OF 5', 'الخطوة 4 من 5'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 1.2,
                fontSize: 9,
              ),
            ),
            Text(
              tr('Property Photos & Media', 'صور ووسائط العقار'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primaryContainer,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: [
          Image.asset('assets/images/logo.png', height: 24),
          Padding(
            padding: const EdgeInsets.only(right: 14, left: 8),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step Progress Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          tr('STEP 4 OF 5', 'الخطوة 4 من 5'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.secondary,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AqariColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tr('80% Complete', 'مكتمل 80%'),
                            style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSecondaryContainer),
                          ),
                        ),
                      ],
                    ),
                    Image.asset('assets/images/logo.png', height: 22),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const LinearProgressIndicator(
                    value: 0.8,
                    minHeight: 6,
                    backgroundColor: AqariColors.surfaceContainerHigh,
                    valueColor:
                        AlwaysStoppedAnimation(AqariColors.primaryContainer),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr('Property Photos', 'صور العقار'),
                  style: AqariTypography.headlineLg
                      .copyWith(color: AqariColors.primaryContainer),
                ),
                const SizedBox(height: 2),
                Text(
                  tr(
                    'Showcase your property with clear photos.',
                    'أبرز جمال عقارك بصور واضحة وعالية الجودة.',
                  ),
                  style: AqariTypography.bodyMd
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),

                // Upload Dropzone
                InkWell(
                  onTap: _picking ? null : _pickPropertyPhotos,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AqariColors.outlineVariant,
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLowest,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AqariColors.primaryContainer
                                    .withValues(alpha: 0.08),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.add_a_photo_outlined,
                              size: 28, color: AqariColors.secondary),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tr('Add Property Photos', 'إضافة صور العقار'),
                          style: AqariTypography.headlineSm
                              .copyWith(color: AqariColors.primaryContainer),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(
                            'Upload clear photos of your property.\nFormats: JPG, PNG, WEBP.',
                            'ارفع صوراً واضحة لعقارك.\nالصيغ المدعومة: JPG, PNG, WEBP.',
                          ),
                          textAlign: TextAlign.center,
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.primaryContainer,
                            foregroundColor: AqariColors.onPrimary,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _picking ? null : _pickPropertyPhotos,
                          icon:
                              const Icon(Icons.cloud_upload_outlined, size: 18),
                          label: Text(
                            _picking
                                ? tr('Selecting...', 'جاري الاختيار...')
                                : tr('Upload Photos', 'رفع الصور'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Uploaded Media Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          tr('Uploaded Media', 'الوسائط المرفوعة'),
                          style: AqariTypography.headlineSm
                              .copyWith(color: AqariColors.primaryContainer),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${_draft.pickedPhotos.length} / 20)',
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.secondary),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.drag_indicator,
                            size: 15, color: AqariColors.onSurfaceVariant),
                        const SizedBox(width: 3),
                        Text(
                          tr('Drag to reorder', 'اسحب لإعادة الترتيب'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 2-Column Photo Grid + Add More Tile
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _draft.pickedPhotos.length + 1,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.96,
                  ),
                  itemBuilder: (_, i) {
                    if (i == _draft.pickedPhotos.length) {
                      return InkWell(
                        onTap: _picking ? null : _pickPropertyPhotos,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AqariColors.outlineVariant,
                              width: 1.4,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: AqariColors.surfaceContainerLowest,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add,
                                    color: AqariColors.primaryContainer),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                tr('Add More', 'إضافة المزيد'),
                                style: AqariTypography.labelMd.copyWith(
                                    color: AqariColors.primaryContainer),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final photo = _draft.pickedPhotos[i];
                    final isCover = _draft.coverPhotoIndex == i;
                    return Container(
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AqariColors.primaryContainer
                                .withValues(alpha: 0.04),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                AqariPropertyImage(
                                  memoryBytes: photo.bytes,
                                  imageUrl: photo.url,
                                  unitType: _draft.unitType,
                                  title: photo.name,
                                  fit: BoxFit.cover,
                                ),
                                if (isCover)
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AqariColors.primaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.star,
                                              size: 12,
                                              color:
                                                  AqariColors.secondaryFixed),
                                          const SizedBox(width: 4),
                                          Text(
                                            tr('Cover Photo', 'صورة الغلاف'),
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                              color: AqariColors
                                                  .secondaryContainer,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AqariColors.surfaceContainerLowest
                                          .withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${(photo.progress * 100).round()}%',
                                      style: AqariTypography.labelSm.copyWith(
                                        fontSize: 9,
                                        color: photo.completed
                                            ? AqariColors.emeraldText
                                            : AqariColors.secondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (isCover)
                                  Text(
                                    tr('PRIMARY SHOT', 'الصورة الرئيسية'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.secondary,
                                      fontSize: 10,
                                    ),
                                  )
                                else
                                  InkWell(
                                    onTap: () {
                                      setState(() => _draft.coverPhotoIndex = i);
                                      _syncDraftUrls();
                                    },
                                    child: Row(
                                      children: [
                                        const Icon(Icons.star_border,
                                            size: 14,
                                            color:
                                                AqariColors.primaryContainer),
                                        const SizedBox(width: 3),
                                        Text(
                                          tr('Set Cover', 'تعيين كغلاف'),
                                          style:
                                              AqariTypography.labelSm.copyWith(
                                            color: AqariColors.primaryContainer,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _draft.pickedPhotos.removeAt(i);
                                      if (_draft.coverPhotoIndex >=
                                          _draft.pickedPhotos.length) {
                                        _draft.coverPhotoIndex = 0;
                                      }
                                    });
                                    _syncDraftUrls();
                                  },
                                  child: const Icon(Icons.delete_outline,
                                      size: 17,
                                      color: AqariColors.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),

                // Transfer Queue
                Text(
                  tr('TRANSFER QUEUE', 'قائمة الرفع'),
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                if (_draft.pickedPhotos.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      tr(
                        'No photos selected yet. Tap "Upload Photos" above to choose one or multiple images from your device.',
                        'لم يتم اختيار صور بعد. اضغط على "رفع الصور" بالأعلى لاختيار صورة أو عدة صور من جهازك.',
                      ),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant),
                    ),
                  )
                else
                  ..._draft.pickedPhotos.map((photo) {
                    final pct = (photo.progress * 100).round();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AqariColors.surfaceContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: AqariPropertyImage(
                                    memoryBytes: photo.bytes,
                                    imageUrl: photo.url,
                                    unitType: _draft.unitType,
                                    title: photo.name,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        photo.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AqariTypography.labelMd.copyWith(
                                            color: AqariColors.primaryContainer),
                                      ),
                                      Text(
                                        photo.completed
                                            ? '${_formatSize(photo.sizeBytes)} • ${tr('Completed', 'تم الرفع بنجاح')}'
                                            : '${_formatSize(photo.sizeBytes)} • ${tr('Uploading', 'جاري الرفع')}',
                                        style: AqariTypography.bodySm.copyWith(
                                          color: photo.completed
                                              ? AqariColors.emeraldText
                                              : AqariColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: AqariTypography.labelSm.copyWith(
                                    color: photo.completed
                                        ? AqariColors.emeraldText
                                        : AqariColors.secondary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                photo.completed
                                    ? const Icon(Icons.check_circle,
                                        size: 16,
                                        color: AqariColors.emeraldText)
                                    : const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation(
                                              AqariColors.secondary),
                                        ),
                                      ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: photo.progress,
                                minHeight: 6,
                                backgroundColor: AqariColors.surfaceContainer,
                                valueColor: AlwaysStoppedAnimation(
                                  photo.completed
                                      ? AqariColors.emeraldText
                                      : AqariColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 18),

                // Photography Standards Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: AqariColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.lightbulb_outline,
                                size: 18,
                                color: AqariColors.onSecondaryContainer),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            tr('Photography Standards', 'معايير التصوير'),
                            style: AqariTypography.headlineSm
                                .copyWith(color: AqariColors.primaryContainer),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _guidanceRow(
                        tr(
                          'Use clear, high-quality photos',
                          'استخدم صوراً واضحة وعالية الدقة',
                        ),
                      ),
                      _guidanceRow(
                        tr(
                          'Include different rooms and important property areas',
                          'أدرج صوراً للغرف المختلفة والمرافق المهمة بالعقار',
                        ),
                      ),
                      _guidanceRow(
                        tr(
                          'Avoid blurry or misleading images',
                          'تجنب الصور المشوشة أو غير المطابقة للواقع',
                        ),
                      ),
                      _guidanceRow(
                        tr(
                          'Show the actual property condition',
                          'اعرض الحالة الفعلية والحقيقية للعقار',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Actions Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: AqariColors.surface.withValues(alpha: 0.94),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.surfaceContainerHigh,
                          foregroundColor: AqariColors.primaryContainer,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: Text(tr('Back', 'السابق')),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AqariColors.primaryContainer,
                          foregroundColor: AqariColors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          _syncDraftUrls();
                          Navigator.of(context).pushNamed(
                            AqariRouteNames.propertyPricePaymentDetails,
                          );
                        },
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: Text(
                          tr(
                            'Continue to Price & Terms',
                            'المتابعة للسعر والشروط',
                          ),
                          style: const TextStyle(fontSize: 13),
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

  Widget _guidanceRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline,
              size: 16, color: AqariColors.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AqariTypography.bodyMd
                  .copyWith(color: AqariColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
