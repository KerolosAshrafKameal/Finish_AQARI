import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

void aqariNavigateBack(BuildContext context, {String? fallbackRoute}) {
  final nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.pop();
  } else {
    nav.pushReplacementNamed(
      fallbackRoute ?? AqariAppState.instance.homeRouteForRole,
    );
  }
}

/// Unified bottom navigation bar:
/// - Buyer & Property Owner: Home, Explore, Saved, Chatbot, Profile
/// - Investor: Home, Dashboard, Watchlist, Chatbot, Profile
class AqariBottomNav extends StatelessWidget {
  final int currentIndex;
  final bool investorMode;

  const AqariBottomNav({
    super.key,
    required this.currentIndex,
    this.investorMode = false,
  });

  bool get _isInvestor =>
      investorMode || AqariAppState.instance.lockedRole == 'investor';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AqariAppState.instance,
      builder: (context, _) {
        final isAr = AqariAppState.instance.isArabic;
        final items = _isInvestor
            ? [
                (
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: isAr ? 'الرئيسية' : 'Home',
                ),
                (
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard_rounded,
                  label: isAr ? 'لوحة المستثمر' : 'Dashboard',
                ),
                (
                  icon: Icons.visibility_outlined,
                  activeIcon: Icons.visibility,
                  label: isAr ? 'المتابعة' : 'Watchlist',
                ),
                (
                  icon: Icons.smart_toy_outlined,
                  activeIcon: Icons.smart_toy,
                  label: isAr ? 'الشات بوت' : 'Chatbot',
                ),
                (
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: isAr ? 'حسابي' : 'Profile',
                ),
              ]
            : [
                (
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: isAr ? 'الرئيسية' : 'Home',
                ),
                (
                  icon: Icons.travel_explore,
                  activeIcon: Icons.travel_explore,
                  label: isAr ? 'استكشف' : 'Explore',
                ),
                (
                  icon: Icons.bookmark_border,
                  activeIcon: Icons.bookmark,
                  label: isAr ? 'المحفوظات' : 'Saved',
                ),
                (
                  icon: Icons.smart_toy_outlined,
                  activeIcon: Icons.smart_toy,
                  label: isAr ? 'الشات بوت' : 'Chatbot',
                ),
                (
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: isAr ? 'حسابي' : 'Profile',
                ),
              ];

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AqariColors.surface.withValues(alpha: 0.96),
            boxShadow: [
              BoxShadow(
                color: AqariColors.primaryContainer.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: List.generate(items.length, (i) {
                final active = i == currentIndex;
                final item = items[i];
                return Expanded(
                  child: InkWell(
                    onTap: () => _onTapTab(context, i, active),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 2,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            active ? item.activeIcon : item.icon,
                            size: 22,
                            color: active
                                ? AqariColors.primaryContainer
                                : AqariColors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AqariTypography.labelSm.copyWith(
                                color: active
                                    ? AqariColors.primaryContainer
                                    : AqariColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          if (active)
                            Container(
                              margin: const EdgeInsets.only(top: 3),
                              width: 18,
                              height: 2,
                              decoration: BoxDecoration(
                                color: AqariColors.secondary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }

  void _onTapTab(BuildContext context, int index, bool active) {
    if (active) return;
    if (_isInvestor) {
      switch (index) {
        case 0:
          Navigator.of(context).pushNamed(AqariRouteNames.home);
          break;
        case 1:
          Navigator.of(
            context,
          ).pushNamed(AqariRouteNames.investorDashboard);
          break;
        case 2:
          Navigator.of(
            context,
          ).pushNamed(AqariRouteNames.investmentWatchlist);
          break;
        case 3:
          Navigator.of(context).pushNamed(AqariRouteNames.aqariAiChatbot);
          break;
        case 4:
          Navigator.of(
            context,
          ).pushNamed(AqariRouteNames.userProfileAccountOverview);
          break;
      }
      return;
    }

    switch (index) {
      case 0:
        Navigator.of(context).pushNamed(AqariRouteNames.home);
        break;
      case 1:
        Navigator.of(context).pushNamed(AqariRouteNames.explore);
        break;
      case 2:
        Navigator.of(context).pushNamed(AqariRouteNames.favorites);
        break;
      case 3:
        Navigator.of(context).pushNamed(AqariRouteNames.aqariAiChatbot);
        break;
      case 4:
        Navigator.of(
          context,
        ).pushNamed(AqariRouteNames.userProfileAccountOverview);
        break;
    }
  }
}
