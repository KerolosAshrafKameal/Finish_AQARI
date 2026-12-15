import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'routes/aqari_route_names.dart';
import 'routes/aqari_routes.dart';
import 'services/aqari_notification_service.dart';
import 'services/aqari_supabase_service.dart';
import 'state/aqari_app_state.dart';
import 'theme/aqari_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Uri? initialUri = kIsWeb ? Uri.base : null;
  if (!kIsWeb) {
    try {
      initialUri = await AppLinks().getInitialLink();
    } catch (_) {}
  }
  await AqariAppState.instance.initLocale(initialUri: initialUri);
  await AqariAppState.instance.initFromStorage();
  unawaited(AqariNotificationService.instance.initAndRequestPermission());
  unawaited(AqariAppState.ensureSearchDictionaryLoaded());
  final oauthRoute = initialUri != null
      ? await AqariSupabaseService.instance.handleOAuthCallbackUri(initialUri)
      : null;
  String? startupRoute = oauthRoute;
  if (startupRoute == null) {
    final restored = await AqariSupabaseService.instance.restorePersistedSession();
    if (restored) {
      startupRoute = AqariAppState.instance.isRoleLocked
          ? AqariAppState.instance.homeRouteForRole
          : AqariRouteNames.userRoleSelection;
    } else {
      unawaited(AqariSupabaseService.instance.loadCatalogAndUserData());
    }
  }
  runApp(
    AqariApp(
      initialRouteOverride: startupRoute,
      initialHandledUri: oauthRoute != null ? initialUri?.toString() : null,
    ),
  );
}

class AqariApp extends StatefulWidget {
  final String? initialRouteOverride;
  final String? initialHandledUri;

  const AqariApp({
    super.key,
    this.initialRouteOverride,
    this.initialHandledUri,
  });

  @override
  State<AqariApp> createState() => _AqariAppState();
}

class _AqariAppState extends State<AqariApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<Uri>? _linkSub;
  Timer? _catalogPollTimer;
  bool _handlingDeepLink = false;
  late String? _lastHandledUri = widget.initialHandledUri;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      try {
        _linkSub = AppLinks().uriLinkStream.listen(_handleIncomingDeepLink);
      } catch (_) {}
    }
    if (!AqariSupabaseService.allowOfflineWrites &&
        WidgetsBinding.instance.runtimeType.toString().contains('WidgetsFlutterBinding')) {
      _catalogPollTimer = Timer.periodic(
        const Duration(seconds: 35),
        (_) => unawaited(AqariSupabaseService.instance.loadCatalogAndUserData()),
      );
    }
  }

  Future<void> _handleIncomingDeepLink(Uri uri) async {
    final uriStr = uri.toString();
    if (uri.scheme != 'com.aqari.app') return;
    if (_handlingDeepLink || _lastHandledUri == uriStr) return;
    _handlingDeepLink = true;
    _lastHandledUri = uriStr;

    try {
      final oauthError = AqariSupabaseService.instance.extractOAuthError(uri);
      if (oauthError != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _messengerKey.currentState?.showSnackBar(
            SnackBar(
              content: Text(
                tr(
                  'Google Sign-In failed: $oauthError',
                  'فشل تسجيل الدخول بجوجل: $oauthError',
                ),
              ),
            ),
          );
        });
        WidgetsBinding.instance.ensureVisualUpdate();
        return;
      }

      final targetRoute =
          await AqariSupabaseService.instance.handleOAuthCallbackUri(uri);
      if (targetRoute != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _navigatorKey.currentState?.pushNamedAndRemoveUntil(
            targetRoute,
            (route) => false,
          );
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }
    } finally {
      _handlingDeepLink = false;
    }
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    _catalogPollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fallbackRoute =
        widget.initialRouteOverride ?? AqariRouteNames.languageSelection;
    return MaterialApp(
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      title: 'AQARI Luxury Real Estate',
      debugShowCheckedModeBanner: false,
      theme: AqariTheme.light,
      initialRoute: fallbackRoute,
      routes: AqariRoutes.routes,
      onGenerateInitialRoutes: (String requestedInitialRoute) {
        final target = widget.initialRouteOverride ??
            (AqariRoutes.routes.containsKey(requestedInitialRoute)
                ? requestedInitialRoute
                : AqariRouteNames.languageSelection);
        final builder = AqariRoutes.routes[target] ??
            AqariRoutes.routes[AqariRouteNames.languageSelection]!;
        return [
          MaterialPageRoute<dynamic>(
            settings: RouteSettings(name: target),
            builder: builder,
          ),
        ];
      },
      onUnknownRoute: (RouteSettings settings) {
        return MaterialPageRoute<dynamic>(
          settings: RouteSettings(name: fallbackRoute),
          builder: AqariRoutes.routes[fallbackRoute] ??
              AqariRoutes.routes[AqariRouteNames.languageSelection]!,
        );
      },
      builder: (context, child) {
        return ListenableBuilder(
          listenable: AqariAppState.instance,
          child: child,
          builder: (context, builtChild) {
            final isAr = AqariAppState.instance.isArabic;
            final media = MediaQuery.of(context);
            final clampedMedia = media.copyWith(
              textScaler: media.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.2,
              ),
            );
            Widget content = builtChild ?? const SizedBox.shrink();
            if (media.size.width > 640) {
              content = ColoredBox(
                color: AqariColors.surface,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: content,
                  ),
                ),
              );
            }
            return MediaQuery(
              data: clampedMedia,
              child: Directionality(
                textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
                child: content,
              ),
            );
          },
        );
      },
    );
  }
}
