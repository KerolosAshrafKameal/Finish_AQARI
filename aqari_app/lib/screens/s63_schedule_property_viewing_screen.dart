import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class SchedulePropertyViewingScreen extends StatefulWidget {
  const SchedulePropertyViewingScreen({super.key});

  @override
  State<SchedulePropertyViewingScreen> createState() =>
      _SchedulePropertyViewingScreenState();
}

class _SchedulePropertyViewingScreenState
    extends State<SchedulePropertyViewingScreen> {
  int? _selectedDateIdx;
  int? _selectedWindowIdx;
  bool _submitting = false;
  bool _loadingSlots = false;
  String? _slotError;
  String? _phoneError;
  late final TextEditingController _phoneCtrl;
  final TextEditingController _notesCtrl = TextEditingController();

  static const List<String> _isoDates = [
    '2026-12-17',
    '2026-12-18',
    '2026-12-19',
    '2026-12-20',
    '2026-12-21',
    '2026-12-22',
  ];

  static String _normalize11EgyptDigits(String raw) {
    var d = AqariNumericValidator.normalizeDigits(raw)
        .replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('20') && d.length >= 12) {
      d = '0${d.substring(2)}';
    }
    if (d.length > 11) {
      d = d.substring(0, 11);
    }
    return d;
  }

  @override
  void initState() {
    super.initState();
    _phoneCtrl = TextEditingController(
      text: _normalize11EgyptDigits(AqariAppState.instance.currentUserPhone),
    );
    Future.microtask(_loadBookedSlots);
  }

  Future<void> _loadBookedSlots() async {
    if (!mounted) return;
    setState(() => _loadingSlots = true);
    final unitId = AqariAppState.instance.selectedUnit.unitId;
    await AqariSupabaseService.instance.fetchBookedViewingSlots(unitId);
    if (!mounted) return;
    setState(() => _loadingSlots = false);
  }

  List<_DateOption> _buildDates() => [
        _DateOption(
          tr('Thu', 'خميس'),
          '17',
          tr('Thursday, December 17, 2026', 'الخميس، 17 ديسمبر 2026'),
        ),
        _DateOption(
          tr('Fri', 'جمعة'),
          '18',
          tr('Friday, December 18, 2026', 'الجمعة، 18 ديسمبر 2026'),
        ),
        _DateOption(
          tr('Sat', 'سبت'),
          '19',
          tr('Saturday, December 19, 2026', 'السبت، 19 ديسمبر 2026'),
        ),
        _DateOption(
          tr('Sun', 'أحد'),
          '20',
          tr('Sunday, December 20, 2026', 'الأحد، 20 ديسمبر 2026'),
        ),
        _DateOption(
          tr('Mon', 'إثنين'),
          '21',
          tr('Monday, December 21, 2026', 'الإثنين، 21 ديسمبر 2026'),
        ),
        _DateOption(
          tr('Tue', 'ثلاثاء'),
          '22',
          tr('Tuesday, December 22, 2026', 'الثلاثاء، 22 ديسمبر 2026'),
        ),
      ];

  List<_WindowOption> _buildWindows() => [
        _WindowOption(
          '10:00 AM - 12:00 PM',
          tr('Morning Window', 'الفترة الصباحية'),
          tr('10:00 AM – 12:00 PM', '10:00 ص – 12:00 م'),
          Icons.wb_sunny,
        ),
        _WindowOption(
          '01:00 PM - 03:00 PM',
          tr('Afternoon Window', 'فترة الظهيرة'),
          tr('01:00 PM – 03:00 PM', '01:00 م – 03:00 م'),
          Icons.light_mode,
        ),
        _WindowOption(
          '03:30 PM - 05:30 PM',
          tr('Late Afternoon', 'فترة العصر'),
          tr('03:30 PM – 05:30 PM', '03:30 م – 05:30 م'),
          Icons.wb_twilight,
        ),
        _WindowOption(
          '05:30 PM - 07:00 PM',
          tr('Sunset Tour', 'جولة الغروب'),
          tr('05:30 PM – 07:00 PM', '05:30 م – 07:00 م'),
          Icons.nights_stay,
        ),
      ];

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _openSuccessModal() async {
    if (_submitting || _selectedDateIdx == null || _selectedWindowIdx == null) {
      return;
    }
    final unit = AqariAppState.instance.selectedUnit;
    if (AqariAppState.instance.isOwnUnit(unit)) {
      setState(() {
        _slotError = tr(
          'This is your own listing. You cannot book a viewing or inquire on it.',
          'هذا العقار مملوك لك ولا يمكنك حجز معاينة أو إرسال استفسار عليه.',
        );
      });
      return;
    }
    final rawPhone = AqariNumericValidator.normalizeDigits(_phoneCtrl.text.trim());
    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (rawPhone.isEmpty ||
        rawPhone == 'Not provided' ||
        rawPhone == 'غير مسجل') {
      setState(() {
        _phoneError = tr(
          'Phone number is required to book a viewing request.',
          'رقم الهاتف مطلوب لتأكيد حجز طلب المعاينة.',
        );
      });
      return;
    }
    final phoneTypeErr = AqariNumericValidator.validatePhoneText(rawPhone);
    if (phoneTypeErr != null) {
      setState(() => _phoneError = phoneTypeErr);
      return;
    }
    if (digits.length != 11) {
      setState(() {
        _phoneError = tr(
          'Phone number must be exactly 11 digits.',
          'رقم الهاتف يجب أن يتكون من 11 رقماً بالضبط.',
        );
      });
      return;
    }
    final dateIdx = _selectedDateIdx!;
    final windowIdx = _selectedWindowIdx!;
    final dates = _buildDates();
    final windows = _buildWindows();
    final chosenDate = dates[dateIdx];
    final chosenWindow = windows[windowIdx];

    setState(() {
      _submitting = true;
      _slotError = null;
      _phoneError = null;
    });

    try {
      await AqariSupabaseService.instance.submitViewingRequest(
        unit: unit,
        preferredDate: _isoDates[dateIdx],
        preferredSlot: chosenWindow.canonicalKey,
        requesterPhone: rawPhone,
        notes: _notesCtrl.text.trim(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _selectedWindowIdx = null;
        _slotError = tr(
          'This viewing slot is no longer available. Only unbooked dates and time slots are shown below.',
          'هذا الموعد لم يعد متاحاً لأنه محجوز بالفعل. المواعيد الظاهرة أدناه هي المتاحة فقط.',
        );
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _selectedWindowIdx = null;
    });
    showModalBottomSheet(
      context: context,
      backgroundColor: AqariColors.surfaceContainerLowest,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AqariColors.secondaryFixed.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle,
                  size: 38, color: AqariColors.secondary),
            ),
            const SizedBox(height: 14),
            Text(
              tr('Viewing Request Sent', 'تم إرسال طلب المعاينة'),
              style: AqariTypography.headlineMd
                  .copyWith(color: AqariColors.primary),
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'Your preferred viewing window has been submitted to the exclusive listing agent. Confirmed shortly via SMS & notifications.',
                'تم إرسال الموعد المفضل لديك إلى مستشار العقار، وسيصلك التأكيد قريباً عبر الإشعارات.',
              ),
              textAlign: TextAlign.center,
              style: AqariTypography.bodyMd
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          tr('Scheduled Property:', 'العقار المحدد:'),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant)),
                      Flexible(
                        child: Text(
                            unit.localizedTitle,
                            overflow: TextOverflow.ellipsis,
                            style: AqariTypography.labelMd
                                .copyWith(color: AqariColors.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('Target Window:', 'الموعد المختار:'),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant)),
                      Text(
                        '${tr('Dec', 'ديسمبر')} ${chosenDate.day} • ${chosenWindow.range.split('–').first.trim()}',
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(
                    context,
                  ).pushNamed(AqariRouteNames.myViewingRequests);
                },
                child: Text(
                    tr('View Request in Concierge', 'عرض الطلب في حسابي')),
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
    final appState = AqariAppState.instance;
    final unit = appState.selectedUnit;
    final dates = _buildDates();
    final windows = _buildWindows();
    final selectedDateIdx = _selectedDateIdx;
    final selectedIso = selectedDateIdx != null ? _isoDates[selectedDateIdx] : null;
    final availableWindowIndices = <int>[
      if (selectedIso != null)
        for (int i = 0; i < windows.length; i++)
          if (!appState.isViewingSlotBooked(
            unit.unitId,
            selectedIso,
            windows[i].canonicalKey,
          ))
            i,
    ];
    final activeWindowIdx = (_selectedWindowIdx != null &&
            availableWindowIndices.contains(_selectedWindowIdx))
        ? _selectedWindowIdx
        : null;
    final chosenDate = selectedDateIdx != null ? dates[selectedDateIdx] : null;
    final chosenWindow = activeWindowIdx != null ? windows[activeWindowIdx] : null;

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.onSurface),
          onPressed: () => Navigator.maybePop(context),
        ),
        centerTitle: true,
        title: Text(
          tr('Schedule Property Viewing', 'تحديد موعد معاينة'),
          style: AqariTypography.headlineSm
              .copyWith(color: AqariColors.onSurface, fontSize: 17),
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
              children: [
                const Icon(Icons.calendar_month,
                    size: 18, color: AqariColors.secondary),
                const SizedBox(width: 6),
                Text(
                  tr('AQARI PRIVATE VIEWING', 'معاينة خاصة من عقاري'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr('Schedule a Viewing', 'حجز موعد معاينة'),
              style: AqariTypography.headlineLg
                  .copyWith(color: AqariColors.primaryContainer),
            ),
            const SizedBox(height: 4),
            Text(
              tr(
                'Choose a convenient time window to experience this architectural residence in person.',
                'اختر الفترة الزمنية المناسبة لك لزيارة العقار ومعاينته على الطبيعة.',
              ),
              style: AqariTypography.bodyMd
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),

            // 1. Property Summary Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 92,
                        height: 92,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: AqariPropertyImage(
                                unit: unit,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AqariColors.primaryContainer
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  unit.unitType,
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onPrimary,
                                      fontSize: 9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              unit.projectName.toUpperCase(),
                              style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondary, fontSize: 10),
                            ),
                            Text(
                              unit.localizedTitle,
                              style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary, fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              unit.locationLabel,
                              style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  unit.formattedPriceEgp,
                                  style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.primaryContainer),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  tr('EGP', 'ج.م'),
                                  style: AqariTypography.labelSm
                                      .copyWith(color: AqariColors.secondary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _specItem(
                          Icons.square_foot,
                          '${unit.areaSqm.round()} ${tr('m²', 'م²')}',
                        ),
                        _specItem(
                          Icons.bed_outlined,
                          '${unit.bedrooms} ${tr('Beds', 'غرف')}',
                        ),
                        _specItem(
                          Icons.bathtub_outlined,
                          '${unit.bathrooms} ${tr('Baths', 'حمام')}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 1. Date Selection
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _stepTitle('1', tr('Select Preferred Date', 'اختر التاريخ المفضل')),
                Text(
                  tr('December 2026', 'ديسمبر 2026'),
                  style: AqariTypography.labelMd
                      .copyWith(color: AqariColors.secondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: dates.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final iso = _isoDates[i];
                  final freeCount = windows
                      .where(
                        (w) => !appState.isViewingSlotBooked(
                          unit.unitId,
                          iso,
                          w.canonicalKey,
                        ),
                      )
                      .length;
                  final isFull = freeCount == 0;
                  final active = selectedDateIdx == i && !isFull;
                  final d = dates[i];
                  return InkWell(
                    onTap: isFull
                        ? null
                        : () => setState(() {
                              _selectedDateIdx = i;
                              _selectedWindowIdx = null;
                              _slotError = null;
                            }),
                    borderRadius: BorderRadius.circular(14),
                    child: Opacity(
                      opacity: isFull ? 0.45 : 1.0,
                      child: Container(
                        width: 64,
                        decoration: BoxDecoration(
                          color: active
                              ? AqariColors.primaryContainer
                              : AqariColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              d.weekday,
                              style: AqariTypography.labelSm.copyWith(
                                color: active
                                    ? AqariColors.secondaryFixed
                                    : AqariColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              d.day,
                              style: AqariTypography.headlineSm.copyWith(
                                color: active
                                    ? AqariColors.onPrimary
                                    : AqariColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isFull
                                  ? tr('Full', 'مكتمل')
                                  : tr('$freeCount left', '$freeCount متاح'),
                              style: AqariTypography.labelSm.copyWith(
                                fontSize: 9,
                                color: active
                                    ? AqariColors.secondaryFixed
                                    : AqariColors.emeraldText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 14, color: AqariColors.secondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tr(
                      'Only available dates & unbooked time windows are shown. Booked slots are hidden automatically.',
                      'تظهر فقط الأيام والمواعيد المتاحة غير المحجوزة. أي موعد يحجزه مشتري آخر يختفي تلقائياً.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 2. Time Window Selection
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _stepTitle(
                  '2',
                  tr('Select Available Time Slot', 'اختر الموعد المتاح'),
                ),
                if (selectedIso != null)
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
                      tr(
                        '${availableWindowIndices.length} available',
                        '${availableWindowIndices.length} متاح',
                      ),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.emeraldText,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
            if (_slotError != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AqariColors.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_busy,
                      size: 18,
                      color: AqariColors.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _slotError!,
                        style: AqariTypography.bodySm.copyWith(
                          color: AqariColors.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            if (_loadingSlots)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (selectedIso == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.touch_app_outlined,
                      size: 18,
                      color: AqariColors.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr(
                          'Select a day above first to view available time slots (none pre-selected).',
                          'اختر اليوم أولاً من الأعلى لعرض المواعيد المتاحة (لا يوجد موعد محدد مسبقاً).',
                        ),
                        style: AqariTypography.bodySm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else if (availableWindowIndices.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AqariColors.errorContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  tr(
                    'All time slots on this date are booked. Please choose another date.',
                    'جميع المواعيد في هذا اليوم محجوزة بالفعل. يرجى اختيار يوم آخر.',
                  ),
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onErrorContainer,
                  ),
                ),
              )
            else
              ...availableWindowIndices.map((i) {
                final active = activeWindowIdx == i;
                final w = windows[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => setState(() {
                      _selectedWindowIdx = i;
                      _slotError = null;
                    }),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: active
                            ? AqariColors.primaryContainer
                            : AqariColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: active
                                  ? AqariColors.secondaryFixed
                                      .withValues(alpha: 0.2)
                                  : AqariColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              w.icon,
                              size: 20,
                              color: active
                                  ? AqariColors.secondaryFixed
                                  : AqariColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.title,
                                  style: AqariTypography.labelLg.copyWith(
                                    color: active
                                        ? AqariColors.onPrimary
                                        : AqariColors.primary,
                                  ),
                                ),
                                Text(
                                  w.range,
                                  style: AqariTypography.bodySm.copyWith(
                                    color: active
                                        ? AqariColors.primaryFixedDim
                                        : AqariColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            active
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 21,
                            color: active
                                ? AqariColors.secondaryFixed
                                : AqariColors.surfaceContainerHighest,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.verified_user_outlined,
                      size: 17, color: AqariColors.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr(
                        'This is a preferred request window. No time is confirmed until agreed upon with the verified property representative.',
                        'هذه الفترة تمثل طلبك المفضل، ويتم تأكيد الموعد النهائي بعد موافقة ممثل العقار.',
                      ),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 3. Contact Information
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _stepTitle('3', tr('Contact Information', 'بيانات التواصل')),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AqariColors.emeraldBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr('✓ Verified Buyer', '✓ مشتري موثق'),
                    style: AqariTypography.labelSm
                        .copyWith(color: AqariColors.emeraldText, fontSize: 10),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _readonlyField(
                    tr('FULL NAME', 'الاسم الكامل'),
                    Icons.person_outline,
                    appState.currentUserName,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        tr('PHONE NUMBER', 'رقم الهاتف'),
                        style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                      const Text(
                        ' *',
                        style: TextStyle(
                          color: AqariColors.error,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    onChanged: (v) {
                      final trimmed = AqariNumericValidator.normalizeDigits(v.trim());
                      String? err;
                      if (trimmed.isNotEmpty) {
                        if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
                          err = AqariNumericValidator.validatePhoneText(trimmed);
                        } else if (trimmed.length != 11) {
                          err = tr(
                            'Phone number must be exactly 11 digits.',
                            'رقم الهاتف يجب أن يتكون من 11 رقماً بالضبط.',
                          );
                        }
                      }
                      setState(() => _phoneError = err);
                    },
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        size: 18,
                        color: AqariColors.onSurfaceVariant,
                      ),
                      hintText: tr(
                        'e.g., +20 10XXXXXXXX',
                        'مثال: 010XXXXXXXX',
                      ),
                      hintStyle: AqariTypography.bodySm
                          .copyWith(color: AqariColors.outlineVariant),
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      errorText: _phoneError,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: _phoneError != null
                            ? const BorderSide(color: AqariColors.error, width: 1.4)
                            : BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: _phoneError != null
                            ? const BorderSide(color: AqariColors.error, width: 1.4)
                            : BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: _phoneError != null
                              ? AqariColors.error
                              : AqariColors.primary,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr(
                      'SPECIAL INQUIRIES OR GATE NOTES (OPTIONAL)',
                      'ملاحظات خاصة أو تصريح البوابة (اختياري)',
                    ),
                    style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.onSurfaceVariant, fontSize: 10),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: tr(
                        'e.g., Would prefer compound gate clearance instructions in advance and viewing the private garden area.',
                        'مثال: يفضل إرسال تصريح بوابة الكمبوند مسبقاً ومعاينة الحديقة الخاصة.',
                      ),
                      hintStyle: AqariTypography.bodySm
                          .copyWith(color: AqariColors.outlineVariant),
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Request Summary
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('REQUEST SUMMARY', 'ملخص الطلب'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.secondary)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                            tr('Pending Host Approval', 'بانتظار موافقة المالك'),
                            style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSecondaryContainer,
                                fontSize: 10)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _summaryLine(
                    tr('Property', 'العقار'),
                    AqariAppState.instance.selectedUnit.localizedTitle,
                  ),
                  const SizedBox(height: 6),
                  _summaryLine(
                    tr('Preferred Date', 'التاريخ المفضل'),
                    chosenDate?.fullLabel ??
                        tr('Not selected yet', 'لم يتم الاختيار بعد'),
                  ),
                  const SizedBox(height: 6),
                  _summaryLine(
                    tr('Requested Window', 'الفترة المختارة'),
                    chosenWindow?.range ??
                        tr('Not selected yet', 'لم يتم الاختيار بعد'),
                  ),
                  const SizedBox(height: 6),
                  _summaryLine(
                    tr('Viewing Guest', 'الزائر'),
                    AqariAppState.instance.currentUserName,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // CTAs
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
                onPressed: (_submitting ||
                        chosenDate == null ||
                        chosenWindow == null)
                    ? null
                    : _openSuccessModal,
                icon: _submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send, size: 18),
                label: Text(
                  _submitting
                      ? tr('Sending Request...', 'جاري إرسال الطلب...')
                      : tr('Send Viewing Request', 'إرسال طلب المعاينة'),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: Text(tr('Cancel & Return', 'إلغاء وعودة'),
                    style: AqariTypography.labelMd
                        .copyWith(color: AqariColors.onSurfaceVariant)),
              ),
            ),
            Center(
              child: Text(
                tr(
                  'No viewing fees required • Direct agent & seller coordination',
                  'بدون رسوم للمعاينة • تنسيق مباشر مع المالك والوسيط',
                ),
                style: AqariTypography.labelSm
                    .copyWith(color: AqariColors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AqariColors.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(text,
            style: AqariTypography.labelMd
                .copyWith(color: AqariColors.onSurfaceVariant)),
      ],
    );
  }

  Widget _stepTitle(String num, String title) {
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: AqariColors.secondary.withValues(alpha: 0.14),
          child: Text(num,
              style: AqariTypography.labelSm
                  .copyWith(color: AqariColors.secondary)),
        ),
        const SizedBox(width: 8),
        Text(title,
            style:
                AqariTypography.headlineSm.copyWith(color: AqariColors.primary)),
      ],
    );
  }

  Widget _readonlyField(String label, IconData? icon, String val,
      {bool verified = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AqariTypography.labelSm
                .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 10)),
        const SizedBox(height: 5),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AqariColors.onSurfaceVariant),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(val,
                    style: AqariTypography.bodyMd
                        .copyWith(color: AqariColors.onSurface)),
              ),
              if (verified)
                const Icon(Icons.verified,
                    size: 18, color: AqariColors.emeraldText),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryLine(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k,
            style: AqariTypography.bodySm
                .copyWith(color: AqariColors.onSurfaceVariant)),
        Flexible(
          child: Text(v,
              textAlign: TextAlign.right,
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.primary)),
        ),
      ],
    );
  }
}

class _DateOption {
  final String weekday;
  final String day;
  final String fullLabel;

  const _DateOption(this.weekday, this.day, this.fullLabel);
}

class _WindowOption {
  final String canonicalKey;
  final String title;
  final String range;
  final IconData icon;

  const _WindowOption(this.canonicalKey, this.title, this.range, this.icon);
}
