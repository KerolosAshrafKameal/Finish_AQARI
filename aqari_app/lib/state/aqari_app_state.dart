import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';

class AqariParsedSearchQuery {
  final String normalizedQuery;
  final int? exactBedrooms;
  final double? maxPriceMillions;
  final double? minPriceMillions;
  final String? planMode; // 'Ready' | 'Off-Plan'
  final String? unitType;
  final String? locationQuery;
  final List<String> residualTokens;

  const AqariParsedSearchQuery({
    required this.normalizedQuery,
    this.exactBedrooms,
    this.maxPriceMillions,
    this.minPriceMillions,
    this.planMode,
    this.unitType,
    this.locationQuery,
    required this.residualTokens,
  });
}

class AqariAppState extends ChangeNotifier {
  AqariAppState._();

  static final AqariAppState instance = AqariAppState._();

  static const String _localePrefKey = 'aqari_preferred_locale';
  static const String _sessionPrefKey = 'aqari_user_session_v1';
  int _sessionPersistGen = 0;

  String _locale = 'en';
  bool _hasExplicitLocale = false;
  String? _lockedRole; // 'buyer_owner' | 'investor'
  String currentUserName = '';
  String currentUserEmail = '';
  String currentUserPhone = '';
  String currentUserAvatarUrl = '';
  String currentUserCity = 'Cairo';
  String currentUserGender = 'Male';
  String currentUserDob = '';
  String pendingRecoveryEmail = '';
  String lastRegisteredEmail = '';
  int? currentDbUserId;
  int? currentSellerId;
  Uint8List? profilePhotoBytes;
  bool profilePhotoRemoved = false;

  // Settings & Notification Preferences
  String uiDensity = 'Standard Luxury (100%)';
  bool notifRecommendations = true;
  bool notifNewMatching = true;
  bool notifPriceUpdates = true;
  bool notifViewingReminders = true;

  // Catalog, Favorites, Viewings, Purchases, Notifications & Investor Calculators
  final List<AqariUnit> _units = _seedDefaultUnits();
  int selectedUnitId = 1;
  final Set<int> favoriteUnitIds = {2, 4};
  final Set<int> watchlistUnitIds = {1, 2, 4};
  final List<AqariViewingRequest> viewingRequests = _seedViewingRequests();
  final Map<int, Set<String>> _remoteBookedSlotsByUnit = {};
  int selectedViewingId = 1;
  final List<AqariPurchaseRequest> purchaseRequests = _seedPurchaseRequests();
  int selectedPurchaseRequestId = 1;
  final List<AqariNotificationItem> notifications = _seedNotifications();
  final List<AqariSavedCalculation> savedCalculations = [
    const AqariSavedCalculation(
      id: 'calc-1',
      kind: 'roi',
      title: 'Marassi Waterfront 5Y ROI',
      titleAr: 'عائد 5 سنوات - جناح مراسي',
      summary: 'Purchase 13.5M • Est. Exit 21.8M',
      summaryAr: 'سعر الشراء 13.5م • الخروج المتوقع 21.8م',
      primaryValue: '+61.5% ROI',
    ),
    const AqariSavedCalculation(
      id: 'calc-2',
      kind: 'rental_yield',
      title: 'Allegria Penthouse Net Yield',
      titleAr: 'صافي العائد الإيجاري - أليجريا',
      summary: 'Annual Rent 1.98M EGP • Net Basis',
      summaryAr: 'إيجار سنوي 1.98م ج.م • صافي العائد',
      primaryValue: '8.7% / yr',
    ),
  ];
  final OwnerListingDraft ownerDraft = OwnerListingDraft();
  bool isCatalogLoadedFromDb = false;
  final Set<int> myCreatedUnitIds = <int>{};
  List<Map<String, dynamic>> myInvestments = <Map<String, dynamic>>[];

  // Shared Search & Filter State (Home -> Filters -> Search Results)
  String searchQuery = '';
  String filterPurpose = 'For Sale';
  Set<String> filterTypes = {'Villa', 'Penthouse', 'Apartment', 'Townhouse'};
  double minPriceM = 5;
  double maxPriceM = 60;
  double minAreaSqm = 80;
  double maxAreaSqm = 1200;
  String filterBeds = 'Any';
  String filterBaths = 'Any';
  String filterFurnishing = 'Any';
  String filterFinishing = 'Any';
  String filterHandover = 'Any';
  bool filtersApplied = false;

  String get locale => _locale;
  bool get isArabic => _locale == 'ar';
  bool get hasExplicitLocale => _hasExplicitLocale;
  String? get lockedRole => _lockedRole;
  bool get isRoleLocked => _lockedRole != null;
  bool get isInvestor => _lockedRole == 'investor';

  String get displayName {
    final trimmed = currentUserName.trim();
    if (trimmed.isNotEmpty) return trimmed;
    final mail = currentUserEmail.trim();
    if (mail.contains('@')) {
      return mail.split('@').first;
    }
    return isArabic ? 'مستخدم عقاري' : 'AQARI Member';
  }

  String get firstName {
    final trimmed = currentUserName.trim();
    if (trimmed.isNotEmpty) {
      return trimmed.split(RegExp(r'\s+')).firstWhere(
            (p) => p.isNotEmpty,
            orElse: () => '',
          );
    }
    final mail = currentUserEmail.trim();
    if (mail.contains('@')) {
      return mail.split('@').first;
    }
    return '';
  }

  /// Clock provider (overrideable in tests for morning/afternoon/evening verification).
  DateTime Function() clock = DateTime.now;

  String greetingPrefix({DateTime? now}) {
    final hour = (now ?? clock()).hour;
    if (hour >= 5 && hour < 12) {
      return isArabic ? 'صباح الخير' : 'Good Morning';
    }
    if (hour >= 12 && hour < 17) {
      return isArabic ? 'مساء الخير' : 'Good Afternoon';
    }
    return isArabic ? 'مساء الخير' : 'Good Evening';
  }

  String greetingWithName(String name, {DateTime? now}) {
    final prefix = greetingPrefix(now: now);
    final trimmed = name.trim();
    if (trimmed.isEmpty) return prefix;
    return isArabic ? '$prefix، $trimmed' : '$prefix, $trimmed';
  }

  Future<void> initLocale({Uri? initialUri}) async {
    final urlLang = initialUri?.queryParameters['lang'];
    if (urlLang == 'ar' || urlLang == 'en') {
      _locale = urlLang!;
      _hasExplicitLocale = true;
      await _saveLocalePref(_locale);
      notifyListeners();
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_localePrefKey);
      if (saved == 'ar' || saved == 'en') {
        _locale = saved!;
        _hasExplicitLocale = true;
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Restores saved user profile, avatar photo, role, favorites, watchlist,
  /// saved calculations and settings from SharedPreferences on app launch.
  Future<void> initFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionPrefKey);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return;

      final savedName = data['fullName']?.toString() ?? '';
      final savedEmail = data['email']?.toString() ?? '';
      final savedPhone = data['phone']?.toString() ?? '';
      final savedAvatar = data['avatarUrl']?.toString() ?? '';
      final savedCity = data['city']?.toString() ?? '';
      final savedGender = data['gender']?.toString() ?? '';
      final savedDob = data['dob']?.toString() ?? '';
      final savedLastEmail = data['lastRegisteredEmail']?.toString() ?? '';
      final savedRole = data['lockedRole']?.toString();

      if (savedName.isNotEmpty) currentUserName = savedName;
      if (savedEmail.isNotEmpty) currentUserEmail = savedEmail;
      if (savedPhone.isNotEmpty) currentUserPhone = savedPhone;
      if (savedAvatar.isNotEmpty) currentUserAvatarUrl = savedAvatar;
      if (savedCity.isNotEmpty) currentUserCity = savedCity;
      if (savedGender.isNotEmpty) currentUserGender = savedGender;
      if (savedDob.isNotEmpty) currentUserDob = savedDob;
      if (savedLastEmail.isNotEmpty) lastRegisteredEmail = savedLastEmail;
      if (savedRole == 'investor' || savedRole == 'buyer_owner') {
        _lockedRole = savedRole;
      }
      if (data['dbUserId'] is num) {
        currentDbUserId = (data['dbUserId'] as num).toInt();
      }
      if (data['sellerId'] is num) {
        currentSellerId = (data['sellerId'] as num).toInt();
      }
      profilePhotoRemoved = data['profilePhotoRemoved'] == true;
      final b64 = data['photoBase64']?.toString() ?? '';
      if (!profilePhotoRemoved && b64.isNotEmpty) {
        try {
          profilePhotoBytes = base64Decode(b64);
        } catch (_) {}
      }
      if (data['uiDensity'] is String && (data['uiDensity'] as String).isNotEmpty) {
        uiDensity = data['uiDensity'] as String;
      }
      if (data['notifRecommendations'] is bool) {
        notifRecommendations = data['notifRecommendations'] as bool;
      }
      if (data['notifNewMatching'] is bool) {
        notifNewMatching = data['notifNewMatching'] as bool;
      }
      if (data['notifPriceUpdates'] is bool) {
        notifPriceUpdates = data['notifPriceUpdates'] as bool;
      }
      if (data['notifViewingReminders'] is bool) {
        notifViewingReminders = data['notifViewingReminders'] as bool;
      }
      if (data['favorites'] is List) {
        favoriteUnitIds
          ..clear()
          ..addAll((data['favorites'] as List).whereType<num>().map((e) => e.toInt()));
      }
      if (data['watchlist'] is List) {
        watchlistUnitIds
          ..clear()
          ..addAll((data['watchlist'] as List).whereType<num>().map((e) => e.toInt()));
      }
      if (data['savedCalculations'] is List) {
        final restoredCalcs = <AqariSavedCalculation>[];
        for (final item in data['savedCalculations'] as List) {
          if (item is Map<String, dynamic>) {
            restoredCalcs.add(
              AqariSavedCalculation(
                id: item['id']?.toString() ?? 'calc',
                kind: item['kind']?.toString() ?? 'roi',
                title: item['title']?.toString() ?? '',
                titleAr: item['titleAr']?.toString() ?? '',
                summary: item['summary']?.toString() ?? '',
                summaryAr: item['summaryAr']?.toString() ?? '',
                primaryValue: item['primaryValue']?.toString() ?? '',
              ),
            );
          }
        }
        if (restoredCalcs.isNotEmpty) {
          savedCalculations
            ..clear()
            ..addAll(restoredCalcs);
        }
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> persistSessionState() async {
    final gen = ++_sessionPersistGen;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_sessionPersistGen != gen) return;
      String? photoB64;
      if (!profilePhotoRemoved &&
          profilePhotoBytes != null &&
          profilePhotoBytes!.length <= 500000) {
        photoB64 = base64Encode(profilePhotoBytes!);
      }
      final payload = {
        'fullName': currentUserName,
        'email': currentUserEmail,
        'phone': currentUserPhone,
        'avatarUrl': currentUserAvatarUrl,
        'city': currentUserCity,
        'gender': currentUserGender,
        'dob': currentUserDob,
        'lastRegisteredEmail': lastRegisteredEmail,
        'lockedRole': _lockedRole,
        'dbUserId': currentDbUserId,
        'sellerId': currentSellerId,
        'profilePhotoRemoved': profilePhotoRemoved,
        if (photoB64 != null) 'photoBase64': photoB64,
        'uiDensity': uiDensity,
        'notifRecommendations': notifRecommendations,
        'notifNewMatching': notifNewMatching,
        'notifPriceUpdates': notifPriceUpdates,
        'notifViewingReminders': notifViewingReminders,
        'favorites': favoriteUnitIds.toList(),
        'watchlist': watchlistUnitIds.toList(),
        'savedCalculations': savedCalculations
            .map((c) => {
                  'id': c.id,
                  'kind': c.kind,
                  'title': c.title,
                  'titleAr': c.titleAr,
                  'summary': c.summary,
                  'summaryAr': c.summaryAr,
                  'primaryValue': c.primaryValue,
                })
            .toList(),
      };
      await prefs.setString(_sessionPrefKey, jsonEncode(payload));
    } catch (_) {}
  }

  Future<void> _saveLocalePref(String normalized) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localePrefKey, normalized);
    } catch (_) {}
  }

  void setLocale(String lang) {
    final normalized = lang == 'ar' ? 'ar' : 'en';
    _hasExplicitLocale = true;
    _saveLocalePref(normalized);
    if (_locale != normalized) {
      _locale = normalized;
      notifyListeners();
    }
  }

  /// Registers the account role once; once locked it cannot be switched.
  void lockRole(String role) {
    if (_lockedRole != null) return;
    _lockedRole = role == 'investor' ? 'investor' : 'buyer_owner';
    persistSessionState();
    notifyListeners();
  }

  /// Resets session lock only when signing out or creating a new account.
  void resetSessionRole() {
    _lockedRole = null;
    persistSessionState();
    notifyListeners();
  }

  void setUserProfile({
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    String? city,
    String? gender,
    String? dob,
    int? dbUserId,
    String? dbLockedRole,
    String? preferredLocale,
    bool? photoRemoved,
  }) {
    if (fullName != null && fullName.trim().isNotEmpty) {
      currentUserName = fullName.trim();
    }
    if (email != null && email.trim().isNotEmpty) {
      currentUserEmail = email.trim();
    }
    if (phone != null) {
      currentUserPhone = phone.trim();
    }
    if (photoRemoved != null) {
      profilePhotoRemoved = photoRemoved;
      if (photoRemoved) {
        profilePhotoBytes = null;
        currentUserAvatarUrl = '';
      }
    }
    if (avatarUrl != null && avatarUrl.trim().isNotEmpty && !profilePhotoRemoved) {
      currentUserAvatarUrl = avatarUrl.trim();
    }
    if (city != null && city.trim().isNotEmpty) {
      currentUserCity = city.trim();
    }
    if (gender != null && gender.trim().isNotEmpty) {
      currentUserGender = gender.trim();
    }
    if (dob != null) {
      currentUserDob = dob.trim();
    }
    if (dbUserId != null) {
      currentDbUserId = dbUserId;
    }
    if (dbLockedRole == 'investor' || dbLockedRole == 'buyer_owner') {
      _lockedRole = dbLockedRole;
    }
    // Never let DB default locale overwrite a language explicitly chosen on startup or in Settings.
    if (!_hasExplicitLocale &&
        (preferredLocale == 'ar' || preferredLocale == 'en')) {
      _locale = preferredLocale!;
      _saveLocalePref(_locale);
    }
    persistSessionState();
    notifyListeners();
  }

  void setProfilePhoto(Uint8List bytes) {
    profilePhotoBytes = bytes;
    profilePhotoRemoved = false;
    persistSessionState();
    notifyListeners();
  }

  void removeProfilePhoto() {
    profilePhotoBytes = null;
    currentUserAvatarUrl = '';
    profilePhotoRemoved = true;
    persistSessionState();
    notifyListeners();
  }

  void clearUserSession() {
    final gen = ++_sessionPersistGen;
    _lockedRole = null;
    currentUserName = '';
    currentUserEmail = '';
    currentUserPhone = '';
    currentUserAvatarUrl = '';
    currentUserCity = 'Cairo';
    currentUserGender = 'Male';
    currentUserDob = '';
    pendingRecoveryEmail = '';
    currentDbUserId = null;
    currentSellerId = null;
    myCreatedUnitIds.clear();
    myInvestments = <Map<String, dynamic>>[];
    profilePhotoBytes = null;
    profilePhotoRemoved = false;
    try {
      SharedPreferences.getInstance().then((p) {
        if (_sessionPersistGen == gen) {
          p.remove(_sessionPrefKey);
        }
      });
    } catch (_) {}
    notifyListeners();
  }

  List<AqariUnit> get allUnits => List.unmodifiable(_units);

  List<AqariUnit> get publishedUnits => _units.where((u) {
    final s = u.status.toLowerCase().trim();
    return s == 'published' || s == 'available';
  }).toList();

  bool isOwnUnit(AqariUnit unit) =>
      (currentSellerId != null && unit.sellerId == currentSellerId) ||
      myCreatedUnitIds.contains(unit.unitId);

  List<AqariUnit> get ownerUnits {
    if (currentSellerId != null) {
      return _units.where((u) => u.sellerId == currentSellerId).toList();
    }
    if (isCatalogLoadedFromDb && currentDbUserId != null) {
      return const [];
    }
    return _units.where((u) => u.sellerId == 4 || u.sellerId == 1).toList();
  }

  AqariUnit get selectedUnit => _units.firstWhere(
        (u) => u.unitId == selectedUnitId,
        orElse: () => _units.first,
      );

  set selectedUnit(AqariUnit unit) {
    upsertUnit(unit);
    selectedUnitId = unit.unitId;
    notifyListeners();
  }

  AqariViewingRequest get selectedViewing => viewingRequests.firstWhere(
        (v) => v.viewingId == selectedViewingId,
        orElse: () => viewingRequests.first,
      );

  AqariPurchaseRequest get selectedPurchaseRequest => purchaseRequests.firstWhere(
        (p) => p.requestId == selectedPurchaseRequestId,
        orElse: () => purchaseRequests.first,
      );

  int get unreadNotificationsCount =>
      notifications.where((n) => !n.isRead).length;

  void selectUnit(int unitId) {
    selectedUnitId = unitId;
    notifyListeners();
  }

  bool isFavorite(int unitId) => favoriteUnitIds.contains(unitId);

  bool isInWatchlist(int unitId) => watchlistUnitIds.contains(unitId);

  void toggleFavoriteLocal(int unitId) {
    if (favoriteUnitIds.contains(unitId)) {
      favoriteUnitIds.remove(unitId);
    } else {
      favoriteUnitIds.add(unitId);
    }
    persistSessionState();
    notifyListeners();
  }

  void toggleWatchlistLocal(int unitId) {
    if (watchlistUnitIds.contains(unitId)) {
      watchlistUnitIds.remove(unitId);
    } else {
      watchlistUnitIds.add(unitId);
    }
    persistSessionState();
    notifyListeners();
  }

  void setMyInvestmentsFromDb(List<Map<String, dynamic>> rows) {
    myInvestments = List<Map<String, dynamic>>.from(rows);
    notifyListeners();
  }

  void addMyInvestmentLocal(Map<String, dynamic> row) {
    myInvestments = [row, ...myInvestments];
    notifyListeners();
  }

  void setUnitsFromDb(List<AqariUnit> remoteUnits) {
    final sorted = List<AqariUnit>.from(remoteUnits)
      ..sort((a, b) => b.unitId.compareTo(a.unitId));
    _units
      ..clear()
      ..addAll(sorted);
    if (_units.isNotEmpty && !_units.any((u) => u.unitId == selectedUnitId)) {
      selectedUnitId = _units.first.unitId;
    }
    isCatalogLoadedFromDb = true;
    notifyListeners();
  }

  void upsertUnit(AqariUnit unit) {
    final idx = _units.indexWhere((u) => u.unitId == unit.unitId);
    if (idx >= 0) {
      _units[idx] = unit;
    } else {
      _units.insert(0, unit);
    }
    selectedUnitId = unit.unitId;
    notifyListeners();
  }

  void removeUnitLocal(int unitId) {
    _units.removeWhere((u) => u.unitId == unitId);
    favoriteUnitIds.remove(unitId);
    watchlistUnitIds.remove(unitId);
    notifyListeners();
  }

  void setFavoritesFromDb(Set<int> ids) {
    favoriteUnitIds
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  static bool isActiveViewingStatus(String status) {
    final s = status.toLowerCase().trim();
    return s != 'declined' && s != 'cancelled' && s != 'rejected';
  }

  static String normalizeViewingSlot(String rawSlot) {
    final normalized = rawSlot
        .trim()
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('ص', 'AM')
        .replaceAll('م', 'PM')
        .replaceAll(RegExp(r'\s+'), ' ')
        .toUpperCase();
    if (normalized.contains('10:00') || normalized.contains('11:30')) {
      return '10:00 AM - 12:00 PM';
    }
    if (normalized.contains('01:00') || normalized.contains('02:00')) {
      return '01:00 PM - 03:00 PM';
    }
    if (normalized.contains('03:30')) {
      return '03:30 PM - 05:30 PM';
    }
    if (normalized.contains('05:30')) {
      return '05:30 PM - 07:00 PM';
    }
    return normalized;
  }

  static String viewingSlotKey(String isoDate, String slot) {
    final d = isoDate.trim().split('T').first;
    return '$d|${normalizeViewingSlot(slot)}';
  }

  void setRemoteBookedSlots(int unitId, Set<String> slotKeys) {
    _remoteBookedSlotsByUnit[unitId] = Set<String>.from(slotKeys);
    notifyListeners();
  }

  bool isViewingSlotBooked(int unitId, String isoDate, String slot) {
    final key = viewingSlotKey(isoDate, slot);
    if (_remoteBookedSlotsByUnit[unitId]?.contains(key) == true) {
      return true;
    }
    return viewingRequests.any(
      (v) =>
          v.unitId == unitId &&
          isActiveViewingStatus(v.status) &&
          viewingSlotKey(v.preferredDate, v.preferredSlot) == key,
    );
  }

  void addViewingRequestLocal(AqariViewingRequest req) {
    viewingRequests.insert(0, req);
    selectedViewingId = req.viewingId;
    if (isActiveViewingStatus(req.status)) {
      _remoteBookedSlotsByUnit
          .putIfAbsent(req.unitId, () => <String>{})
          .add(viewingSlotKey(req.preferredDate, req.preferredSlot));
    }
    notifyListeners();
  }

  void setViewingRequestsFromDb(List<AqariViewingRequest> items) {
    if (items.isEmpty) return;
    viewingRequests
      ..clear()
      ..addAll(items);
    selectedViewingId = items.first.viewingId;
    notifyListeners();
  }

  void updateViewingStatusLocal(int viewingId, String status) {
    final idx = viewingRequests.indexWhere((v) => v.viewingId == viewingId);
    if (idx >= 0) {
      final updated = viewingRequests[idx].copyWith(status: status);
      viewingRequests[idx] = updated;
      if (!isActiveViewingStatus(status)) {
        _remoteBookedSlotsByUnit[updated.unitId]?.remove(
          viewingSlotKey(updated.preferredDate, updated.preferredSlot),
        );
      }
      notifyListeners();
    }
  }

  void addPurchaseRequestLocal(AqariPurchaseRequest req) {
    purchaseRequests.insert(0, req);
    selectedPurchaseRequestId = req.requestId;
    notifyListeners();
  }

  void setPurchaseRequestsFromDb(List<AqariPurchaseRequest> items) {
    if (items.isEmpty) return;
    purchaseRequests
      ..clear()
      ..addAll(items);
    selectedPurchaseRequestId = items.first.requestId;
    notifyListeners();
  }

  void updatePurchasePaymentLocal({
    required int requestId,
    required String status,
    String? transferRef,
  }) {
    final idx = purchaseRequests.indexWhere((p) => p.requestId == requestId);
    if (idx >= 0) {
      purchaseRequests[idx] = purchaseRequests[idx].copyWith(
        status: status,
        transferRef: transferRef,
      );
      notifyListeners();
    }
  }

  void addNotificationLocal(AqariNotificationItem item) {
    notifications.insert(0, item);
    notifyListeners();
  }

  void setNotificationsFromDb(List<AqariNotificationItem> items) {
    if (items.isEmpty) return;
    notifications
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  void markNotificationReadLocal(int notificationId) {
    final idx = notifications.indexWhere((n) => n.notificationId == notificationId);
    if (idx >= 0) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllNotificationsReadLocal() {
    for (int i = 0; i < notifications.length; i++) {
      notifications[i] = notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void saveCalculation(AqariSavedCalculation calc) {
    savedCalculations.insert(0, calc);
    persistSessionState();
    notifyListeners();
  }

  static final Map<String, List<String>> _dynamicSynonymMap = {};
  static bool _searchDictLoaded = false;

  static Future<void> ensureSearchDictionaryLoaded() async {
    if (_searchDictLoaded) return;
    _searchDictLoaded = true;
    try {
      final raw = await rootBundle.loadString(
        'assets/data/arabic_search_dictionary.json',
      );
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      void registerSection(String key) {
        final section = decoded[key];
        if (section is! Map) return;
        section.forEach((enName, value) {
          if (value is! Map) return;
          final alts = <String>{normalizeArabic(enName.toString())};
          final ar = value['ar']?.toString();
          if (ar != null && ar.isNotEmpty) alts.add(normalizeArabic(ar));
          for (final field in ['synonyms_ar', 'synonyms_en']) {
            final list = value[field];
            if (list is List) {
              for (final item in list) {
                final s = normalizeArabic(item.toString());
                if (s.isNotEmpty) alts.add(s);
              }
            }
          }
          final altList = alts.toList();
          for (final token in altList) {
            _dynamicSynonymMap.putIfAbsent(token, () => altList);
          }
        });
      }

      registerSection('property_types');
      registerSection('governorates');
      registerSection('districts');
      final compounds = decoded['sample_compounds_ar'];
      if (compounds is Map) {
        compounds.forEach((enName, arName) {
          final enNorm = normalizeArabic(enName.toString());
          final arNorm = normalizeArabic(arName.toString());
          final pair = <String>{enNorm, arNorm}.where((e) => e.isNotEmpty).toList();
          if (pair.isNotEmpty) {
            for (final p in pair) {
              _dynamicSynonymMap.putIfAbsent(p, () => pair);
            }
          }
        });
      }
    } catch (_) {}
  }

  static String normalizeDigits(String input) {
    const arabicIndic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const easternArabic = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var out = input;
    for (int i = 0; i < 10; i++) {
      out = out.replaceAll(arabicIndic[i], '$i');
      out = out.replaceAll(easternArabic[i], '$i');
    }
    return out;
  }

  static String normalizeArabic(String input) {
    return normalizeDigits(input)
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  static String _replaceArabicNumberWords(String text) {
    var out = normalizeArabic(text);
    const wordMap = <String, String>{
      'غرفتين': '2 غرف',
      'اوضتين': '2 غرف',
      'واحد': '1',
      'واحده': '1',
      'اتنين': '2',
      'اثنين': '2',
      'تلات': '3',
      'تلاته': '3',
      'ثلاث': '3',
      'ثلاثه': '3',
      'اربع': '4',
      'اربعه': '4',
      'خمس': '5',
      'خمسه': '5',
      'ست': '6',
      'سته': '6',
      'سبع': '7',
      'سبعه': '7',
      'تمن': '8',
      'تمانيه': '8',
      'ثمانيه': '8',
      'تسع': '9',
      'تسعه': '9',
      'عشر': '10',
      'عشره': '10',
      'one': '1',
      'two': '2',
      'three': '3',
      'four': '4',
      'five': '5',
      'six': '6',
    };
    wordMap.forEach((k, v) {
      out = out.replaceAll(RegExp('(^|\\s)$k(?=\\s|\$)'), ' $v ');
    });
    return out.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static List<String> expandTokenSynonyms(String token) =>
      _expandTokenSynonyms(token);

  static List<String> _expandTokenSynonyms(String token) {
    final t = normalizeArabic(token);
    if (t.isEmpty) return const <String>[];
    const map = <String, List<String>>{
      // Property types (EN <-> AR)
      'شقه': ['apartment', 'flat', 'شقه', 'شقة', 'شقق'],
      'شقق': ['apartment', 'flat', 'شقه', 'شقة', 'شقق'],
      'apartment': ['apartment', 'شقه', 'شقة', 'شقق'],
      'flat': ['apartment', 'flat', 'شقه', 'شقة'],
      'فيلا': ['villa', 'فيلا', 'فيلات', 'فيلل', 'فلل'],
      'فيلات': ['villa', 'فيلا', 'فيلات'],
      'فيلل': ['villa', 'فيلا', 'فيلل'],
      'فلل': ['villa', 'فيلا', 'فلل'],
      'villa': ['villa', 'فيلا', 'فيلات', 'فلل'],
      'بنتهاوس': ['penthouse', 'بنتهاوس', 'روف'],
      'روف': ['penthouse', 'roof', 'بنتهاوس', 'روف'],
      'penthouse': ['penthouse', 'بنتهاوس', 'روف'],
      'تاون': ['townhouse', 'town house', 'تاون هاوس', 'تاون'],
      'هاوس': ['townhouse', 'twin house', 'penthouse', 'هاوس'],
      'townhouse': ['townhouse', 'تاون هاوس'],
      'توين': ['twin house', 'twinhouse', 'توين هاوس'],
      'twin': ['twin house', 'توين هاوس'],
      'دوبلكس': ['duplex', 'دوبلكس'],
      'duplex': ['duplex', 'دوبلكس'],
      'شاليه': ['chalet', 'شاليه', 'شاليهات'],
      'شاليهات': ['chalet', 'شاليه', 'شاليهات'],
      'chalet': ['chalet', 'شاليه'],
      'استوديو': ['studio', 'استوديو'],
      'ستوديو': ['studio', 'استوديو'],
      'studio': ['studio', 'استوديو'],
      'ارض': ['residential land', 'land', 'ارض', 'اراضي'],
      'اراضي': ['residential land', 'land', 'ارض', 'اراضي'],
      'land': ['land', 'residential land', 'ارض', 'اراضي'],

      // Compounds & projects (EN <-> AR)
      'كومباوند': ['compound', 'كومباوند', 'كمباوند', 'كمبوند'],
      'كمباوند': ['compound', 'كومباوند', 'كمباوند', 'كمبوند'],
      'كمبوند': ['compound', 'كومباوند', 'كمباوند', 'كمبوند'],
      'compound': ['compound', 'كومباوند', 'كمباوند', 'كمبوند'],
      'ميفيدا': ['mivida', 'ميفيدا', 'new cairo'],
      'mivida': ['mivida', 'ميفيدا'],
      'بالم': ['palm', 'palm hills', 'بالم هيلز'],
      'هيلز': ['hills', 'palm hills', 'بالم هيلز'],
      'سوديك': ['sodic', 'سوديك'],
      'اعمار': ['emaar', 'اعمار'],
      'ماونتن': ['mountain', 'mountain view', 'ماونتن فيو'],
      'مراسي': ['marassi', 'مراسي', 'north coast'],
      'مدينتي': ['madinaty', 'مدينتي', 'new cairo'],
      'الرحاب': ['al rehab', 'rehab', 'الرحاب', 'new cairo'],
      'جولدن': ['golden', 'golden square', 'جولدن سكوير'],
      'سكوير': ['square', 'golden square', 'سكوير'],
      'زيد': ['zed', 'زيد'],
      'هايد': ['hyde', 'hyde park', 'هايد بارك'],
      'الجيريا': ['allegria', 'الجيريا'],
      'بيفرلي': ['beverly', 'beverly hills', 'بيفرلي هيلز'],
      'بورتو': ['porto', 'بورتو'],
      'ريزيدنس': ['residence', 'ريزيدنس'],
      'بارك': ['park', 'بارك'],
      'جاردن': ['garden', 'gardens', 'جاردن'],
      'لاند': ['land', 'لاند'],
      'سيتي': ['city', 'سيتي'],

      // Locations (EN <-> AR)
      'قاهره': ['cairo', 'new cairo', 'القاهره', 'القاهره الجديده'],
      'القاهره': ['cairo', 'new cairo', 'القاهره', 'القاهره الجديده'],
      'cairo': ['cairo', 'new cairo', 'القاهره', 'القاهره الجديده'],
      'تجمع': ['new cairo', 'التجمع', 'القاهره الجديده', 'mivida', 'ميفيدا'],
      'التجمع': ['new cairo', 'التجمع', 'القاهره الجديده', 'mivida', 'ميفيدا'],
      'خامس': ['new cairo', 'التجمع الخامس', 'fifth settlement', 'mivida'],
      'الخامس': ['new cairo', 'التجمع الخامس', 'fifth settlement', 'mivida'],
      'الجديده': ['new cairo', 'القاهره الجديده', 'new capital', 'new'],
      'زايد': ['sheikh zayed', 'الشيخ زايد', 'allegria', 'الجيريا'],
      'الشيخ': ['sheikh zayed', 'الشيخ زايد', 'allegria', 'الجيريا'],
      'zayed': ['sheikh zayed', 'zayed', 'الشيخ زايد', 'زايد'],
      'اكتوبر': ['6th of october', 'october', 'اكتوبر', 'السادس من اكتوبر', 'giza'],
      'october': ['6th of october', 'october', 'اكتوبر', 'السادس من اكتوبر'],
      'عاصمه': ['new capital', 'new administrative capital', 'العاصمه', 'العاصمه الاداريه', 'diplomatic'],
      'العاصمه': ['new capital', 'new administrative capital', 'العاصمه', 'العاصمه الاداريه', 'diplomatic'],
      'الاداريه': ['new capital', 'new administrative capital', 'العاصمه الاداريه'],
      'capital': ['new capital', 'new administrative capital', 'العاصمه', 'العاصمه الاداريه'],
      'ساحل': ['north coast', 'الساحل', 'الساحل الشمالي', 'marassi', 'مراسي', 'matrouh'],
      'الساحل': ['north coast', 'الساحل', 'الساحل الشمالي', 'marassi', 'مراسي', 'matrouh'],
      'الشمالي': ['north coast', 'الساحل الشمالي', 'marassi'],
      'north': ['north coast', 'الساحل الشمالي'],
      'coast': ['north coast', 'الساحل الشمالي'],
      'جونه': ['gouna', 'el gouna', 'الجونه', 'red sea'],
      'الجونه': ['gouna', 'el gouna', 'الجونه', 'red sea'],
      'غردقه': ['hurghada', 'الغردقه', 'red sea'],
      'الغردقه': ['hurghada', 'الغردقه', 'red sea'],
      'سخنه': ['ain sukhna', 'السخنه', 'sukhna'],
      'السخنه': ['ain sukhna', 'السخنه', 'sukhna'],
      'معادي': ['maadi', 'المعادي'],
      'المعادي': ['maadi', 'المعادي'],
      'maadi': ['maadi', 'المعادي'],
      'زمالك': ['zamalek', 'الزمالك'],
      'الزمالك': ['zamalek', 'الزمالك'],
      'اسكندريه': ['alexandria', 'الاسكندريه', 'اسكندريه'],
      'الاسكندريه': ['alexandria', 'الاسكندريه'],
      'alexandria': ['alexandria', 'الاسكندريه'],
      'جيزه': ['giza', 'الجيزه'],
      'الجيزه': ['giza', 'الجيزه'],
      'giza': ['giza', 'الجيزه'],
      'شروق': ['shorouk', 'shorouk city', 'الشروق', 'مدينة الشروق'],
      'الشروق': ['shorouk', 'shorouk city', 'الشروق', 'مدينة الشروق'],
      'عبور': ['obour', 'obour city', 'العبور', 'مدينة العبور'],
      'العبور': ['obour', 'obour city', 'العبور', 'مدينة العبور'],
      'مستقبل': ['mostakbal', 'mostakbal city', 'المستقبل'],
      'المستقبل': ['mostakbal', 'mostakbal city', 'المستقبل'],
      'بدر': ['badr', 'badr city', 'بدر'],
      'هليوبوليس': ['heliopolis', 'new heliopolis', 'مصر الجديده', 'هليوبوليس'],
      'مصر': ['egypt', 'heliopolis', 'مصر', 'مصر الجديده'],
      'حدائق': ['hadayek october', 'حدائق اكتوبر'],
      'شيراتون': ['sheraton', 'شيراتون'],
      'سابا': ['saba pasha', 'سابا باشا'],
      'سهل': ['sahl hasheesh', 'سهل حشيش'],
      'حشيش': ['sahl hasheesh', 'سهل حشيش'],
      'البحر': ['red sea', 'البحر الاحمر', 'ain sukhna'],
      'الاحمر': ['red sea', 'البحر الاحمر'],
      'مطروح': ['matrouh', 'matruh', 'مطروح', 'north coast'],
      'السويس': ['suez', 'السويس', 'ain sukhna'],
      'منصوره': ['mansura', 'new mansoura', 'المنصوره'],
      'دمياط': ['damietta', 'new damietta', 'دمياط'],
      'اسماعيليه': ['ismailia', 'الاسماعيليه'],
      'بورسعيد': ['port said', 'بورسعيد'],
      'اسيوط': ['asyut', 'new assiut', 'اسيوط'],
      'سوهاج': ['sohag', 'new sohag', 'سوهاج'],

      // Status, finishing & payment
      'سوبر': ['super lux', 'سوبر لوكس'],
      'لوكس': ['lux', 'لوكس', 'super lux', 'ultra super lux'],
      'كاش': ['cash', 'كاش', 'نقدا'],
      'cash': ['cash', 'كاش'],
      'تقسيط': ['installment', 'installments', 'تقسيط', 'قسط', 'plan'],
      'قسط': ['installment', 'installments', 'تقسيط', 'قسط'],
      'installment': ['installment', 'installments', 'تقسيط', 'قسط'],
      'جاهز': ['ready', 'ready to move', 'جاهز', 'استلام فوري'],
      'استلام': ['ready', 'ready to move', 'استلام', 'جاهز'],
      'تحت': ['off-plan', 'تحت الانشاء'],
      'انشاء': ['off-plan', 'تحت الانشاء'],
      'بيع': ['sale', 'بيع', 'للبيع'],
      'للبيع': ['sale', 'بيع', 'للبيع'],
      'ايجار': ['rent', 'ايجار', 'للايجار'],
      'للايجار': ['rent', 'ايجار', 'للايجار'],
    };

    final out = <String>{t};
    final dynamicAlts = _dynamicSynonymMap[t];
    if (dynamicAlts != null) out.addAll(dynamicAlts);
    final baseAlts = map[t];
    if (baseAlts != null) out.addAll(baseAlts);

    // Prefix matching for partial queries (e.g. "كوم" -> "كومباوند" -> "compound", "comp" -> "compound")
    if (t.length >= 2) {
      for (final entry in map.entries) {
        if (normalizeArabic(entry.key).startsWith(t)) {
          out.addAll(entry.value);
        }
      }
      for (final entry in _dynamicSynonymMap.entries) {
        if (normalizeArabic(entry.key).startsWith(t)) {
          out.addAll(entry.value);
        }
      }
    }
    return out.toList();
  }

  static AqariParsedSearchQuery parseNaturalSearchQuery(String rawQuery) {
    var working = _replaceArabicNumberWords(rawQuery);
    int? exactBedrooms;
    double? maxPriceM;
    double? minPriceM;
    String? planMode;
    String? unitType;

    // 1. Price ceilings: "اقل من 10 مليون", "تحت 10 مليون", "under 10 million", "below 10m"
    final maxPriceRe = RegExp(
      r'(?:اقل\s+من|تحت|بحد\s+اقصي|حد\s+اقصي|under|below|less\s+than|max)\s*(\d+(?:\.\d+)?)\s*(?:مليون(?:\s*جنيه)?|million|m\b|جنيه|egp)?',
      caseSensitive: false,
    );
    final maxMatch = maxPriceRe.firstMatch(working);
    if (maxMatch != null) {
      final numVal = double.tryParse(maxMatch.group(1) ?? '');
      if (numVal != null) {
        final matchedText = maxMatch.group(0) ?? '';
        maxPriceM = (matchedText.contains('مليون') ||
                matchedText.contains('million') ||
                RegExp(r'\d\s*m\b', caseSensitive: false).hasMatch(matchedText) ||
                numVal < 1000)
            ? numVal
            : numVal / 1000000.0;
      }
      working = working.replaceRange(maxMatch.start, maxMatch.end, ' ');
    }

    // 2. Price floors: "اكتر من 5 مليون", "فوق 5 مليون", "above 5 million", "over 5m"
    final minPriceRe = RegExp(
      r'(?:اكتر\s+من|اكثر\s+من|فوق|من|above|over|more\s+than|min)\s*(\d+(?:\.\d+)?)\s*(?:مليون(?:\s*جنيه)?|million|m\b|egp)',
      caseSensitive: false,
    );
    final minMatch = minPriceRe.firstMatch(working);
    if (minMatch != null) {
      final numVal = double.tryParse(minMatch.group(1) ?? '');
      if (numVal != null) {
        minPriceM = numVal < 1000 ? numVal : numVal / 1000000.0;
      }
      working = working.replaceRange(minMatch.start, minMatch.end, ' ');
    }

    // 3. Bedrooms: "3 غرف", "3 غرفة نوم", "3 bedroom", "3 beds", "studio"
    final bedRe = RegExp(
      r'(\d+)\s*(?:غرف\s*نوم|غرفه\s*نوم|غرف|غرفه|bedrooms?|beds?|br\b|rooms?)',
      caseSensitive: false,
    );
    final bedMatch = bedRe.firstMatch(working);
    if (bedMatch != null) {
      exactBedrooms = int.tryParse(bedMatch.group(1) ?? '');
      working = working.replaceRange(bedMatch.start, bedMatch.end, ' ');
    } else if (working.contains('استوديو') || working.contains('studio')) {
      exactBedrooms = 0;
    }

    // 4. Plan status: Ready / Off-Plan
    const readyPhrases = [
      'جاهزه للاستلام',
      'جاهز للاستلام',
      'استلام فوري',
      'جاهزه للسكن',
      'جاهز للسكن',
      'جاهزه',
      'جاهز',
      'ready to move',
      'ready',
    ];
    const offPlanPhrases = [
      'تحت الانشاء',
      'قيد الانشاء',
      'لسه بيتبني',
      'تحت التنفيذ',
      'under construction',
      'off-plan',
      'off plan',
    ];
    for (final phrase in offPlanPhrases) {
      if (working.contains(phrase)) {
        planMode = 'Off-Plan';
        working = working.replaceAll(phrase, ' ');
      }
    }
    if (planMode == null) {
      for (final phrase in readyPhrases) {
        if (working.contains(phrase)) {
          planMode = 'Ready';
          working = working.replaceAll(phrase, ' ');
        }
      }
    }

    // 5. Property type extraction for strict unit-type filtering & Supabase RPC
    if (working.contains('شقه') ||
        working.contains('شقق') ||
        working.contains('apartment') ||
        working.contains('flat')) {
      unitType = 'Apartment';
    } else if (working.contains('فيلا') ||
        working.contains('فيلات') ||
        working.contains('فيلل') ||
        working.contains('فلل') ||
        working.contains('villa')) {
      unitType = 'Villa';
    } else if (working.contains('بنتهاوس') || working.contains('penthouse')) {
      unitType = 'Penthouse';
    } else if (working.contains('تاون هاوس') ||
        working.contains('تاونهاوس') ||
        working.contains('townhouse') ||
        working.contains('town house')) {
      unitType = 'Townhouse';
    } else if (working.contains('توين هاوس') ||
        working.contains('توينهاوس') ||
        working.contains('twinhouse') ||
        working.contains('twin house')) {
      unitType = 'Twin House';
    } else if (working.contains('دوبلكس') || working.contains('duplex')) {
      unitType = 'Duplex';
    } else if (working.contains('شاليه') || working.contains('chalet')) {
      unitType = 'Chalet';
    } else if (working.contains('استوديو') ||
        working.contains('ستوديو') ||
        working.contains('studio')) {
      unitType = 'Studio';
    } else if (working.contains('اراضي') ||
        working.contains('ارض') ||
        working.contains('residential land') ||
        RegExp(r'\bland\b', caseSensitive: false).hasMatch(working)) {
      unitType = 'Residential Land';
    }

    // 6. Location hint for Supabase RPC
    String? locationQuery;
    if (working.contains('التجمع الخامس') ||
        working.contains('القاهره الجديده') ||
        working.contains('new cairo')) {
      locationQuery = 'New Cairo';
    } else if (working.contains('الشيخ زايد') ||
        working.contains('sheikh zayed')) {
      locationQuery = 'Sheikh Zayed';
    } else if (working.contains('اكتوبر') || working.contains('october')) {
      locationQuery = '6th of October';
    } else if (working.contains('العاصمه') || working.contains('new capital')) {
      locationQuery = 'New Administrative Capital';
    } else if (working.contains('الساحل') || working.contains('north coast')) {
      locationQuery = 'North Coast';
    } else if (working.contains('القاهره') || working.contains('cairo')) {
      locationQuery = 'Cairo';
    }

    const stopWords = {
      'في', 'من', 'علي', 'عن', 'الي', 'او', 'و', 'عايز', 'عاوزه', 'عاوز',
      'محتاج', 'محتاجه', 'ابحث', 'ادور', 'دور', 'بكام', 'كم', 'سعر',
      'اسعار', 'عقار', 'عقارات', 'وحده', 'وحدات', 'للبيع', 'للايجار',
      'مصر', 'استلام', 'فوري', 'للاستلام', 'للسكن',
      'متر', 'م', 'م²', 'م2', 'sqm', 'm2', 'm²',
      'in', 'at', 'for', 'a', 'an', 'the', 'to', 'of', 'find', 'me',
      'looking', 'properties', 'property', 'homes', 'home', 'units', 'egypt',
    };
    final residualTokens = working
        .split(RegExp(r'[\s,،]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && !stopWords.contains(e))
        .toList();

    return AqariParsedSearchQuery(
      normalizedQuery: normalizeArabic(rawQuery),
      exactBedrooms: exactBedrooms,
      maxPriceMillions: maxPriceM,
      minPriceMillions: minPriceM,
      planMode: planMode,
      unitType: unitType,
      locationQuery: locationQuery,
      residualTokens: residualTokens,
    );
  }

  List<AqariUnit> filterUnits({
    String? queryOverride,
    String? tabMode,
  }) {
    final rawQ = (queryOverride ?? searchQuery).trim();
    final parsed = parseNaturalSearchQuery(rawQ);

    return publishedUnits.where((u) {
      if (tabMode == 'Off-Plan' && !u.isOffPlan) return false;
      if (tabMode == 'Ready to Move' && u.isOffPlan) return false;
      if (tabMode == 'Favorites' && !favoriteUnitIds.contains(u.unitId)) {
        return false;
      }

      if (parsed.planMode == 'Ready' && u.isOffPlan) return false;
      if (parsed.planMode == 'Off-Plan' && !u.isOffPlan) return false;
      if (parsed.unitType != null) {
        final actualType = u.unitType.toLowerCase().replaceAll(' ', '');
        final targetType = parsed.unitType!.toLowerCase().replaceAll(' ', '');
        if (actualType != targetType) return false;
      }
      if (parsed.exactBedrooms != null && u.bedrooms != parsed.exactBedrooms) {
        return false;
      }
      if (parsed.maxPriceMillions != null &&
          u.listedPriceMillions > parsed.maxPriceMillions!) {
        return false;
      }
      if (parsed.minPriceMillions != null &&
          u.listedPriceMillions < parsed.minPriceMillions!) {
        return false;
      }

      if (parsed.residualTokens.isNotEmpty) {
        final paymentArEn = u.monthlyInstallment > 0
            ? 'installments تقسيط قسط'
            : 'cash كاش نقدا فوري';
        final finishingAr = switch (u.finishing.toLowerCase()) {
          'ultra super lux' => 'ألترا سوبر لوكس سوبر لوكس',
          'super lux' => 'سوبر لوكس',
          'fully finished' => 'تشطيب كامل سوبر لوكس',
          'semi finished' || 'semi-finished' => 'نصف تشطيب',
          'core & shell' => 'على الطوب',
          _ => '',
        };
        final purposeArEn = u.purpose.toLowerCase() == 'rent'
            ? 'rent ايجار للايجار'
            : 'sale بيع للبيع';
        final planArEn = u.isOffPlan
            ? 'off-plan تحت الانشاء قيد الانشاء'
            : 'ready ready to move جاهز استلام فوري';
        final hay = normalizeArabic(
          '${u.title} ${u.titleAr} ${u.district} ${AqariUnit.translateLocationAr(u.district)} '
          '${u.city} ${AqariUnit.translateLocationAr(u.city)} '
          '${u.governorate} ${AqariUnit.translateLocationAr(u.governorate)} '
          '${u.unitType} ${AqariUnit.unitTypeAr(u.unitType)} '
          '${u.developerName} ${u.projectName} ${u.finishing} $finishingAr '
          '${u.handoverLabel} $planArEn $purposeArEn ${u.areaSqm.round()} ${u.bedrooms} ${u.bathrooms} $paymentArEn',
        );
        final allTokensMatch = parsed.residualTokens.every((tok) {
          final alts = _expandTokenSynonyms(tok);
          return alts.any((a) => hay.contains(normalizeArabic(a)));
        });
        if (!allTokensMatch) return false;
      }

      if (filtersApplied) {
        if (filterPurpose != 'Any' && u.purpose != filterPurpose) return false;
        if (filterTypes.isNotEmpty && !filterTypes.contains(u.unitType)) {
          return false;
        }
        final priceM = u.listedPriceMillions;
        if (priceM < minPriceM || priceM > maxPriceM) return false;
        if (u.areaSqm < minAreaSqm || u.areaSqm > maxAreaSqm) return false;
        if (filterBeds != 'Any') {
          final minB = int.tryParse(filterBeds.replaceAll('+', '')) ?? 0;
          if (u.bedrooms < minB) return false;
        }
        if (filterBaths != 'Any') {
          final minBa = int.tryParse(filterBaths.replaceAll('+', '')) ?? 0;
          if (u.bathrooms < minBa) return false;
        }
        if (filterFinishing != 'Any' &&
            u.finishing.toLowerCase() != filterFinishing.toLowerCase()) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void setNotificationSetting({
    bool? recommendations,
    bool? newMatching,
    bool? priceUpdates,
    bool? viewingReminders,
  }) {
    if (recommendations != null) notifRecommendations = recommendations;
    if (newMatching != null) notifNewMatching = newMatching;
    if (priceUpdates != null) notifPriceUpdates = priceUpdates;
    if (viewingReminders != null) notifViewingReminders = viewingReminders;
    notifyListeners();
  }

  void setUiDensity(String density) {
    uiDensity = density;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query.trim();
    notifyListeners();
  }

  void applyFilters({
    required String purpose,
    required Set<String> types,
    required double minPrice,
    required double maxPrice,
    required double minArea,
    required double maxArea,
    required String beds,
    required String baths,
    required String furnishing,
    required String finishing,
    required String handover,
  }) {
    filterPurpose = purpose;
    filterTypes = Set<String>.from(types);
    minPriceM = minPrice;
    maxPriceM = maxPrice;
    minAreaSqm = minArea;
    maxAreaSqm = maxArea;
    filterBeds = beds;
    filterBaths = baths;
    filterFurnishing = furnishing;
    filterFinishing = finishing;
    filterHandover = handover;
    filtersApplied = true;
    notifyListeners();
  }

  void resetFilters() {
    searchQuery = '';
    filterPurpose = 'For Sale';
    filterTypes = {'Villa', 'Penthouse', 'Apartment', 'Townhouse'};
    minPriceM = 5;
    maxPriceM = 60;
    minAreaSqm = 80;
    maxAreaSqm = 1200;
    filterBeds = 'Any';
    filterBaths = 'Any';
    filterFurnishing = 'Any';
    filterFinishing = 'Any';
    filterHandover = 'Any';
    filtersApplied = false;
    notifyListeners();
  }

  String get homeRouteForRole {
    if (_lockedRole == 'investor') {
      return AqariRouteNames.investorDashboard;
    }
    return AqariRouteNames.home;
  }

  String get roleDisplayTitle {
    if (_lockedRole == 'investor') {
      return isArabic ? 'مستثمر عقاري' : 'Property Investor';
    }
    return isArabic ? 'مشتري ومالك عقار' : 'Buyer & Property Owner';
  }
}

String tr(String en, String ar) => AqariAppState.instance.isArabic ? ar : en;

List<AqariUnit> _seedDefaultUnits() => [
  const AqariUnit(
    unitId: 1,
    sellerId: 1,
    projectId: 1,
    locationId: 1,
    title: 'The Palm Sanctuary Signature Villa',
    titleAr: 'فيلا ذا بالم سانكتشواري الفاخرة',
    unitType: 'Villa',
    purpose: 'For Sale',
    areaSqm: 620,
    bedrooms: 5,
    bathrooms: 6,
    finishing: 'Ultra Super Lux',
    handoverLabel: 'Off-Plan • 2026',
    listedPrice: 34500000,
    predictedPrice: 36200000,
    status: 'published',
    governorate: 'Cairo',
    city: 'New Cairo',
    district: 'Golden Square / Mivida',
    developerName: 'Emaar Misr',
    projectName: 'Mivida Residences',
    imageUrl: 'assets/images/prop_villa_pool.jpg',
    galleryUrls: ['assets/images/prop_villa_pool.jpg', 'assets/images/prop_interior.jpg'],
    downPayment: 5750000,
    monthlyInstallment: 299479,
    durationMonths: 96,
    sellerType: 'developer',
  ),
  const AqariUnit(
    unitId: 2,
    sellerId: 2,
    projectId: 2,
    locationId: 2,
    title: 'Skyline Duplex Penthouse with Golf Views',
    titleAr: 'بنتهاوس سكاي لاين دوبلكس بإطلالة جولف',
    unitType: 'Penthouse',
    purpose: 'For Sale',
    areaSqm: 410,
    bedrooms: 4,
    bathrooms: 4,
    finishing: 'Ultra Super Lux',
    handoverLabel: 'Ready to Move',
    listedPrice: 22800000,
    predictedPrice: 23950000,
    status: 'published',
    governorate: 'Giza',
    city: 'Sheikh Zayed',
    district: 'Allegria',
    developerName: 'SODIC Prestige',
    projectName: 'Allegria Golf Estates',
    imageUrl: 'assets/images/prop_penthouse.jpg',
    galleryUrls: ['assets/images/prop_penthouse.jpg', 'assets/images/prop_interior.jpg'],
    downPayment: 22800000,
    monthlyInstallment: 0,
    durationMonths: 1,
    sellerType: 'developer',
  ),
  const AqariUnit(
    unitId: 3,
    sellerId: 3,
    projectId: 3,
    locationId: 3,
    title: 'Verona Heights Luxury Residence',
    titleAr: 'مسكن فيرونا هايتس الفاخر',
    unitType: 'Apartment',
    purpose: 'For Sale',
    areaSqm: 245,
    bedrooms: 3,
    bathrooms: 3,
    finishing: 'Super Lux',
    handoverLabel: 'Off-Plan • 8-Year Plan',
    listedPrice: 16200000,
    predictedPrice: 17400000,
    status: 'published',
    governorate: 'Cairo',
    city: 'New Administrative Capital',
    district: 'R7 Diplomatic Quarter',
    developerName: 'Misr Italia Properties',
    projectName: 'Il Bosco / Verona Heights',
    imageUrl: 'assets/images/prop_apartment.jpg',
    galleryUrls: ['assets/images/prop_apartment.jpg', 'assets/images/prop_capital_duplex.jpg'],
    downPayment: 1620000,
    monthlyInstallment: 168750,
    durationMonths: 96,
    sellerType: 'developer',
  ),
  const AqariUnit(
    unitId: 4,
    sellerId: 4,
    projectId: 1,
    locationId: 4,
    title: 'Marassi Marina Waterfront Suite',
    titleAr: 'جناح مراسي مارينا البحري',
    unitType: 'Apartment',
    purpose: 'For Sale',
    areaSqm: 142,
    bedrooms: 2,
    bathrooms: 2,
    finishing: 'Ultra Super Lux',
    handoverLabel: 'Ready to Move',
    listedPrice: 13500000,
    predictedPrice: 14800000,
    status: 'published',
    governorate: 'Matrouh',
    city: 'North Coast',
    district: 'Sidi Abdel Rahman / Marassi',
    developerName: 'Karim El-Sayed',
    projectName: 'Marassi Marina',
    imageUrl: 'assets/images/prop_marina_chalet.jpg',
    galleryUrls: ['assets/images/prop_marina_chalet.jpg', 'assets/images/prop_interior.jpg'],
    downPayment: 2700000,
    monthlyInstallment: 150000,
    durationMonths: 72,
    sellerType: 'owner',
  ),
];

List<AqariViewingRequest> _seedViewingRequests() => [
  const AqariViewingRequest(
    viewingId: 1,
    unitId: 1,
    unitTitle: 'The Palm Sanctuary Signature Villa',
    unitTitleAr: 'فيلا ذا بالم سانكتشواري الفاخرة',
    locationLabel: 'Mivida, New Cairo',
    requesterName: 'Tarek El-Masry',
    preferredDate: '2026-12-16',
    preferredSlot: '11:30 AM',
    notes: 'Private compound inspection requested.',
    status: 'pending',
  ),
  const AqariViewingRequest(
    viewingId: 2,
    unitId: 2,
    unitTitle: 'Skyline Duplex Penthouse with Golf Views',
    unitTitleAr: 'بنتهاوس سكاي لاين دوبلكس بإطلالة جولف',
    locationLabel: 'Allegria, Sheikh Zayed',
    requesterName: 'Nourhan Adel',
    preferredDate: '2026-12-18',
    preferredSlot: '02:00 PM',
    notes: 'Need parking & roof terrace access.',
    status: 'approved',
  ),
];

List<AqariPurchaseRequest> _seedPurchaseRequests() => [
  const AqariPurchaseRequest(
    requestId: 1,
    unitId: 2,
    sellerId: 2,
    unitTitle: 'Skyline Duplex Penthouse with Golf Views',
    unitTitleAr: 'بنتهاوس سكاي لاين دوبلكس بإطلالة جولف',
    sellerCapacity: 'Developer Direct',
    listedPrice: 22800000,
    buyerRate: 2.0,
    sellerRate: 2.5,
    status: 'initiated',
    createdAt: '2026-12-10',
  ),
];

List<AqariNotificationItem> _seedNotifications() => [
  const AqariNotificationItem(
    notificationId: 1,
    title: 'New Viewing Request Scheduled',
    titleAr: 'طلب معاينة عقار جديد',
    body: 'Tarek El-Masry requested a private viewing for The Palm Sanctuary Villa.',
    bodyAr: 'طلب طارق المصري معاينة خاصة لفيلا ذا بالم سانكتشواري.',
    category: 'viewing',
    isRead: false,
    timeLabel: '20m ago',
  ),
  const AqariNotificationItem(
    notificationId: 2,
    title: 'Escrow Bank Transfer Ready',
    titleAr: 'تفاصيل التحويل البنكي جاهزة',
    body: 'AQARI verified IBAN instructions for Skyline Duplex Penthouse (#PR-1).',
    bodyAr: 'تم تأكيد بيانات الحساب البنكي الرسمي لطلب شراء بنتهاوس سكاي لاين (#PR-1).',
    category: 'payment',
    isRead: false,
    timeLabel: '2h ago',
  ),
  const AqariNotificationItem(
    notificationId: 3,
    title: 'Listing Live on Marketplace',
    titleAr: 'العقار منشور الآن في السوق',
    body: 'Marassi Marina Waterfront Suite is published and visible to buyers.',
    bodyAr: 'جناح مراسي مارينا منشور الآن ومتاح لجميع المشترين والمستثمرين.',
    category: 'listing',
    isRead: true,
    timeLabel: 'Yesterday',
  ),
];
