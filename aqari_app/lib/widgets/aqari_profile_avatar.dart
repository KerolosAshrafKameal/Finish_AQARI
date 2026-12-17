import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';

/// Displays the signed-in user's real profile avatar (uploaded photo,
/// Google/OAuth avatar URL with graceful error fallback, or high-contrast
/// initials / person icon — never a blank circle or the AQARI brand logo).
class AqariProfileAvatar extends StatelessWidget {
  final double radius;
  final bool navigateToProfileOnTap;
  final VoidCallback? onTap;

  const AqariProfileAvatar({
    super.key,
    this.radius = 16,
    this.navigateToProfileOnTap = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AqariAppState.instance,
      builder: (context, _) {
        final state = AqariAppState.instance;
        final bytes = state.profilePhotoBytes;
        final avatarUrl = state.currentUserAvatarUrl.trim();
        final removed = state.profilePhotoRemoved;
        final size = radius * 2;
        final initials = _initialsFor(state.currentUserName, state.currentUserEmail);

        final fallback = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AqariColors.primaryContainer,
            shape: BoxShape.circle,
            border: Border.all(
              color: AqariColors.secondaryFixed.withValues(alpha: 0.75),
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: initials.isNotEmpty
              ? Text(
                  initials,
                  style: TextStyle(
                    color: AqariColors.secondaryFixed,
                    fontWeight: FontWeight.w700,
                    fontSize: (radius * 0.72).clamp(10.0, 28.0),
                  ),
                )
              : Icon(
                  Icons.person,
                  size: (radius * 1.1).clamp(16.0, 42.0),
                  color: AqariColors.secondaryFixed,
                ),
        );

        Widget avatar;
        if (bytes != null) {
          avatar = ClipOval(
            child: Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            ),
          );
        } else if (!removed && avatarUrl.isNotEmpty) {
          avatar = ClipOval(
            child: Image.network(
              avatarUrl,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            ),
          );
        } else {
          avatar = fallback;
        }

        final effectiveOnTap = onTap ??
            (navigateToProfileOnTap
                ? () => Navigator.of(context).pushNamed(
                      AqariRouteNames.userProfileAccountOverview,
                    )
                : null);

        if (effectiveOnTap == null) return avatar;
        return Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: effectiveOnTap,
            child: avatar,
          ),
        );
      },
    );
  }

  static String _initialsFor(String name, String email) {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty && trimmed != 'Guest' && trimmed != 'زائر') {
      final parts =
          trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
      }
      if (parts.isNotEmpty) {
        return parts.first[0].toUpperCase();
      }
    }
    final mailTrimmed = email.trim();
    if (mailTrimmed.isNotEmpty) {
      return mailTrimmed[0].toUpperCase();
    }
    return '';
  }
}
