import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class Onboarding02Screen extends StatelessWidget {
  const Onboarding02Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          final v = details.primaryVelocity ?? 0;
          if (v < -200) {
            Navigator.of(context).pushNamed(AqariRouteNames.onboarding03);
          } else if (v > 200) {
            Navigator.of(context).maybePop();
          }
        },
        child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              // Top Nav & Logo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 22),
                    color: AqariColors.onSurface,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AqariRouteNames.login),
                    child: Text(
                      tr('Skip', 'تخطي'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Hero Visual with Floating AI Valuation Card
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    Image.asset(
                      'assets/images/villa_hero.png',
                      width: double.infinity,
                      height: 360,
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
                              AqariColors.primary.withValues(alpha: 0.78),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      right: 14,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AqariColors.surfaceContainerLowest
                                  .withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('SHEIKH ZAYED • GOLF DUPLEX', 'الشيخ زايد • دوبلكس جولف'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.onSurface,
                                fontSize: 9,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AqariColors.primary.withValues(alpha: 0.78),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('● LIVE INDEX', '● مؤشر مباشر'),
                              style: AqariTypography.labelSm.copyWith(
                                color: Colors.white,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLowest.withValues(
                            alpha: 0.96,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tr('AQARI AI ESTIMATE', 'تقدير عقاري الذكي'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.secondary,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AqariColors.tertiaryFixed.withValues(
                                      alpha: 0.25,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    tr('8.6% Below Market', 'أقل من السوق بـ 8.6%'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.emeraldText,
                                      fontSize: 9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AqariColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tr('ASKING PRICE', 'السعر المطلوب'),
                                          style: AqariTypography.labelSm
                                              .copyWith(
                                                color: AqariColors
                                                    .onSurfaceVariant,
                                                fontSize: 9,
                                              ),
                                        ),
                                        Text(
                                          '18,500,000 ${tr('EGP', 'ج.م')}',
                                          style: AqariTypography.labelLg
                                              .copyWith(
                                                color: AqariColors.onSurface,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AqariColors.secondaryFixed
                                          .withValues(alpha: 0.38),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tr('AI MARKET VALUE', 'القيمة السوقية المقدرة'),
                                          style: AqariTypography.labelSm
                                              .copyWith(
                                                color: AqariColors.secondary,
                                                fontSize: 9,
                                              ),
                                        ),
                                        Text(
                                          '16,900,000 ${tr('EGP', 'ج.م')}',
                                          style: AqariTypography.labelLg
                                              .copyWith(
                                                color: AqariColors
                                                    .onSecondaryFixed,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tr('Prime Value Assessment verified', 'تم التحقق من التقييم العادل'),
                                  style: AqariTypography.bodySm.copyWith(
                                    color: AqariColors.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                ),
                                Text(
                                  tr('SHEIKH ZAYED, CAIRO', 'الشيخ زايد، القاهرة'),
                                  style: AqariTypography.labelSm.copyWith(
                                    color: AqariColors.secondary,
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              Text(
                tr('— INTELLIGENT VALUATION —', '— التقييم العقاري الذكي —'),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.secondary,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tr('Make Smarter Property Decisions', 'اتخذ قرارات عقارية أذكى'),
                style: AqariTypography.headlineLg.copyWith(
                  color: AqariColors.primaryContainer,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  'Compare asking prices with AI-powered market estimates and discover better real estate opportunities.',
                  'قارن الأسعار المطلوبة بتقديرات السوق المدعومة بالذكاء الاصطناعي واكتشف أفضل الفرص.',
                ),
                style: AqariTypography.bodyMd.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // 3-Step Indicator (Step 2 active)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AqariColors.surfaceDim,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 28,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AqariColors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AqariColors.surfaceDim,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.primaryContainer,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(
                    context,
                  ).pushNamed(AqariRouteNames.onboarding03),
                  child: Text(
                    tr('Next →', 'التالي ←'),
                    style: AqariTypography.labelLg.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Text(
                      tr('← Back', '→ السابق'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  GestureDetector(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AqariRouteNames.login),
                    child: Text(
                      tr(
                        'Already have an account? Sign In',
                        'لديك حساب بالفعل؟ تسجيل الدخول',
                      ),
                      style: AqariTypography.bodySm.copyWith(
                        color: AqariColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
