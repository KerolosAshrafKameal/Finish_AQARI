import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String _selectedLang = AqariAppState.instance.locale;

  @override
  Widget build(BuildContext context) {
    final isAr = _selectedLang == 'ar';
    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: Stack(
        children: [
          // Subtle ambient background glow circles matching HTML
          Positioned(
            top: -110,
            right: -110,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AqariColors.gold.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -90,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AqariColors.primaryContainer.withValues(alpha: 0.05),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  // Main centered hero & language cards
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Official AQARI Logo (transparent container)
                            SizedBox(
                              width: 210,
                              height: 120,
                              child: Image.asset(
                                'assets/images/logo.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Headline in active selected language only
                            Text(
                              isAr ? 'مرحباً بك في عقاري' : 'Welcome to AQARI',
                              textDirection:
                                  isAr ? TextDirection.rtl : TextDirection.ltr,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                color: AqariColors.primaryContainer,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Gold Diamond Divider Accent
                            SizedBox(
                              width: 120,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.transparent,
                                            AqariColors.gold,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Transform.rotate(
                                    angle: 0.785398,
                                    child: Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: AqariColors.gold,
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            AqariColors.gold,
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Tagline in active selected language only
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                isAr
                                    ? 'اكتشف العقارات واتخذ قرارات عقارية أكثر ذكاءً.'
                                    : 'Discover properties and make smarter real estate decisions.',
                                textAlign: TextAlign.center,
                                textDirection: isAr
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: AqariColors.slateCustom,
                                ),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Section Header
                            Text(
                              isAr
                                  ? 'اختر لغتك المفضلة'
                                  : 'CHOOSE YOUR PREFERRED LANGUAGE',
                              textDirection:
                                  isAr ? TextDirection.rtl : TextDirection.ltr,
                              style: TextStyle(
                                fontSize: isAr ? 13 : 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: isAr ? 0 : 1.0,
                                color: AqariColors.goldDark,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Option 1: English (always shown in English)
                            _LanguageCard(
                              isSelected: _selectedLang == 'en',
                              flagEmoji: '🇬🇧',
                              title: 'English',
                              badgeText: isAr ? 'افتراضي' : 'Default',
                              badgeGold: true,
                              subtitle: isAr
                                  ? 'واجهة من اليسار إلى اليمين'
                                  : 'Left-to-Right interface (LTR)',
                              subtitleRtl: isAr,
                              onTap: () {
                                setState(() => _selectedLang = 'en');
                                AqariAppState.instance.setLocale('en');
                              },
                            ),
                            const SizedBox(height: 14),

                            // Option 2: Arabic (always shown in Arabic)
                            _LanguageCard(
                              isSelected: _selectedLang == 'ar',
                              flagEmoji: '🇪🇬',
                              title: 'العربية',
                              badgeText: isAr ? 'مصر' : 'Egypt',
                              badgeGold: false,
                              subtitle: isAr
                                  ? 'واجهة من اليمين إلى اليسار'
                                  : 'Right-to-Left interface (RTL)',
                              subtitleRtl: isAr,
                              onTap: () {
                                setState(() => _selectedLang = 'ar');
                                AqariAppState.instance.setLocale('ar');
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom CTA Footer
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        AqariAppState.instance.setLocale(_selectedLang);
                        AqariSupabaseService.instance
                            .updatePreferredLocale(_selectedLang);
                        Navigator.of(
                          context,
                        ).pushNamed(AqariRouteNames.onboarding01);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AqariColors.primaryContainer,
                        foregroundColor: AqariColors.onPrimary,
                        elevation: 6,
                        shadowColor:
                            AqariColors.primaryContainer.withValues(alpha: 0.25),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AqariColors.navyLight),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isAr ? 'متابعة' : 'Continue',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward,
                            size: 20,
                            color: AqariColors.gold,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Settings note
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.settings_outlined,
                        size: 14,
                        color: AqariColors.goldDark,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          isAr
                              ? 'يمكنك تغيير اللغة لاحقاً من الإعدادات'
                              : 'You can easily change this later in Settings',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: AqariColors.slateCustom
                                .withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Home indicator bar
                  Container(
                    width: 128,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AqariColors.charcoal.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(999),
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
}

class _LanguageCard extends StatelessWidget {
  final bool isSelected;
  final String flagEmoji;
  final String title;
  final String badgeText;
  final bool badgeGold;
  final String subtitle;
  final bool subtitleRtl;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.isSelected,
    required this.flagEmoji,
    required this.title,
    required this.badgeText,
    required this.badgeGold,
    required this.subtitle,
    required this.subtitleRtl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AqariColors.surfaceContainerLowest
              : AqariColors.surfaceContainerLowest.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AqariColors.gold
                : const Color(0xFFDCD7CC).withValues(alpha: 0.7),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: AqariColors.gold.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF4EFE6),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AqariColors.gold.withValues(alpha: 0.2),
                ),
              ),
              child: Text(flagEmoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AqariColors.primaryContainer,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeGold
                              ? AqariColors.gold.withValues(alpha: 0.15)
                              : AqariColors.slateCustom.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: badgeGold
                                ? AqariColors.goldDark
                                : AqariColors.slateCustom,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    textDirection:
                        subtitleRtl ? TextDirection.rtl : TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AqariColors.slateCustom,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AqariColors.gold : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AqariColors.gold
                      : AqariColors.slateCustom.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
