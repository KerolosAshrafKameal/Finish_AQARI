import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';
import '../widgets/aqari_property_image.dart';

class PurchaseFinancialSummaryScreen extends StatelessWidget {
  const PurchaseFinancialSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pr = AqariAppState.instance.selectedPurchaseRequest;
    final priceVal = pr.listedPrice.round().toString();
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
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Financial Summary', 'الملخص المالي'),
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.primary, fontSize: 17),
            ),
            Text(
              tr('AQARI Investment Portal', 'بوابة عقاري للاستثمار'),
              style: AqariTypography.bodySm
                  .copyWith(color: AqariColors.onSurfaceVariant, fontSize: 11),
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
            // Step 2 of 3 Progress Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: AqariColors.secondary,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '2',
                              style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.onSecondary, fontSize: 10),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tr(
                              'STEP 2 OF 3 • FINANCIAL ASSESSMENT',
                              'الخطوة 2 من 3 • التقييم المالي',
                            ),
                            style: AqariTypography.labelMd.copyWith(
                                color: AqariColors.primary, fontSize: 11),
                          ),
                        ],
                      ),
                      Text(
                        '66%',
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      value: 0.66,
                      minHeight: 6,
                      backgroundColor: AqariColors.surfaceContainerHigh,
                      valueColor: AlwaysStoppedAnimation(AqariColors.secondary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'Review the complete financial breakdown before initiating payment routing.',
                      'راجع التفاصيل المالية الكاملة قبل بدء إجراءات الدفع والتحويل.',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Property Snapshot Card
            Container(
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SizedBox(
                    height: 180,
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
                                Colors.transparent,
                                AqariColors.primary.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerLowest
                                  .withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('• Active Resale', '• إعادة بيع نشطة'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.secondary),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 10,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('FIFTH SETTLEMENT', 'التجمع الخامس'),
                                    style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.secondaryFixed),
                                  ),
                                  Text(
                                    pr.localizedUnitTitle,
                                    style: AqariTypography.headlineSm.copyWith(
                                        color: AqariColors.onPrimary),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    tr('Asking Price', 'السعر المطلوب'),
                                    style: AqariTypography.labelSm.copyWith(
                                        color: AqariColors.onPrimary
                                            .withValues(alpha: 0.8)),
                                  ),
                                  Text(
                                    '$priceVal ${tr('EGP', 'ج.م')}',
                                    style: AqariTypography.headlineSm.copyWith(
                                      color: AqariColors.onPrimary,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _miniAttr(Icons.square_foot, tr('340 m²', '340 م²')),
                        _miniAttr(Icons.bed_outlined, tr('4 Bedrooms', '4 غرف نوم')),
                        _miniAttr(Icons.bathtub_outlined, tr('4 Bathrooms', '4 حمامات')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Buyer Financial Breakdown
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 17,
                        backgroundColor: AqariColors.surfaceContainerHigh,
                        child: Icon(Icons.account_balance_wallet,
                            size: 17, color: AqariColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(
                                'Buyer Financial Breakdown',
                                'التفاصيل المالية للمشتري',
                              ),
                              style: AqariTypography.headlineSm.copyWith(
                                  color: AqariColors.primary, fontSize: 16),
                            ),
                            Text(
                              tr(
                                'Obligated settlement payable upon transaction signing',
                                'المستحق سداده عند توقيع عقود المعاملة',
                              ),
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _lineRow(
                    tr('Listed Property Price', 'السعر المعلن للعقار'),
                    '16,500,000 ${tr('EGP', 'ج.م')}',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            tr('Buyer Brokerage Rate', 'نسبة وساطة المشتري'),
                            style: AqariTypography.bodyMd
                                .copyWith(color: AqariColors.onSurfaceVariant),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '2.50%',
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.secondary),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        tr('Standard Approved Rate', 'النسبة القياسية المعتمدة'),
                        style: AqariTypography.labelSm
                            .copyWith(color: AqariColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _lineRow(
                    tr('Buyer Commission Amount', 'قيمة عمولة المشتري'),
                    '+ 412,500 ${tr('EGP', 'ج.م')}',
                    valueColor: AqariColors.secondary,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tr(
                        '[ Buyer Total = Listed Price + Buyer Commission ]',
                        '[ إجمالي المشتري = السعر المعلن + عمولة المشتري ]',
                      ),
                      textAlign: TextAlign.center,
                      style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant, fontSize: 10),
                    ),
                  ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(
                              'Total Payable by Buyer',
                              'الإجمالي المستحق على المشتري',
                            ),
                            style: AqariTypography.labelLg
                                .copyWith(color: AqariColors.primary),
                          ),
                          Text(
                            tr(
                              'Inclusive of brokerage dues',
                              'شاملاً مستحقات الوساطة العقارية',
                            ),
                            style: AqariTypography.bodySm
                                .copyWith(color: AqariColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: AqariColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '16,912,500 ${tr('EGP', 'ج.م')}',
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.secondaryFixed,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Seller Financial Breakdown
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
                      const CircleAvatar(
                        radius: 17,
                        backgroundColor: AqariColors.surfaceContainerHigh,
                        child: Icon(Icons.info_outline,
                            size: 17, color: AqariColors.secondary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(
                                'Seller Financial Breakdown',
                                'التفاصيل المالية للبائع',
                              ),
                              style: AqariTypography.labelLg
                                  .copyWith(color: AqariColors.primary),
                            ),
                            Text(
                              tr(
                                'Informational overview of seller net settlement',
                                'نظرة توضيحية على صافي تسوية البائع',
                              ),
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _lineRow(
                    tr('Gross Transaction Price', 'إجمالي قيمة الصفقة'),
                    '16,500,000 ${tr('EGP', 'ج.م')}',
                  ),
                  const SizedBox(height: 8),
                  _lineRow(
                    tr('Seller Commission (2.50%)', 'عمولة البائع (2.50%)'),
                    '- 412,500 ${tr('EGP', 'ج.م')}',
                    valueColor: AqariColors.error,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tr(
                        '[ Seller Net = Listed Price - Seller Commission ]',
                        '[ صافي البائع = السعر المعلن - عمولة البائع ]',
                      ),
                      textAlign: TextAlign.center,
                      style: AqariTypography.labelSm.copyWith(
                          color: AqariColors.onSurfaceVariant, fontSize: 10),
                    ),
                  ),
                  const Divider(height: 22),
                  _lineRow(
                    tr('Seller Net Proceeds', 'صافي مستحقات البائع'),
                    '16,087,500 ${tr('EGP', 'ج.م')}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Commission Transparency
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.verified,
                      size: 18, color: AqariColors.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            'AQARI Full Commission Transparency',
                            'شفافية العمولات الكاملة في عقاري',
                          ),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primary),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tr(
                            'AQARI charges a commission to both the buyer and the seller according to approved market regulations. Commissions are never combined into a single undisclosed sum.',
                            'تتقاضى عقاري عمولة من كل من المشتري والبائع وفقاً للوائح السوق المعتمدة، ولا يتم دمج العمولات أبداً في مبلغ واحد غير مفصح عنه.',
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
            const SizedBox(height: 14),

            // Grand Navy Payment Summary
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('FINAL BUYER PAYABLE', 'المبلغ النهائي على المشتري'),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.secondaryFixed),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color:
                              AqariColors.secondary.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr('Verified Approved Rate', 'نسبة معتمدة وموثقة'),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.secondaryFixed),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '16,912,500',
                        style: AqariTypography.headlineXl
                            .copyWith(color: AqariColors.onPrimary),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tr('EGP', 'ج.م'),
                        style: AqariTypography.headlineSm
                            .copyWith(color: AqariColors.secondaryFixed),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Includes the agreed listed purchase price of 16,500,000 EGP plus the approved 2.50% buyer brokerage commission (412,500 EGP).',
                      'يشمل سعر الشراء المتفق عليه البالغ 16,500,000 ج.م بالإضافة إلى عمولة الوساطة المعتمدة للمشتري بنسبة 2.50% (412,500 ج.م).',
                    ),
                    style: AqariTypography.bodySm
                        .copyWith(color: AqariColors.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primary,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushNamed(AqariRouteNames.bankTransferInstructions);
                },
                icon: const Icon(Icons.arrow_forward, size: 19),
                label: Text(
                  tr(
                    'Continue to Payment Instructions',
                    'المتابعة إلى تعليمات الدفع',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton.icon(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.keyboard_backspace,
                    size: 18, color: AqariColors.primary),
                label: Text(
                  tr('Back to Purchase Request', 'العودة إلى طلب الشراء'),
                  style: AqariTypography.labelMd
                      .copyWith(color: AqariColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                tr(
                  'CONFIDENTIAL TRANSACTION PROTOCOL • REAL ESTATE REGULATORY COMPLIANCE (EGP)',
                  'بروتوكول معاملة سرية • متوافق مع اللوائح التنظيمية العقارية (ج.م)',
                ),
                textAlign: TextAlign.center,
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.onSurfaceVariant,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniAttr(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AqariColors.secondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: AqariTypography.bodySm
              .copyWith(color: AqariColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _lineRow(String label, String val, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AqariTypography.bodyMd
              .copyWith(color: AqariColors.onSurfaceVariant),
        ),
        Text(
          val,
          style: AqariTypography.labelLg
              .copyWith(color: valueColor ?? AqariColors.primary),
        ),
      ],
    );
  }
}
