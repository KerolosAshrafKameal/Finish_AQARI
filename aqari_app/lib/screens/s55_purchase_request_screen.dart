import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PurchaseRequestScreen extends StatefulWidget {
  const PurchaseRequestScreen({super.key});

  @override
  State<PurchaseRequestScreen> createState() => _PurchaseRequestScreenState();
}

class _PurchaseRequestScreenState extends State<PurchaseRequestScreen> {
  bool _acknowledged = true;
  bool _submitting = false;
  final TextEditingController _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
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
          icon: const Icon(Icons.arrow_back,
              size: 22, color: AqariColors.primaryContainer),
          onPressed: () => Navigator.maybePop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              tr('Purchase Request', 'طلب شراء'),
              style: AqariTypography.headlineSm.copyWith(
                  color: AqariColors.primaryContainer, fontSize: 17),
            ),
            Text(
              tr('AQARI EXCLUSIVE', 'حصري عبر عقاري'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 1.5,
                fontSize: 9,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step 1 of 3
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('STEP 1 OF 3', 'الخطوة 1 من 3'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.secondary,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  tr('Intent & Verification', 'إبداء الرغبة والتحقق'),
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: const LinearProgressIndicator(
                value: 0.33,
                minHeight: 6,
                backgroundColor: AqariColors.surfaceContainerHigh,
                valueColor:
                    AlwaysStoppedAnimation(AqariColors.primaryContainer),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.verified_user_outlined,
                    size: 20, color: AqariColors.secondary),
                const SizedBox(width: 6),
                Text(
                  tr('Purchase Request', 'طلب شراء'),
                  style: AqariTypography.headlineSm
                      .copyWith(color: AqariColors.primaryContainer),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              tr(
                'Review your selected property before continuing.',
                'راجع العقار المختار قبل المتابعة.',
              ),
              style: AqariTypography.bodyMd
                  .copyWith(color: AqariColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),

            // Selected Property Summary Card
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.05),
                    blurRadius: 12,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 185,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AqariPropertyImage(
                          unit: AqariAppState.instance.selectedUnit,
                          fit: BoxFit.cover,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.25),
                                Colors.transparent,
                                AqariColors.primary.withValues(alpha: 0.65),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Wrap(
                            spacing: 6,
                            children: [
                              _pill(
                                tr(
                                  '• Available for Purchase',
                                  '• متاح للشراء',
                                ),
                                AqariColors.surfaceContainerLowest
                                    .withValues(alpha: 0.94),
                                AqariColors.onSurface,
                              ),
                              _pill(
                                tr('Townhouse • Sale', 'تاون هاوس • للبيع'),
                                AqariColors.primaryContainer
                                    .withValues(alpha: 0.85),
                                AqariColors.onPrimary,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.verified,
                                    size: 13, color: AqariColors.tertiaryFixed),
                                const SizedBox(width: 4),
                                Text(
                                  tr(
                                    'Verified Availability • Active Listing',
                                    'توفر موثق • عرض نشط',
                                  ),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: Colors.white, fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'Modern Lakeview Townhouse',
                            'تاون هاوس حديث مطل على البحيرة',
                          ),
                          style: AqariTypography.headlineSm
                              .copyWith(color: AqariColors.primaryContainer),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 15, color: AqariColors.secondary),
                            const SizedBox(width: 4),
                            Text(
                              tr(
                                'Swan Lake, Fifth Settlement, New Cairo',
                                'سوان ليك، التجمع الخامس، القاهرة الجديدة',
                              ),
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 3.6,
                          children: [
                            _attrChip(
                              Icons.square_foot,
                              tr('340 m² Area', 'مساحة 340 م²'),
                            ),
                            _attrChip(
                              Icons.bed_outlined,
                              tr('4 Bedrooms', '4 غرف نوم'),
                            ),
                            _attrChip(
                              Icons.bathtub_outlined,
                              tr('4 Bathrooms', '4 حمامات'),
                            ),
                            _attrChip(
                              Icons.water_outlined,
                              tr('Lake View', 'إطلالة على البحيرة'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AqariColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('ASKING PRICE', 'السعر المطلوب'),
                                    style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onSurfaceVariant,
                                        fontSize: 9),
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '16,500,000',
                                        style: AqariTypography.headlineLg
                                            .copyWith(
                                                color: AqariColors
                                                    .primaryContainer),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        tr('EGP', 'ج.م'),
                                        style: AqariTypography.labelLg.copyWith(
                                            color: AqariColors.secondary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AqariColors.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  tr('Exclusive Resale', 'إعادة بيع حصرية'),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                      fontSize: 10),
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

            // Buyer Information Card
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
                      Row(
                        children: [
                          const Icon(Icons.badge_outlined,
                              size: 19, color: AqariColors.primaryContainer),
                          const SizedBox(width: 6),
                          Text(
                            tr('Buyer Information', 'بيانات المشتري'),
                            style: AqariTypography.labelLg
                                .copyWith(color: AqariColors.primaryContainer),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AqariColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('✓ Verified Buyer', '✓ مشتري موثق'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.onSecondaryContainer),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'The details from your verified AQARI account will be attached to this purchase request.',
                      'سيتم إرفاق بيانات حسابك الموثق في عقاري مع طلب الشراء هذا.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  _infoTile(
                    tr('Full Name', 'الاسم الكامل'),
                    AqariAppState.instance.displayName,
                  ),
                  const SizedBox(height: 6),
                  _infoTile(
                    tr('Phone Number', 'رقم الهاتف'),
                    AqariAppState.instance.currentUserPhone.isNotEmpty
                        ? AqariAppState.instance.currentUserPhone
                        : tr('No phone registered', 'لم يُسجل رقم هاتف'),
                  ),
                  const SizedBox(height: 6),
                  _infoTile(
                    tr('Email Address', 'البريد الإلكتروني'),
                    AqariAppState.instance.currentUserEmail.isNotEmpty
                        ? AqariAppState.instance.currentUserEmail
                        : tr('No email linked', 'لا يوجد بريد مسجل'),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(AqariRouteNames.editProfile),
                      icon: const Icon(Icons.tune,
                          size: 14, color: AqariColors.secondary),
                      label: Text(
                        tr(
                          'Edit profile details if needed',
                          'تعديل بيانات الملف الشخصي عند الحاجة',
                        ),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.secondary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Confirm Your Interest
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
                    children: [
                      const Icon(Icons.assignment_turned_in_outlined,
                          size: 19, color: AqariColors.primaryContainer),
                      const SizedBox(width: 6),
                      Text(
                        tr('Confirm Your Interest', 'تأكيد رغبتك في الشراء'),
                        style: AqariTypography.labelLg
                            .copyWith(color: AqariColors.primaryContainer),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'You are about to initiate a purchase request for this property. This expresses your intent to purchase and prepares the customized transaction file.',
                      'أنت على وشك بدء طلب شراء لهذا العقار، مما يعبّر عن رغبتك في الشراء ويجهّز ملف المعاملة المخصص لك.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr(
                          'Purchasing Preferences or Notes',
                          'تفضيلات أو ملاحظات الشراء',
                        ),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                      Text(
                        tr('Optional', 'اختياري'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: tr(
                        'Add any specific purchasing preferences, preferred financing method, or questions for the sales advisor (optional)...',
                        'أضف أي تفضيلات خاصة بالشراء أو طريقة التمويل المفضلة أو استفسارات لمستشار المبيعات (اختياري)...',
                      ),
                      hintStyle: AqariTypography.bodySm
                          .copyWith(color: AqariColors.outline),
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Important Purchasing Notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AqariColors.secondary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.description_outlined,
                        size: 18, color: AqariColors.secondary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'Important Purchasing Notice',
                            'تنويه هام حول الشراء',
                          ),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primaryContainer),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tr(
                            'Submitting this request does not complete the purchase or require immediate payment. The next step is reviewing the financial breakdown, payment schedules, and following the official legal process.',
                            'تقديم هذا الطلب لا يعني إتمام الشراء ولا يتطلب دفعاً فورياً. الخطوة التالية هي مراجعة التفاصيل المالية وجداول السداد واتباع الإجراءات القانونية الرسمية.',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Confirmation Checkbox
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: CheckboxListTile(
                value: _acknowledged,
                activeColor: AqariColors.primaryContainer,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  tr(
                    'I have reviewed the selected property specifications and confirm my intent to proceed.',
                    'لقد راجعت مواصفات العقار المختار وأؤكد رغبتي في المتابعة.',
                  ),
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.onSurface),
                ),
                onChanged: (v) => setState(() => _acknowledged = v ?? false),
              ),
            ),
            const SizedBox(height: 16),

            // CTA Buttons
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
                onPressed: (_acknowledged && !_submitting)
                    ? () async {
                        setState(() => _submitting = true);
                        await AqariSupabaseService.instance
                            .createPurchaseRequest(
                          unit: AqariAppState.instance.selectedUnit,
                          sellerCapacity: AqariAppState.instance.selectedUnit.sellerType == 'developer'
                              ? 'Developer Direct'
                              : 'Direct Owner',
                        );
                        if (!mounted) return;
                        setState(() => _submitting = false);
                        if (!context.mounted) return;
                        Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.purchaseFinancialSummary);
                      }
                    : null,
                icon: _submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.arrow_forward, size: 19),
                label: Text(
                  _submitting
                      ? tr('Creating Purchase Request...', 'جاري إنشاء طلب الشراء...')
                      : tr(
                          'Continue to Financial Summary',
                          'المتابعة إلى الملخص المالي',
                        ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AqariColors.surfaceContainer,
                  foregroundColor: AqariColors.onSurfaceVariant,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.maybePop(context),
                child: Text(
                  tr(
                    'Cancel & Return to Property',
                    'إلغاء والعودة إلى العقار',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline,
                    size: 15, color: AqariColors.secondary),
                const SizedBox(width: 6),
                Text(
                  tr(
                    'Confidential Egyptian Luxury Transaction Protocol',
                    'بروتوكول المعاملات العقارية الفاخرة السرية في مصر',
                  ),
                  style: AqariTypography.labelSm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: AqariTypography.labelSm.copyWith(color: fg, fontSize: 10),
      ),
    );
  }

  Widget _attrChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AqariColors.secondary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: AqariTypography.labelMd
                  .copyWith(color: AqariColors.onSurface, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String k, String v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            k,
            style: AqariTypography.bodySm
                .copyWith(color: AqariColors.onSurfaceVariant),
          ),
          Text(
            v,
            style: AqariTypography.labelMd
                .copyWith(color: AqariColors.primaryContainer),
          ),
        ],
      ),
    );
  }
}
