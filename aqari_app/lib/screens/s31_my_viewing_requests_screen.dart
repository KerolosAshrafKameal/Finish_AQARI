import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class MyViewingRequestsScreen extends StatefulWidget {
  const MyViewingRequestsScreen({super.key});

  @override
  State<MyViewingRequestsScreen> createState() =>
      _MyViewingRequestsScreenState();
}

class _MyViewingRequestsScreenState extends State<MyViewingRequestsScreen> {
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    AqariAppState.instance.addListener(_onStateChanged);
    Future.microtask(() => AqariSupabaseService.instance.loadCatalogAndUserData());
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AqariAppState.instance.removeListener(_onStateChanged);
    super.dispose();
  }

  List<Map<String, dynamic>> get _cards {
    return AqariAppState.instance.viewingRequests.map((v) {
      final rawStatus = v.status.toLowerCase();
      final st = (rawStatus == 'approved' ||
              rawStatus == 'contracted' ||
              rawStatus == 'payment_submitted' ||
              rawStatus == 'seller_paid')
          ? 'confirmed'
          : ((rawStatus == 'declined' ||
                  rawStatus == 'not_contracted' ||
                  rawStatus == 'completed' ||
                  rawStatus == 'cancelled')
              ? 'completed'
              : 'pending');
      final String badge = switch (rawStatus) {
        'approved' => tr('CONFIRMED', 'مؤكد'),
        'contracted' => tr('CONTRACT SIGNED', 'تم التعاقد'),
        'not_contracted' => tr('NOT CONTRACTED', 'لم يتم التعاقد'),
        'payment_submitted' => tr('FUNDS SENT', 'تم إرسال المبلغ'),
        'seller_paid' => tr('SELLER PAID', 'تم دفع البائع'),
        'completed' => tr('HANDOVER CONFIRMED ✓', 'تم الاستلام والدفع ✓'),
        'declined' || 'cancelled' => tr('CANCELLED / CLOSED', 'ملغي / مرفوض'),
        _ => tr('PENDING CONFIRMATION', 'بانتظار التأكيد'),
      };
      return {
        'viewingId': v.viewingId,
        'unitId': v.unitId,
        'rawStatus': rawStatus,
        'status': st,
        'badge': badge,
        'ref': '${tr('Ref', 'مرجع')} #VR-${v.viewingId}',
        'title': v.localizedUnitTitle,
        'loc': v.locationLabel,
        'dateLabel': tr('Preferred:', 'التاريخ المفضل:'),
        'dateVal': v.preferredDate,
        'timeLabel': tr('Time:', 'الوقت:'),
        'timeVal': v.preferredSlot,
        'note': v.notes.isNotEmpty
            ? v.notes
            : tr('Awaiting confirmation from listing agent', 'بانتظار تأكيد مستشار العقار'),
        'host': '${v.requesterName} (${tr('Verified AQARI', 'عقاري موثق')})',
        'visitedOn': v.preferredDate,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _cards
        .where((c) => _filter == 'all' || c['status'] == _filter)
        .toList();

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.primaryContainer,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Text(
          tr('My Viewing Requests', 'طلبات المعاينة الخاصة بي'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primaryContainer,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: AqariProfileAvatar(radius: 15),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                'Keep track of your property visits.',
                'تابع زياراتك ومعايناتك العقارية بسهولة.',
              ),
              style: AqariTypography.bodyMd.copyWith(
                color: AqariColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),

            // Filter Pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _ViewFilterPill(
                    label: tr('All (3)', 'الكل (3)'),
                    active: _filter == 'all',
                    onTap: () => setState(() => _filter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  _ViewFilterPill(
                    label: tr('Pending (1)', 'قيد الانتظار (1)'),
                    dotColor: AqariColors.secondary,
                    active: _filter == 'pending',
                    onTap: () => setState(() => _filter = 'pending'),
                  ),
                  const SizedBox(width: 8),
                  _ViewFilterPill(
                    label: tr('Confirmed (1)', 'مؤكدة (1)'),
                    dotColor: AqariColors.emeraldText,
                    active: _filter == 'confirmed',
                    onTap: () => setState(() => _filter = 'confirmed'),
                  ),
                  const SizedBox(width: 8),
                  _ViewFilterPill(
                    label: tr('Completed (1)', 'مكتملة (1)'),
                    dotColor: AqariColors.outline,
                    active: _filter == 'completed',
                    onTap: () => setState(() => _filter = 'completed'),
                  ),
                  const SizedBox(width: 8),
                  _ViewFilterPill(
                    label: tr('Cancelled (0)', 'ملغاة (0)'),
                    active: _filter == 'cancelled',
                    onTap: () => setState(() => _filter = 'cancelled'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            if (filtered.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AqariColors.surfaceContainer,
                      child: const Icon(
                        Icons.event_busy,
                        color: AqariColors.outline,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr('No Visits Found', 'لا توجد زيارات'),
                      style: AqariTypography.headlineSm.copyWith(
                        color: AqariColors.primaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr(
                        'There are no viewing appointments matching this status category.',
                        'لا توجد مواعيد معاينة مطابقة لهذه الحالة.',
                      ),
                      style: AqariTypography.bodySm.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...filtered.map((card) {
                final status = card['status']!;
                final bool isPending = status == 'pending';
                final bool isConfirmed = status == 'confirmed';
                final bool isCompleted = status == 'completed';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AqariColors.primaryContainer.withValues(
                            alpha: 0.06,
                          ),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            AqariPropertyImage(
                              unitId: (card['unitId'] as int?) ??
                                  (card['title'] ?? '').hashCode,
                              unitType: (card['title'] ?? 'Villa').toString(),
                              title: (card['title'] ?? '').toString(),
                              width: double.infinity,
                              height: 170,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              right: 10,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isPending
                                          ? AqariColors.secondaryContainer
                                          : isConfirmed
                                              ? AqariColors
                                                  .surfaceContainerLowest
                                              : AqariColors
                                                  .surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      card['badge'].toString(),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: isPending
                                            ? AqariColors.onSecondaryContainer
                                            : isConfirmed
                                                ? AqariColors.emeraldText
                                                : AqariColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AqariColors.primaryContainer
                                          .withValues(alpha: 0.88),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      card['ref'].toString(),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card['title'].toString(),
                                style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primaryContainer,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 15,
                                    color: AqariColors.secondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      card['loc'].toString(),
                                      style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (!isCompleted) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AqariColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${card['dateLabel']} ${card['dateVal']}',
                                        style: AqariTypography.labelMd.copyWith(
                                          color: AqariColors.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${card['timeLabel']} ${card['timeVal']}',
                                        style: AqariTypography.labelMd.copyWith(
                                          color: AqariColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ] else ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AqariColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${tr('Visited on:', 'تاريخ الزيارة:')} ${card['visitedOn']}',
                                    style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              if (isPending) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AqariColors.secondaryFixed
                                        .withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    card['note'].toString(),
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      tr('View Property ↗', 'عرض العقار ↗'),
                                      style: AqariTypography.labelMd.copyWith(
                                        color: AqariColors.secondary,
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AqariColors.primaryContainer,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: () {
                                        AqariAppState.instance.selectedViewingId =
                                            card['viewingId'] as int;
                                        Navigator.of(context)
                                            .pushNamed(
                                              AqariRouteNames
                                                  .viewingRequestDetails,
                                            );
                                      },
                                      child: Text(
                                        tr('View Details →', 'عرض التفاصيل ←'),
                                      ),
                                    ),
                                  ],
                                ),
                              ] else if (isConfirmed) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AqariColors.surfaceContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${tr('Host:', 'المضيف:')} ${card['host']}',
                                    style: AqariTypography.bodySm.copyWith(
                                      color: AqariColors.primaryContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  height: 44,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AqariColors.primaryContainer,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () {
                                      AqariAppState.instance.selectedViewingId =
                                          card['viewingId'] as int;
                                      Navigator.of(context)
                                          .pushNamed(
                                            AqariRouteNames.viewingRequestDetails,
                                          );
                                    },
                                    child: Text(
                                      tr('View Details →', 'عرض التفاصيل ←'),
                                    ),
                                  ),
                                ),
                                if (card['rawStatus'] == 'contracted') ...[
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 44,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AqariColors.secondary,
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.payments_outlined, size: 17),
                                      onPressed: () async {
                                        final unitId = card['unitId'] as int;
                                        final unit = AqariAppState.instance.allUnits.firstWhere(
                                          (u) => u.unitId == unitId,
                                          orElse: () => AqariAppState.instance.selectedUnit,
                                        );
                                        final amt = unit.downPayment > 0
                                            ? unit.downPayment
                                            : unit.listedPrice;
                                        try {
                                          await AqariSupabaseService.instance
                                              .submitInvestorEscrowTransfer(
                                            viewingId: card['viewingId'] as int,
                                            unit: unit,
                                            amountEgp: amt,
                                          );
                                          if (mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  tr(
                                                    'Investment funds submitted! Awaiting Admin confirmation.',
                                                    'تم إرسال مبلغ الاستثمار! بانتظار تأكيد الأدمن.',
                                                  ),
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          if (mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text(e.toString())),
                                            );
                                          }
                                        }
                                      },
                                      label: Text(
                                        tr(
                                          'Send Investment Funds',
                                          'إرسال مبلغ الاستثمار',
                                        ),
                                      ),
                                    ),
                                  ),
                                ] else if (card['rawStatus'] == 'payment_submitted' ||
                                    card['rawStatus'] == 'seller_paid') ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AqariColors.emeraldBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      card['rawStatus'] == 'seller_paid'
                                          ? tr(
                                              'Seller received funds — awaiting Admin property handover confirmation.',
                                              'تم تأكيد استلام البائع للفلوس — بانتظار تأكيد استلام المستثمر للعقار.',
                                            )
                                          : tr(
                                              'Funds submitted — awaiting Admin confirmation for seller payout & property receipt.',
                                              'تم إرسال الفلوس — بانتظار تأكيد الأدمن لوصول الفلوس للبائع واستلام العقار.',
                                            ),
                                      style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.emeraldText,
                                      ),
                                    ),
                                  ),
                                ],
                              ] else ...[
                                SizedBox(
                                  width: double.infinity,
                                  height: 44,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AqariColors.surfaceContainerHighest,
                                      foregroundColor:
                                          AqariColors.primaryContainer,
                                      elevation: 0,
                                    ),
                                    onPressed: () {
                                      AqariAppState.instance.selectedViewingId =
                                          card['viewingId'] as int;
                                      Navigator.of(context)
                                          .pushNamed(
                                            AqariRouteNames.viewingRequestDetails,
                                          );
                                    },
                                    child: Text(
                                      tr('View Details →', 'عرض التفاصيل ←'),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

            // Bottom Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AqariColors.secondaryContainer,
                    child: const Icon(
                      Icons.villa_outlined,
                      color: AqariColors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(
                      'Looking for another home?',
                      'هل تبحث عن منزل آخر؟',
                    ),
                    style: AqariTypography.headlineSm.copyWith(
                      color: AqariColors.primaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Properties you request to visit will appear here. Browse our curated high-end portfolio.',
                      'ستظهر هنا العقارات التي تطلب زيارتها. تصفح محفظتنا العقارية الفاخرة المختارة.',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: 220,
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.primaryContainer,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.explore),
                      child: Text(
                        tr('Explore Properties', 'استكشف العقارات'),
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
}

class _ViewFilterPill extends StatelessWidget {
  final String label;
  final Color? dotColor;
  final bool active;
  final VoidCallback onTap;

  const _ViewFilterPill({
    required this.label,
    required this.active,
    required this.onTap,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active
              ? AqariColors.primaryContainer
              : AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            if (dotColor != null && !active) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AqariTypography.labelMd.copyWith(
                color: active ? Colors.white : AqariColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
