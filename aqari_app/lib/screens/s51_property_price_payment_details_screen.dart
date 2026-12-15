import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';

class PropertyPricePaymentDetailsScreen extends StatefulWidget {
  const PropertyPricePaymentDetailsScreen({super.key});

  @override
  State<PropertyPricePaymentDetailsScreen> createState() =>
      _PropertyPricePaymentDetailsScreenState();
}

class _PropertyPricePaymentDetailsScreenState
    extends State<PropertyPricePaymentDetailsScreen> {
  int _paymentMode = 0; // 0: Cash Only, 1: Installments
  final TextEditingController _askingPriceCtrl =
      TextEditingController(text: '8,500,000');
  final TextEditingController _downPaymentCtrl =
      TextEditingController(text: '1,500,000');
  final TextEditingController _durationCtrl =
      TextEditingController(text: '60');
  final TextEditingController _monthlyCtrl =
      TextEditingController(text: '116,000');
  bool _attemptedReview = false;
  final TextEditingController _notesCtrl = TextEditingController(
    text:
        'Delivery payment of 10% on handover, 8% maintenance deposit payable 6 months prior to key handover.',
  );

  @override
  void dispose() {
    _askingPriceCtrl.dispose();
    _downPaymentCtrl.dispose();
    _durationCtrl.dispose();
    _monthlyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _paymentMethodLabel() {
    if (_paymentMode == 0) return tr('Cash Only', 'كاش فقط');
    return tr('Flexible Installments', 'تقسيط');
  }

  @override
  Widget build(BuildContext context) {
    final bool showInstallments = _paymentMode != 0;

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              size: 22, color: AqariColors.onSurface),
          onPressed: () => Navigator.maybePop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              tr('AQARI SELLER', 'عقاري للمالك'),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
                letterSpacing: 1.5,
                fontSize: 9,
              ),
            ),
            Text(
              tr('Price & Payment Details', 'تفاصيل السعر والدفع'),
              style: AqariTypography.headlineSm
                  .copyWith(color: AqariColors.primary, fontSize: 16),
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step 5 of 5 Progress Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          tr('STEP 5 OF 5', 'الخطوة 5 من 5'),
                          style: AqariTypography.labelSm.copyWith(
                            color: AqariColors.secondary,
                            letterSpacing: 1.3,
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
                            tr('100% Ready', 'جاهز 100%'),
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
                    value: 1.0,
                    minHeight: 6,
                    backgroundColor: AqariColors.surfaceContainerHigh,
                    valueColor:
                        AlwaysStoppedAnimation(AqariColors.primaryContainer),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr('Price & Payment Details', 'تفاصيل السعر والدفع'),
                  style: AqariTypography.headlineMd
                      .copyWith(color: AqariColors.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Set the asking price and provide available payment details.',
                    'حدد السعر المطلوب ووفر تفاصيل خطط الدفع المتاحة.',
                  ),
                  style: AqariTypography.bodyMd
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),

                // 1. Asking Price Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AqariColors.primaryContainer
                            .withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            tr('Asking Price', 'السعر المطلوب'),
                            style: AqariTypography.labelLg
                                .copyWith(color: AqariColors.primary),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('EGP', 'ج.م'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.secondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _askingPriceCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        style: AqariTypography.headlineSm
                            .copyWith(color: AqariColors.primary),
                        decoration: InputDecoration(
                          errorText: (_attemptedReview || _askingPriceCtrl.text.trim().isNotEmpty)
                              ? AqariNumericValidator.validateNumberText(
                                  _askingPriceCtrl.text,
                                  min: 1,
                                )
                              : null,
                          suffixText: tr('EGP', 'ج.م'),
                          suffixStyle: AqariTypography.labelMd
                              .copyWith(color: AqariColors.onSurfaceVariant),
                          filled: true,
                          fillColor: AqariColors.surfaceContainerLow,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: AqariNumericValidator.validateNumberText(
                                      _askingPriceCtrl.text,
                                      required: _attemptedReview,
                                      min: 1,
                                    ) !=
                                    null
                                ? const BorderSide(
                                    color: AqariColors.error,
                                    width: 1.5,
                                  )
                                : BorderSide.none,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.info_outline,
                              size: 15, color: AqariColors.secondary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              tr(
                                'Enter the total asking price in Egyptian Pounds.',
                                'أدخل إجمالي السعر المطلوب بالجنيه المصري.',
                              ),
                              style: AqariTypography.bodySm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Payment Options
                Text(
                  tr('Payment Options', 'خيارات الدفع'),
                  style: AqariTypography.labelLg
                      .copyWith(color: AqariColors.primary),
                ),
                Text(
                  tr(
                    'Select payment method accepted for this property',
                    'اختر طريقة الدفع المقبولة لهذا العقار',
                  ),
                  style: AqariTypography.bodySm
                      .copyWith(color: AqariColors.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _optionTile(
                        0,
                        Icons.payments_outlined,
                        tr('Cash Only', 'كاش فقط'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _optionTile(
                        1,
                        Icons.calendar_month_outlined,
                        tr('Installments', 'تقسيط'),
                      ),
                    ),
                  ],
                ),

                // Dynamic Installment Fields
                if (showInstallments) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AqariColors.primaryContainer
                              .withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr('Down Payment (EGP)', 'المقدم (ج.م)'),
                              style: AqariTypography.labelMd
                                  .copyWith(color: AqariColors.primary),
                            ),
                            Text(
                              tr('Upfront', 'دفعة تعاقد'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.secondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _downPaymentCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            errorText: AqariNumericValidator.validateNumberText(
                              _downPaymentCtrl.text,
                              required: _attemptedReview,
                              min: 0,
                            ),
                            suffixText: tr('EGP', 'ج.م'),
                            filled: true,
                            fillColor: AqariColors.surfaceContainerLow,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: AqariNumericValidator.validateNumberText(
                                        _downPaymentCtrl.text,
                                        required: _attemptedReview,
                                        min: 0,
                                      ) !=
                                      null
                                  ? const BorderSide(
                                      color: AqariColors.error,
                                      width: 1.5,
                                    )
                                  : BorderSide.none,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          tr(
                            'Initial upfront payment required at contract signing.',
                            'الدفعة المقدمة المطلوبة عند توقيع العقد.',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr('Duration (Months)', 'المدة (بالأشهر)'),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primary),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _durationCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            errorText: AqariNumericValidator.validateNumberText(
                              _durationCtrl.text,
                              allowDecimal: false,
                              required: _attemptedReview,
                              min: 1,
                            ),
                            suffixText: tr('mos', 'شهر'),
                            suffixIcon: const Icon(Icons.schedule,
                                size: 19, color: AqariColors.onSurfaceVariant),
                            filled: true,
                            fillColor: AqariColors.surfaceContainerLow,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: AqariNumericValidator.validateNumberText(
                                        _durationCtrl.text,
                                        allowDecimal: false,
                                        required: _attemptedReview,
                                        min: 1,
                                      ) !=
                                      null
                                  ? const BorderSide(
                                      color: AqariColors.error,
                                      width: 1.5,
                                    )
                                  : BorderSide.none,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr(
                            'Installment Amount (Periodic)',
                            'قيمة القسط الدوري',
                          ),
                          style: AqariTypography.labelMd
                              .copyWith(color: AqariColors.primary),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _monthlyCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            errorText: AqariNumericValidator.validateNumberText(
                              _monthlyCtrl.text,
                              required: _attemptedReview,
                              min: 0,
                            ),
                            suffixText: tr('EGP', 'ج.م'),
                            suffixIcon: const Icon(Icons.event_repeat,
                                size: 19, color: AqariColors.onSurfaceVariant),
                            filled: true,
                            fillColor: AqariColors.surfaceContainerLow,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: AqariNumericValidator.validateNumberText(
                                        _monthlyCtrl.text,
                                        required: _attemptedReview,
                                        min: 0,
                                      ) !=
                                      null
                                  ? const BorderSide(
                                      color: AqariColors.error,
                                      width: 1.5,
                                    )
                                  : BorderSide.none,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(
                                'Additional Terms & Maintenance',
                                'شروط إضافية ووديعة الصيانة',
                              ),
                              style: AqariTypography.labelMd
                                  .copyWith(color: AqariColors.primary),
                            ),
                            Text(
                              tr('Optional', 'اختياري'),
                              style: AqariTypography.labelSm
                                  .copyWith(color: AqariColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _notesCtrl,
                          maxLines: 3,
                          decoration: InputDecoration(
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
                ],
                const SizedBox(height: 18),

                // 3. Payment Terms Summary Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AqariColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.receipt_long,
                                  size: 19, color: AqariColors.secondary),
                              const SizedBox(width: 6),
                              Text(
                                tr(
                                  'Payment Terms Summary',
                                  'ملخص شروط الدفع',
                                ),
                                style: AqariTypography.labelLg
                                    .copyWith(color: AqariColors.primary),
                              ),
                            ],
                          ),
                          Text(
                            tr('VERIFIED', 'موثق'),
                            style: AqariTypography.labelSm
                                .copyWith(color: AqariColors.secondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _summaryRow(
                        tr('Total Asking Price', 'إجمالي السعر المطلوب'),
                        tr('8,500,000 EGP', '8,500,000 ج.م'),
                      ),
                      const Divider(height: 16),
                      _summaryRow(
                        tr('Payment Method', 'طريقة الدفع'),
                        _paymentMethodLabel(),
                        goldVal: true,
                      ),
                      const Divider(height: 16),
                      _summaryRow(
                        tr('Down Payment', 'المقدم'),
                        tr('1,500,000 EGP (17.6%)', '1,500,000 ج.م (17.6%)'),
                      ),
                      const Divider(height: 16),
                      _summaryRow(
                        tr('Installment Period', 'مدة التقسيط'),
                        tr('5 Years (20 Quarters)', '5 سنوات (20 ربع سنوي)'),
                      ),
                      const Divider(height: 16),
                      _summaryRow(
                        tr('Monthly Equivalent', 'المكافئ الشهري'),
                        tr('~116,000 EGP', '~116,000 ج.م'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 4. Seller Disclaimer
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color:
                        AqariColors.secondaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified_user_outlined,
                          size: 18, color: AqariColors.secondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tr(
                            'Payment details are provided directly by the seller and should be verified before making any commitments or legal contract deposits.',
                            'تُقدَّم تفاصيل الدفع مباشرة من المالك ويجب التحقق منها قبل سداد أي التزامات أو مقدمات تعاقد.',
                          ),
                          style: AqariTypography.bodySm
                              .copyWith(color: AqariColors.onSecondaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Fixed Bottom Actions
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
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.surfaceContainerHigh,
                        foregroundColor: AqariColors.primary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back, size: 17),
                      label: Text(tr('Back', 'السابق')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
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
                          final askErr = AqariNumericValidator.validateNumberText(
                            _askingPriceCtrl.text,
                            min: 1,
                          );
                          final dpErr = _paymentMode == 1
                              ? AqariNumericValidator.validateNumberText(
                                  _downPaymentCtrl.text,
                                  min: 0,
                                )
                              : null;
                          final durErr = _paymentMode == 1
                              ? AqariNumericValidator.validateNumberText(
                                  _durationCtrl.text,
                                  allowDecimal: false,
                                  min: 1,
                                )
                              : null;
                          final moErr = _paymentMode == 1
                              ? AqariNumericValidator.validateNumberText(
                                  _monthlyCtrl.text,
                                  min: 0,
                                )
                              : null;
                          final firstErr = askErr ?? dpErr ?? durErr ?? moErr;
                          if (firstErr != null) {
                            setState(() => _attemptedReview = true);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  backgroundColor: AqariColors.error,
                                  content: Text(firstErr),
                                ),
                              );
                            return;
                          }
                          final draft = AqariAppState.instance.ownerDraft;
                          final ask = AqariNumericValidator.parseStrictDouble(
                            _askingPriceCtrl.text,
                          )!;
                          final down = AqariNumericValidator.parseStrictDouble(
                                _downPaymentCtrl.text,
                              ) ??
                              0;
                          final monthly = AqariNumericValidator.parseStrictDouble(
                                _monthlyCtrl.text,
                              ) ??
                              0;
                          final dur = AqariNumericValidator.parseStrictInt(
                                _durationCtrl.text,
                              ) ??
                              60;
                          draft.listedPrice = ask;
                          draft.downPayment = _paymentMode == 0 ? ask : down;
                          draft.monthlyInstallment =
                              _paymentMode == 0 ? 0 : monthly;
                          draft.paymentMode = _paymentMode;
                          draft.durationMonths = _paymentMode == 0 ? 1 : dur;
                          Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.reviewPropertyListing);
                        },
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: Text(tr('Review Listing', 'مراجعة الإعلان')),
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

  Widget _optionTile(int idx, IconData icon, String label) {
    final active = _paymentMode == idx;
    return InkWell(
      onTap: () => setState(() => _paymentMode = idx),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: active
              ? AqariColors.primaryContainer
              : AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AqariColors.primaryContainer
                  .withValues(alpha: active ? 0.14 : 0.04),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: active
                  ? AqariColors.secondaryFixed
                  : AqariColors.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AqariTypography.labelMd.copyWith(
                color: active ? AqariColors.onPrimary : AqariColors.onSurface,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String val, {bool goldVal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AqariTypography.bodyMd
              .copyWith(color: AqariColors.onSurfaceVariant),
        ),
        Flexible(
          child: Text(
            val,
            textAlign: TextAlign.right,
            style: AqariTypography.labelLg.copyWith(
              color: goldVal ? AqariColors.secondary : AqariColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
