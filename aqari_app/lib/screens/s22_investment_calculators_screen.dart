import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class InvestmentCalculatorsScreen extends StatefulWidget {
  const InvestmentCalculatorsScreen({super.key});

  @override
  State<InvestmentCalculatorsScreen> createState() =>
      _InvestmentCalculatorsScreenState();
}

class _InvestmentCalculatorsScreenState
    extends State<InvestmentCalculatorsScreen> {
  String _mode = 'Investor Mode';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      body: Column(
        children: [
          // Top Header Shell
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
            color: AqariColors.surface.withValues(alpha: 0.94),
            child: SafeArea(
              bottom: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            tr('AQARI', 'عقاري'),
                            style: AqariTypography.headlineSm.copyWith(
                              color: AqariColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tr('CAPITAL', 'رأس المال'),
                            style: AqariTypography.labelSm.copyWith(
                              color: AqariColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Builder(
                            builder: (_) {
                              final fn = AqariAppState.instance.firstName;
                              return Text(
                                fn.isNotEmpty
                                    ? tr('Welcome, $fn', 'مرحباً، $fn')
                                    : tr('Welcome', 'مرحباً'),
                                style: AqariTypography.bodySm.copyWith(
                                  color: AqariColors.onSurfaceVariant,
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AqariColors.secondaryContainer.withValues(
                                alpha: 0.65,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tr('INVESTOR ▾', 'مستثمر ▾'),
                              style: AqariTypography.labelSm.copyWith(
                                color: AqariColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Stack(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pushNamed(
                              AqariRouteNames.notificationsCenter,
                            ),
                            icon: const Icon(
                              Icons.notifications_none,
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 11,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AqariColors.error,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const AqariProfileAvatar(radius: 16),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contextual Page Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: AqariColors.surfaceContainerLowest,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_back,
                                  size: 20,
                                  color: AqariColors.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(
                                      'Investment Calculators',
                                      'حاسبات الاستثمار',
                                    ),
                                    style: AqariTypography.headlineMd.copyWith(
                                      color: AqariColors.onSurface,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _mode = _mode == 'Investor Mode'
                                          ? 'Portfolio Mode'
                                          : 'Investor Mode';
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AqariColors.secondaryContainer,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.verified_user,
                                            size: 13,
                                            color: AqariColors
                                                .onSecondaryContainer,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _mode == 'Portfolio Mode'
                                                ? tr(
                                                    'PORTFOLIO MODE',
                                                    'وضع المحفظة',
                                                  )
                                                : tr(
                                                    'INVESTOR MODE',
                                                    'وضع المستثمر',
                                                  ),
                                            style: AqariTypography.labelSm
                                                .copyWith(
                                                  color: AqariColors
                                                      .onSecondaryContainer,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Card 1: Return on Investment (ROI)
                  _CalculatorToolCard(
                    pillIcon: Icons.trending_up,
                    pillLabel: tr('TOTAL RETURN', 'إجمالي العائد'),
                    pillBg: AqariColors.primaryFixed,
                    pillFg: AqariColors.onPrimaryFixed,
                    title: tr(
                      'Return on Investment (ROI)',
                      'العائد على الاستثمار (ROI)',
                    ),
                    icon: Icons.bar_chart_rounded,
                    description: tr(
                      'Estimate the potential return generated by your real-estate investment.',
                      'قدّر العائد الإجمالي المحتمل من استثمارك العقاري.',
                    ),
                    calloutIcon: Icons.account_balance_outlined,
                    calloutText: tr(
                      'Compare total initial cost—including down payment, fees, and finishing—against net rental income and projected resale returns.',
                      'قارن التكلفة الأولية شاملة المقدم والرسوم والتشطيب مقابل صافي دخل الإيجار وعائد إعادة البيع.',
                    ),
                    ctaLabel: tr('Calculate ROI', 'احسب العائد ROI'),
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.roiCalculator),
                  ),
                  const SizedBox(height: 16),

                  // Card 2: Rental Yield
                  _CalculatorToolCard(
                    pillIcon: Icons.payments_outlined,
                    pillLabel: tr('ANNUAL INCOME', 'الدخل السنوي'),
                    pillBg: AqariColors.secondaryContainer,
                    pillFg: AqariColors.onSecondaryContainer,
                    title: tr('Rental Yield', 'عائد الإيجار'),
                    icon: Icons.home_outlined,
                    description: tr(
                      'Estimate the rental income generated by a property compared with its investment cost.',
                      'احسب العائد الإيجاري المتوقع مقارنة بتكلفة شراء العقار.',
                    ),
                    calloutIcon: Icons.real_estate_agent_outlined,
                    calloutText: tr(
                      'Evaluate gross annual yield versus net yield after deducting service charges, maintenance, and vacancy buffers.',
                      'قيّم العائد الإجمالي مقابل الصافي بعد خصم مصروفات الصيانة والخدمات.',
                    ),
                    ctaLabel: tr('Calculate Rental Yield', 'احسب عائد الإيجار'),
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.rentalYieldCalculator),
                  ),
                  const SizedBox(height: 16),

                  // Quick Link: Saved Investment Calculations
                  InkWell(
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AqariRouteNames.savedInvestmentCalculations),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AqariColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.bookmark,
                              color: AqariColors.onSecondaryContainer,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr(
                                    'Saved Investment Calculations',
                                    'الحسابات الاستثمارية المحفوظة',
                                  ),
                                  style: AqariTypography.labelLg.copyWith(
                                    color: AqariColors.onSurface,
                                  ),
                                ),
                                Text(
                                  tr(
                                    '3 Saved Calculations • Compare & Reopen',
                                    '3 حسابات محفوظة • قارن وأعد الفتح',
                                  ),
                                  style: AqariTypography.bodySm.copyWith(
                                    color: AqariColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AqariColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Disclaimer
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 18,
                          color: AqariColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tr(
                              'Estimates are calculated strictly from user-entered assumptions for illustrative planning and do not guarantee future financial returns.',
                              'تعتمد التقديرات على الافتراضات المدخلة للتخطيط التوضيحي فقط ولا تمثل ضماناً لعوائد مستقبلية.',
                            ),
                            style: AqariTypography.bodySm.copyWith(
                              color: AqariColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Investor Bottom Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: AqariColors.surface.withValues(alpha: 0.96),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _CalcNavTab(
                    icon: Icons.dashboard_outlined,
                    label: tr('Dashboard', 'الرئيسية'),
                  ),
                  _CalcNavTab(
                    icon: Icons.travel_explore,
                    label: tr('Explore', 'استكشف'),
                  ),
                  _CalcNavTab(
                    icon: Icons.favorite_border,
                    label: tr('Watchlist', 'المراقبة'),
                  ),
                  _CalcNavTab(
                    icon: Icons.psychology_outlined,
                    label: tr('Chatbot', 'الشات بوت'),
                  ),
                  _CalcNavTab(
                    icon: Icons.pie_chart_outline,
                    label: tr('Portfolio', 'المحفظة'),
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

class _CalculatorToolCard extends StatelessWidget {
  final IconData pillIcon;
  final String pillLabel;
  final Color pillBg;
  final Color pillFg;
  final String title;
  final IconData icon;
  final String description;
  final IconData calloutIcon;
  final String calloutText;
  final String ctaLabel;
  final VoidCallback onPressed;

  const _CalculatorToolCard({
    required this.pillIcon,
    required this.pillLabel,
    required this.pillBg,
    required this.pillFg,
    required this.title,
    required this.icon,
    required this.description,
    required this.calloutIcon,
    required this.calloutText,
    required this.ctaLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AqariColors.primaryContainer.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(pillIcon, size: 14, color: pillFg),
                          const SizedBox(width: 5),
                          Text(
                            pillLabel,
                            style: AqariTypography.labelSm.copyWith(
                              color: pillFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: AqariTypography.headlineSm.copyWith(
                        color: AqariColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AqariColors.secondary, size: 26),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: AqariTypography.bodyMd.copyWith(color: AqariColors.onSurface),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(calloutIcon, size: 18, color: AqariColors.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    calloutText,
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AqariColors.primaryContainer,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onPressed,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(ctaLabel, style: AqariTypography.labelLg),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalcNavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CalcNavTab({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: AqariColors.onSurfaceVariant),
        const SizedBox(height: 3),
        Text(
          label,
          style: AqariTypography.labelSm.copyWith(
            color: AqariColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
