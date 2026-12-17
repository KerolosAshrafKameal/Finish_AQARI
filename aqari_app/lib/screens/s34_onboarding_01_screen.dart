import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class Onboarding01Screen extends StatelessWidget {
  const Onboarding01Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) < -200) {
            Navigator.of(context).pushNamed(AqariRouteNames.onboarding02);
          }
        },
        child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          child: Column(
            children: [
              // Top Bar: Logo + Skip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AqariRouteNames.login),
                    child: Text(
                      tr('SKIP', 'تخطي'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.onSurfaceVariant,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Framed Luxury Estate Card
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  children: [
                    Image.asset(
                      'assets/images/villa_hero.png',
                      width: double.infinity,
                      height: 310,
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
                                alpha: 0.35,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 14,
                      left: 14,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.93),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: AqariColors.primaryContainer
                                  .withValues(alpha: 0.08),
                              child: const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: AqariColors.gold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('New Cairo', 'القاهرة الجديدة'),
                                    style: AqariTypography.labelMd.copyWith(
                                      color: AqariColors.primaryContainer,
                                    ),
                                  ),
                                  Text(
                                    tr('Signature Compound Villa', 'فيلا كمبوند فاخرة'),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AqariColors.gold.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                tr('PRIME', 'مميز'),
                                style: AqariTypography.labelSm.copyWith(
                                  color: AqariColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Editorial Copy
              Text(
                tr('— DISCOVER EGYPT\'S FINEST —', '— اكتشف أرقى عقارات مصر —'),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.secondary,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr('Find Your Perfect Property', 'اعثر على عقارك المثالي'),
                style: AqariTypography.headlineLg.copyWith(
                  color: AqariColors.primaryContainer,
                  fontSize: 28,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                tr(
                  'Explore a curated range of high-end estates across Egypt and discover the place that truly feels like home.',
                  'استكشف مجموعة مختارة من العقارات الفاخرة في مصر واعثر على المكان المثالي لك.',
                ),
                style: AqariTypography.bodyMd.copyWith(
                  color: AqariColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // 3-Step Indicator (Step 1 active)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AqariColors.primaryContainer,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.of(
                    context,
                  ).pushNamed(AqariRouteNames.onboarding02),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tr('Next', 'التالي'),
                        style: AqariTypography.labelLg.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: AqariColors.gold,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tr('Already have an account? ', 'لديك حساب بالفعل؟ '),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AqariRouteNames.login),
                    child: Text(
                      tr('Sign in', 'تسجيل الدخول'),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.primaryContainer,
                        decoration: TextDecoration.underline,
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
