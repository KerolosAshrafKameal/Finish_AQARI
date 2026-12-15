import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/aqari_models.dart';
import '../state/aqari_app_state.dart';

/// Handles real OS-level push/local notifications (Android status bar & iOS banner)
/// whenever a new property listing is published or an account alert arrives.
class AqariNotificationService {
  AqariNotificationService._();
  static final AqariNotificationService instance = AqariNotificationService._();

  static const String _knownUnitsKey = 'aqari_known_published_ids_v1';
  static const String _channelId = 'aqari_new_listings';
  static const String _channelName = 'AQARI Property Alerts';
  static const String _channelDesc =
      'Notifications when new properties are published on AQARI.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initAndRequestPermission() async {
    if (_initialized || kIsWeb) return;
    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );
      await _plugin.initialize(settings: settings);

      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();

      final iosImpl = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await iosImpl?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      _initialized = true;
    } catch (_) {
      // Safe no-op in headless widget tests or unsupported platforms.
    }
  }

  Future<void> showGeneralAlert({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    try {
      if (!_initialized) {
        await initAndRequestPermission();
      }
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {}
  }

  /// Checks newly published units against previously seen IDs and fires both
  /// an in-app Profile notification and an OS status-bar notification.
  Future<void> processCatalogUpdates(List<AqariUnit> units) async {
    final published = units.where((u) {
      final s = u.status.toLowerCase().trim();
      return s == 'published' || s == 'available';
    }).toList();
    if (published.isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_knownUnitsKey);
      if (raw == null || raw.isEmpty) {
        final seedIds = published.map((u) => u.unitId).toList();
        await prefs.setString(_knownUnitsKey, jsonEncode(seedIds));
        return;
      }

      final decoded = jsonDecode(raw);
      final knownIds = decoded is List
          ? decoded.whereType<num>().map((e) => e.toInt()).toSet()
          : <int>{};

      final newlyPublished =
          published.where((u) => !knownIds.contains(u.unitId)).toList();
      if (newlyPublished.isEmpty) return;

      final updatedIds = {...knownIds, ...published.map((u) => u.unitId)}.toList();
      await prefs.setString(_knownUnitsKey, jsonEncode(updatedIds));

      final st = AqariAppState.instance;
      if (!st.notifNewMatching) return;

      for (final u in newlyPublished.take(3)) {
        final titleEn = 'New Property Listed: ${u.title}';
        final titleAr = 'إعلان عقار جديد: ${u.titleAr.isNotEmpty ? u.titleAr : u.title}';
        final bodyEn =
            '${u.district.isNotEmpty ? '${u.district}, ' : ''}${u.city} • ${u.formattedPriceEgp} EGP';
        final bodyAr =
            '${u.district.isNotEmpty ? '${AqariUnit.translateLocationAr(u.district)}، ' : ''}${AqariUnit.translateLocationAr(u.city)} • ${u.formattedPriceEgp} جنيه';

        st.addNotificationLocal(
          AqariNotificationItem(
            notificationId: DateTime.now().millisecondsSinceEpoch + u.unitId,
            title: titleEn,
            titleAr: titleAr,
            body: bodyEn,
            bodyAr: bodyAr,
            category: 'listing',
            isRead: false,
            timeLabel: st.isArabic ? 'الآن' : 'Just now',
          ),
        );

        await showGeneralAlert(
          id: 100000 + u.unitId,
          title: st.isArabic ? titleAr : titleEn,
          body: st.isArabic ? bodyAr : bodyEn,
        );
      }
    } catch (_) {}
  }
}
