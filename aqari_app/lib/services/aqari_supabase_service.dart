import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/supabase_config.dart';
import '../models/aqari_models.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../widgets/aqari_property_image.dart';
import 'aqari_notification_service.dart';

class AqariSupabaseException implements Exception {
  final String message;
  final int statusCode;
  final bool phoneProviderDisabled;
  const AqariSupabaseException(
    this.message, [
    this.statusCode = 0,
    this.phoneProviderDisabled = false,
  ]);

  @override
  String toString() => message;
}

/// Core Supabase Auth + PostgREST client for AQARI Mobile App.
///
/// Connects directly to the shared Supabase PostgreSQL database defined in
/// `database/AQARI_Supabase_Schema.sql` (also read by the Admin Web Dashboard).
class AqariSupabaseService {
  AqariSupabaseService._();
  static final AqariSupabaseService instance = AqariSupabaseService._();

  /// Only enabled inside offline unit/widget tests that verify UI flows without
  /// live Supabase Auth tokens; stays `false` in production so failed/unauthed
  /// writes never report false success.
  static bool allowOfflineWrites = false;

  static const String _authPrefKey = 'aqari_supabase_auth_v1';

  String? _accessToken;
  String? _refreshToken;
  String? _currentAuthUid;
  int? _currentUserId;
  String? _currentEmail;

  bool get isConfigured => SupabaseConfig.isConfigured;
  bool get isSignedIn => _accessToken != null;
  String? get currentAuthUid => _currentAuthUid;
  int? get currentUserId => _currentUserId;
  String? get currentEmail => _currentEmail;

  Map<String, String> get _headers => {
    'apikey': SupabaseConfig.supabaseAnonKey,
    'Authorization': 'Bearer ${_accessToken ?? SupabaseConfig.supabaseAnonKey}',
    'Content-Type': 'application/json; charset=utf-8',
  };

  String? _fallbackNameFromEmail(String? email) {
    final mail = email?.trim() ?? '';
    if (!mail.contains('@')) return null;
    final prefix = mail.split('@').first.trim();
    return prefix.isNotEmpty ? prefix : null;
  }

  /// Signs up a new user via Supabase Auth (`/auth/v1/signup`).
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? lockedRole,
  }) async {
    _ensureConfigured();
    final trimmedPhone = phone?.trim();
    final res = await _request(
      'POST',
      '${SupabaseConfig.authBaseUrl}/signup',
      body: {
        'email': email.trim(),
        'password': password,
        'data': {
          'full_name': fullName.trim(),
          if (trimmedPhone != null && trimmedPhone.isNotEmpty)
            'phone': trimmedPhone,
          'preferred_locale': AqariAppState.instance.locale,
          if (lockedRole != null) 'locked_role': lockedRole,
        },
      },
    );
    _captureAuthSession(res, fallbackEmail: email);
    AqariAppState.instance.setUserProfile(
      fullName: fullName.trim(),
      email: email.trim(),
      phone: trimmedPhone,
    );
    if (_accessToken != null) {
      await syncProfileId();
      if (trimmedPhone != null && trimmedPhone.isNotEmpty) {
        await saveUserPhone(trimmedPhone, replaceExisting: true);
      }
      await updatePreferredLocale(AqariAppState.instance.locale);
    }
    return res;
  }

  /// Signs in with email & password (`/auth/v1/token?grant_type=password`),
  /// verifying the user record exists in `public.users` database.
  Future<Map<String, dynamic>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    _ensureConfigured();
    final res = await _request(
      'POST',
      '${SupabaseConfig.authBaseUrl}/token?grant_type=password',
      body: {'email': email.trim(), 'password': password},
    );
    _captureAuthSession(res, fallbackEmail: email);
    final profile = await syncProfileId();
    if (profile == null) {
      await signOut();
      throw const AqariSupabaseException(
        'Invalid Email or Password — user account not found in database.',
        401,
      );
    }
    final dbPhone = await fetchUserPhone(profile['user_id'] as int);
    final rawMeta = (res['user'] is Map<String, dynamic> &&
            res['user']['user_metadata'] is Map<String, dynamic>)
        ? res['user']['user_metadata'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final metaPhone = rawMeta['phone']?.toString().trim();
    final effectivePhone = (dbPhone != null && dbPhone.trim().isNotEmpty)
        ? dbPhone.trim()
        : (metaPhone != null && metaPhone.isNotEmpty ? metaPhone : '');
    if ((dbPhone == null || dbPhone.trim().isEmpty) &&
        effectivePhone.isNotEmpty) {
      await saveUserPhone(effectivePhone);
    }
    final dbFullName = profile['full_name']?.toString().trim() ?? '';
    final effectiveName =
        (dbFullName.isNotEmpty && dbFullName != 'AQARI User')
            ? dbFullName
            : (_fallbackNameFromEmail(email) ?? dbFullName);
    final metaPhotoRemoved = rawMeta['photo_removed'] == true;
    final resolvedAvatar = metaPhotoRemoved
        ? ''
        : (profile['avatar_url']?.toString().trim().isNotEmpty == true
            ? profile['avatar_url'].toString().trim()
            : (rawMeta['avatar_url'] ?? rawMeta['picture'])?.toString().trim() ?? '');
    AqariAppState.instance.setUserProfile(
      fullName: effectiveName,
      email: profile['email']?.toString() ?? email.trim(),
      phone: effectivePhone,
      avatarUrl: resolvedAvatar,
      photoRemoved: metaPhotoRemoved,
      city: profile['city']?.toString() ?? rawMeta['city']?.toString(),
      gender: profile['gender']?.toString() ?? rawMeta['gender']?.toString(),
      dob: profile['date_of_birth']?.toString() ?? rawMeta['dob']?.toString(),
      dbUserId: profile['user_id'] as int?,
      dbLockedRole: profile['locked_role']?.toString(),
      preferredLocale: profile['preferred_locale']?.toString(),
    );
    await _persistAuthTokens();
    if (AqariAppState.instance.hasExplicitLocale) {
      await updatePreferredLocale(AqariAppState.instance.locale);
    }
    await loadCatalogAndUserData();
    return res;
  }

  static const String mobileOAuthCallbackUrl = 'com.aqari.app://login-callback';

  /// Launches real Supabase Google OAuth flow (`provider=google`).
  Future<void> signInWithGoogleOAuth() async {
    _ensureConfigured();
    // Check if Google provider is enabled on Supabase Auth before redirecting.
    try {
      final settings = await _request(
        'GET',
        '${SupabaseConfig.authBaseUrl}/settings',
      );
      final external = settings['external'];
      if (external is Map<String, dynamic> && external['google'] != true) {
        throw const AqariSupabaseException(
          'Google Sign-In provider is not enabled in Supabase Dashboard yet (Authentication -> Providers -> Google).',
          400,
        );
      }
    } catch (e) {
      if (e is AqariSupabaseException) rethrow;
    }

    final redirectTo = kIsWeb ? Uri.base.origin : mobileOAuthCallbackUrl;
    final oauthUri = Uri.parse(
      '${SupabaseConfig.authBaseUrl}/authorize'
      '?provider=google&redirect_to=${Uri.encodeComponent(redirectTo)}',
    );
    final launched = await launchUrl(
      oauthUri,
      mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
      webOnlyWindowName: kIsWeb ? '_self' : null,
    );
    if (!launched) {
      throw const AqariSupabaseException(
        'Could not open Google authentication browser window.',
      );
    }
  }

  /// Extracts an OAuth error message if Google/Supabase redirected back with `?error=`.
  String? extractOAuthError(Uri uri) {
    final params = _extractUriParams(uri);
    final desc = params['error_description'] ?? params['error'];
    if (desc != null && desc.trim().isNotEmpty) {
      return desc.trim();
    }
    return null;
  }

  Map<String, String> _extractUriParams(Uri uri) {
    if (uri.fragment.isNotEmpty) {
      final cleaned = uri.fragment.startsWith('?')
          ? uri.fragment.substring(1)
          : uri.fragment;
      final fragParams = Uri.splitQueryString(cleaned);
      if (fragParams.isNotEmpty) return fragParams;
    }
    return uri.queryParameters;
  }

  Future<void> _persistAuthTokens() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_accessToken == null || _accessToken!.isEmpty) {
        await prefs.remove(_authPrefKey);
        return;
      }
      await prefs.setString(
        _authPrefKey,
        jsonEncode({
          'access_token': _accessToken,
          'refresh_token': _refreshToken,
          'auth_uid': _currentAuthUid,
          'user_id': _currentUserId,
          'email': _currentEmail,
        }),
      );
    } catch (_) {}
  }

  /// Restores saved Supabase auth session across app restarts and refreshes expired JWTs.
  Future<bool> restorePersistedSession() async {
    if (!isConfigured) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_authPrefKey);
      if (raw == null || raw.isEmpty) return false;
      final saved = jsonDecode(raw);
      if (saved is! Map<String, dynamic>) return false;

      _accessToken = saved['access_token']?.toString();
      _refreshToken = saved['refresh_token']?.toString();
      _currentAuthUid = saved['auth_uid']?.toString();
      _currentUserId = (saved['user_id'] as num?)?.toInt();
      _currentEmail = saved['email']?.toString();
      if (_accessToken == null || _accessToken!.isEmpty) return false;

      Map<String, dynamic>? userRes;
      try {
        userRes = await _request('GET', '${SupabaseConfig.authBaseUrl}/user');
      } catch (_) {
        if (_refreshToken != null && _refreshToken!.isNotEmpty) {
          try {
            final refreshed = await _request(
              'POST',
              '${SupabaseConfig.authBaseUrl}/token?grant_type=refresh_token',
              body: {'refresh_token': _refreshToken},
            );
            _captureAuthSession(refreshed, fallbackEmail: _currentEmail ?? '');
            userRes = refreshed['user'] is Map<String, dynamic>
                ? refreshed['user'] as Map<String, dynamic>
                : await _request('GET', '${SupabaseConfig.authBaseUrl}/user');
          } catch (_) {
            // Network offline: keep locally persisted profile/session intact.
            return _currentAuthUid != null;
          }
        } else {
          return _currentAuthUid != null;
        }
      }

      if (userRes['id'] != null) {
        _currentAuthUid = userRes['id']?.toString();
        _currentEmail = userRes['email']?.toString() ?? _currentEmail;
        final meta = userRes['user_metadata'] is Map<String, dynamic>
            ? userRes['user_metadata'] as Map<String, dynamic>
            : const <String, dynamic>{};
        final profile = await syncProfileId();
        final phone = profile?['user_id'] != null
            ? await fetchUserPhone(profile!['user_id'] as int)
            : null;
        final metaPhotoRemoved = meta['photo_removed'] == true;
        final resolvedAvatar = metaPhotoRemoved
            ? ''
            : (profile?['avatar_url']?.toString().trim().isNotEmpty == true
                ? profile!['avatar_url'].toString().trim()
                : (meta['avatar_url'] ?? meta['picture'])?.toString().trim() ?? '');
        AqariAppState.instance.setUserProfile(
          fullName: profile?['full_name']?.toString() ??
              (meta['full_name'] ?? meta['name'])?.toString(),
          email: profile?['email']?.toString() ?? _currentEmail,
          phone: (phone != null && phone.trim().isNotEmpty)
              ? phone.trim()
              : meta['phone']?.toString(),
          avatarUrl: resolvedAvatar,
          photoRemoved: metaPhotoRemoved,
          city: profile?['city']?.toString() ?? meta['city']?.toString(),
          gender: profile?['gender']?.toString() ?? meta['gender']?.toString(),
          dob: profile?['date_of_birth']?.toString() ?? meta['dob']?.toString(),
          dbUserId: profile?['user_id'] as int?,
          dbLockedRole: profile?['locked_role']?.toString() ??
              meta['locked_role']?.toString(),
          preferredLocale: profile?['preferred_locale']?.toString(),
        );
        await _persistAuthTokens();
        await loadCatalogAndUserData();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Parses Supabase OAuth redirect `#access_token=...` on app startup or deep link.
  Future<String?> handleOAuthCallbackUri(Uri uri) async {
    if (!isConfigured) return null;
    final params = _extractUriParams(uri);
    final token = params['access_token'];
    if (token == null || token.isEmpty) return null;

    _accessToken = token;
    if (params['refresh_token'] != null && params['refresh_token']!.isNotEmpty) {
      _refreshToken = params['refresh_token'];
    }
    try {
      final userRes = await _request('GET', '${SupabaseConfig.authBaseUrl}/user');
      _currentAuthUid = userRes['id']?.toString();
      _currentEmail = userRes['email']?.toString();
      final meta = userRes['user_metadata'] is Map<String, dynamic>
          ? userRes['user_metadata'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final profile = await syncProfileId();
      final phone = profile?['user_id'] != null
          ? await fetchUserPhone(profile!['user_id'] as int)
          : null;
      final metaName =
          (meta['full_name'] ?? meta['name'])?.toString().trim() ?? '';
      final dbName = profile?['full_name']?.toString().trim() ?? '';
      final effectiveName =
          (metaName.isNotEmpty && (dbName.isEmpty || dbName == 'AQARI User'))
              ? metaName
              : (dbName.isNotEmpty
                  ? dbName
                  : (metaName.isNotEmpty
                      ? metaName
                      : _fallbackNameFromEmail(_currentEmail)));
      if (metaName.isNotEmpty && (dbName.isEmpty || dbName == 'AQARI User')) {
        try {
          await updateRows(
            'users',
            filterQuery: 'auth_uid=eq.$_currentAuthUid',
            values: {'full_name': metaName},
          );
        } catch (_) {}
      }
      final metaPhotoRemoved = meta['photo_removed'] == true;
      final avatarUrl = metaPhotoRemoved
          ? ''
          : (profile?['avatar_url']?.toString().trim().isNotEmpty == true
              ? profile!['avatar_url'].toString().trim()
              : (meta['avatar_url'] ?? meta['picture'])?.toString().trim() ?? '');
      AqariAppState.instance.setUserProfile(
        fullName: effectiveName,
        email: profile?['email']?.toString() ?? _currentEmail,
        phone: (phone != null && phone.trim().isNotEmpty)
            ? phone.trim()
            : (meta['phone']?.toString() ?? ''),
        avatarUrl: avatarUrl,
        photoRemoved: metaPhotoRemoved,
        city: profile?['city']?.toString() ?? meta['city']?.toString(),
        gender: profile?['gender']?.toString() ?? meta['gender']?.toString(),
        dob: profile?['date_of_birth']?.toString() ?? meta['dob']?.toString(),
        dbUserId: profile?['user_id'] as int?,
        dbLockedRole: profile?['locked_role']?.toString(),
        preferredLocale: profile?['preferred_locale']?.toString(),
      );
      await _persistAuthTokens();
      if (AqariAppState.instance.hasExplicitLocale) {
        await updatePreferredLocale(AqariAppState.instance.locale);
      }
      await loadCatalogAndUserData();
      return !AqariAppState.instance.isRoleLocked
          ? AqariRouteNames.userRoleSelection
          : AqariAppState.instance.homeRouteForRole;
    } catch (_) {
      _accessToken = null;
      _refreshToken = null;
      await _persistAuthTokens();
      return null;
    }
  }

  /// Resends signup verification email OTP via Supabase Auth (`/auth/v1/resend`).
  Future<void> resendSignupOtp(String email) async {
    _ensureConfigured();
    await _requestRaw(
      'POST',
      '${SupabaseConfig.authBaseUrl}/resend',
      body: {'type': 'signup', 'email': email.trim()},
    );
  }

  /// Sends password recovery OTP / link (`/auth/v1/recover`).
  Future<void> recoverPassword({required String email}) async {
    _ensureConfigured();
    await _requestRaw(
      'POST',
      '${SupabaseConfig.authBaseUrl}/recover',
      body: {'email': email.trim()},
    );
    AqariAppState.instance.pendingRecoveryEmail = email.trim();
  }

  /// Sends a real SMS OTP via Supabase Auth (`/auth/v1/otp` or `/auth/v1/user`).
  Future<void> sendPhoneOtp({
    required String phone,
    bool updateSignedInUser = false,
  }) async {
    _ensureConfigured();
    final trimmed = phone.trim();
    if (trimmed.isEmpty) {
      throw const AqariSupabaseException('Please enter a valid phone number.', 400);
    }
    try {
      final settings = await _request(
        'GET',
        '${SupabaseConfig.authBaseUrl}/settings',
      );
      final external = settings['external'];
      if (external is Map<String, dynamic> && external['phone'] != true) {
        throw AqariSupabaseException(
          tr(
            'SMS OTP requires Twilio in Supabase Dashboard (Authentication -> Providers -> Phone).',
            'رسائل SMS غير مفعّلة في Supabase بعد (يتطلب ربط Twilio في Authentication -> Providers -> Phone).',
          ),
          400,
          true,
        );
      }
    } catch (e) {
      if (e is AqariSupabaseException) rethrow;
    }

    if (updateSignedInUser && isSignedIn) {
      await _request(
        'PUT',
        '${SupabaseConfig.authBaseUrl}/user',
        body: {'phone': trimmed},
      );
    } else {
      try {
        await _requestRaw(
          'POST',
          '${SupabaseConfig.authBaseUrl}/otp',
          body: {'phone': trimmed},
        );
      } catch (e) {
        final msg = e.toString().toLowerCase();
        if (msg.contains('phone logins are disabled') ||
            msg.contains('unsupported phone provider') ||
            msg.contains('sms')) {
          throw AqariSupabaseException(
            tr(
              'SMS OTP requires Twilio in Supabase Dashboard (Authentication -> Providers -> Phone).',
              'رسائل SMS غير مفعّلة في Supabase بعد (يتطلب ربط Twilio في Authentication -> Providers -> Phone).',
            ),
            400,
            true,
          );
        }
        rethrow;
      }
    }
  }

  /// Verifies a 6-digit SMS OTP via Supabase Auth (`/auth/v1/verify`).
  Future<Map<String, dynamic>> verifyPhoneOtp({
    required String phone,
    required String token,
    bool isPhoneChange = false,
  }) async {
    _ensureConfigured();
    final trimmedPhone = phone.trim();
    final res = await _request(
      'POST',
      '${SupabaseConfig.authBaseUrl}/verify',
      body: {
        'phone': trimmedPhone,
        'token': token.trim(),
        'type': isPhoneChange ? 'phone_change' : 'sms',
      },
    );
    _captureAuthSession(res, fallbackEmail: _currentEmail ?? '');
    if (isSignedIn) {
      await syncProfileId();
      await saveUserPhone(trimmedPhone, replaceExisting: true);
    }
    AqariAppState.instance.setUserProfile(phone: trimmedPhone);
    return res;
  }

  /// Verifies 6-digit OTP (`type`: 'signup' | 'recovery' | 'email').
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String token,
    String type = 'signup',
  }) async {
    _ensureConfigured();
    final res = await _request(
      'POST',
      '${SupabaseConfig.authBaseUrl}/verify',
      body: {
        'email': email.trim(),
        'token': token.trim(),
        'type': type,
      },
    );
    _captureAuthSession(res, fallbackEmail: email);
    final profile = await syncProfileId();
    final dbPhone = profile?['user_id'] != null
        ? await fetchUserPhone(profile!['user_id'] as int)
        : null;
    final pendingPhone = AqariAppState.instance.currentUserPhone.trim();
    if ((dbPhone == null || dbPhone.trim().isEmpty) && pendingPhone.isNotEmpty) {
      await saveUserPhone(pendingPhone, replaceExisting: true);
    }
    AqariAppState.instance.setUserProfile(
      fullName: profile?['full_name']?.toString(),
      email: profile?['email']?.toString() ?? email.trim(),
      phone: (dbPhone != null && dbPhone.trim().isNotEmpty)
          ? dbPhone.trim()
          : pendingPhone,
      dbUserId: profile?['user_id'] as int?,
      dbLockedRole: profile?['locked_role']?.toString(),
      preferredLocale: profile?['preferred_locale']?.toString(),
    );
    if (AqariAppState.instance.hasExplicitLocale) {
      await updatePreferredLocale(AqariAppState.instance.locale);
    }
    return res;
  }

  /// Updates authenticated user's password (`/auth/v1/user`).
  Future<Map<String, dynamic>> updatePassword({
    required String newPassword,
  }) async {
    _ensureConfigured();
    if (_accessToken == null) {
      throw const AqariSupabaseException(
        'No active recovery session. Please verify the OTP first.',
        401,
      );
    }
    return _request(
      'PUT',
      '${SupabaseConfig.authBaseUrl}/user',
      body: {'password': newPassword},
    );
  }

  /// Clears active local auth session and calls Supabase `/auth/v1/logout`.
  Future<void> signOut() async {
    if (isConfigured && _accessToken != null) {
      try {
        await _requestRaw('POST', '${SupabaseConfig.authBaseUrl}/logout');
      } catch (_) {}
    }
    _accessToken = null;
    _refreshToken = null;
    _currentAuthUid = null;
    _currentUserId = null;
    _currentEmail = null;
    await _persistAuthTokens();
    AqariAppState.instance.clearUserSession();
  }

  /// Fetches `public.users` row matching current `auth_uid`.
  Future<Map<String, dynamic>?> syncProfileId() async {
    if (!isConfigured || _currentAuthUid == null) return null;
    final rows = await selectRows(
      'users',
      query: 'auth_uid=eq.$_currentAuthUid&select=*',
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    _currentUserId = row['user_id'] as int?;
    return row;
  }

  /// Fetches first stored phone number for `userId` from `public.user_phones`.
  Future<String?> fetchUserPhone(int userId) async {
    if (!isConfigured) return null;
    try {
      final rows = await selectRows(
        'user_phones',
        query: 'user_id=eq.$userId&select=phone&limit=1',
      );
      if (rows.isNotEmpty) {
        return rows.first['phone']?.toString();
      }
    } catch (_) {}
    return null;
  }

  /// Saves (or replaces) user's phone number into `public.user_phones` when signed in.
  Future<void> saveUserPhone(
    String phone, {
    bool replaceExisting = false,
  }) async {
    if (!isConfigured || _currentUserId == null || phone.trim().isEmpty) return;
    try {
      if (replaceExisting) {
        await deleteRows('user_phones', filterQuery: 'user_id=eq.$_currentUserId');
      }
      await _requestRaw(
        'POST',
        '${SupabaseConfig.restBaseUrl}/user_phones',
        body: {'user_id': _currentUserId, 'phone': phone.trim()},
        extraHeaders: {'Prefer': 'resolution=ignore-duplicates'},
      );
    } catch (_) {}
  }

  /// Locks user role once in `public.users` (`buyer_owner` or `investor`).
  Future<void> saveLockedRole(String role) async {
    if (!isConfigured || _currentAuthUid == null) return;
    final normalized = role == 'investor' ? 'investor' : 'buyer_owner';
    await _requestRaw(
      'PATCH',
      '${SupabaseConfig.restBaseUrl}/users?auth_uid=eq.$_currentAuthUid',
      body: {'locked_role': normalized},
      extraHeaders: {'Prefer': 'return=representation'},
    );
    if (_currentUserId != null) {
      try {
        final roleRows = await selectRows(
          'roles',
          query: 'role_name=eq.$normalized&select=role_id',
        );
        if (roleRows.isNotEmpty) {
          final roleId = roleRows.first['role_id'];
          await _requestRaw(
            'POST',
            '${SupabaseConfig.restBaseUrl}/user_roles',
            body: {'user_id': _currentUserId, 'role_id': roleId},
            extraHeaders: {'Prefer': 'resolution=ignore-duplicates'},
          );
        }
      } catch (_) {}
    }
  }

  /// Updates user's preferred locale (`en` / `ar`) in `public.users`.
  Future<void> updatePreferredLocale(String locale) async {
    if (!isConfigured || _currentAuthUid == null) return;
    try {
      await _requestRaw(
        'PATCH',
        '${SupabaseConfig.restBaseUrl}/users?auth_uid=eq.$_currentAuthUid',
        body: {'preferred_locale': locale},
      );
    } catch (_) {}
  }

  /// Generic SELECT helper against Supabase PostgREST (`/rest/v1/<table>`).
  Future<List<Map<String, dynamic>>> selectRows(
    String table, {
    String query = 'select=*',
  }) async {
    _ensureConfigured();
    final url = '${SupabaseConfig.restBaseUrl}/$table?$query';
    final decoded = await _requestRaw('GET', url);
    if (decoded is List) {
      return decoded.cast<Map<String, dynamic>>();
    }
    return const [];
  }

  /// Generic INSERT helper against Supabase PostgREST (`/rest/v1/<table>`).
  Future<List<Map<String, dynamic>>> insertRow(
    String table,
    Map<String, dynamic> values,
  ) async {
    _ensureConfigured();
    final decoded = await _requestRaw(
      'POST',
      '${SupabaseConfig.restBaseUrl}/$table',
      body: values,
      extraHeaders: {'Prefer': 'return=representation'},
    );
    if (decoded is List) {
      return decoded.cast<Map<String, dynamic>>();
    }
    return const [];
  }

  /// Generic PATCH helper against Supabase PostgREST.
  Future<List<Map<String, dynamic>>> updateRows(
    String table, {
    required String filterQuery,
    Map<String, dynamic> values = const {},
  }) async {
    _ensureConfigured();
    final decoded = await _requestRaw(
      'PATCH',
      '${SupabaseConfig.restBaseUrl}/$table?$filterQuery',
      body: values,
      extraHeaders: {'Prefer': 'return=representation'},
    );
    if (decoded is List) {
      return decoded.cast<Map<String, dynamic>>();
    }
    return const [];
  }

  /// Fetches published & available units joined with location & project metadata.
  Future<List<Map<String, dynamic>>> fetchPublishedUnits() async {
    try {
      return await selectRows(
        'units',
        query:
            'select=*,locations(governorate,city,district),projects(name,status),unit_images(image_url),payment_plans(*),price_predictions(*)&status=in.(published,available)&order=unit_id.desc&limit=1000',
      );
    } catch (_) {
      return await selectRows(
        'units',
        query:
            'select=*,locations(governorate,city,district)&status=in.(published,available)&order=unit_id.desc&limit=1000',
      );
    }
  }

  /// Generic DELETE helper against Supabase PostgREST.
  Future<void> deleteRows(
    String table, {
    required String filterQuery,
  }) async {
    _ensureConfigured();
    await _requestRaw(
      'DELETE',
      '${SupabaseConfig.restBaseUrl}/$table?$filterQuery',
    );
  }

  /// Ensures `public.users` row & `_currentUserId` exist whenever authenticated.
  Future<int?> _ensureCurrentUserId() async {
    if (_currentUserId != null) return _currentUserId;
    if (!isConfigured || !isSignedIn) return null;
    try {
      await syncProfileId();
      if (_currentUserId != null) return _currentUserId;

      final cleanEmail = (_currentEmail ?? AqariAppState.instance.currentUserEmail).trim();
      if (cleanEmail.isNotEmpty) {
        final byEmail = await selectRows(
          'users',
          query: 'email=eq.${Uri.encodeComponent(cleanEmail)}&select=*',
        );
        if (byEmail.isNotEmpty) {
          _currentUserId = (byEmail.first['user_id'] as num?)?.toInt();
          if (_currentUserId != null && _currentAuthUid != null) {
            try {
              await updateRows(
                'users',
                filterQuery: 'user_id=eq.$_currentUserId',
                values: {'auth_uid': _currentAuthUid},
              );
            } catch (_) {}
          }
          return _currentUserId;
        }
      }

      if (_currentAuthUid != null) {
        final nameFallback = AqariAppState.instance.currentUserName.trim().isNotEmpty
            ? AqariAppState.instance.currentUserName.trim()
            : (_fallbackNameFromEmail(cleanEmail) ?? 'AQARI Member');
        final inserted = await insertRow('users', {
          'auth_uid': _currentAuthUid,
          'full_name': nameFallback,
          if (cleanEmail.isNotEmpty) 'email': cleanEmail,
          'locked_role': AqariAppState.instance.lockedRole ?? 'buyer_owner',
          'preferred_locale': AqariAppState.instance.locale,
        });
        if (inserted.isNotEmpty) {
          _currentUserId = (inserted.first['user_id'] as num?)?.toInt();
        }
      }
    } catch (_) {}
    return _currentUserId;
  }

  /// Loads live catalog from Supabase and (when authenticated) user favorites,
  /// viewing requests, purchase requests & notifications into `AqariAppState`.
  Future<void> loadCatalogAndUserData() async {
    if (!isConfigured) return;
    if (isSignedIn) {
      await _ensureCurrentUserId();
    }

    int? sellerId = AqariAppState.instance.currentSellerId;
    if (isSignedIn && _currentUserId != null) {
      try {
        final sellerRows = await selectRows(
          'sellers',
          query: 'user_id=eq.$_currentUserId&select=seller_id',
        );
        if (sellerRows.isNotEmpty) {
          sellerId = (sellerRows.first['seller_id'] as num?)?.toInt();
          AqariAppState.instance.currentSellerId = sellerId;
        }
      } catch (_) {}
    }

    try {
      final rows = await fetchPublishedUnits();
      final byId = <int, AqariUnit>{
        for (final r in rows) AqariUnit.fromSupabaseJson(r).unitId: AqariUnit.fromSupabaseJson(r),
      };
      if (isSignedIn && sellerId != null) {
        try {
          final myRows = await selectRows(
            'units',
            query:
                'select=*,locations(governorate,city,district),projects(name,status),unit_images(image_url),payment_plans(*),price_predictions(*)&seller_id=eq.$sellerId&order=unit_id.desc',
          );
          for (final r in myRows) {
            final u = AqariUnit.fromSupabaseJson(r);
            byId[u.unitId] = u;
          }
        } catch (_) {}
      }
      final list = byId.values.toList();
      AqariAppState.instance.setUnitsFromDb(list);
      if (!allowOfflineWrites) {
        unawaited(AqariNotificationService.instance.processCatalogUpdates(list));
      }
    } catch (_) {}

    if (!isSignedIn || _currentUserId == null) return;

    try {
      final favRows = await selectRows(
        'favorites',
        query: 'user_id=eq.$_currentUserId&select=unit_id',
      );
      final ids = favRows
          .map((e) => (e['unit_id'] as num?)?.toInt())
          .whereType<int>()
          .toSet();
      AqariAppState.instance.setFavoritesFromDb(ids);
    } catch (_) {}

    try {
      final viewRows = await selectRows(
        'viewing_requests',
        query:
            'select=*,units(title,title_ar,unit_type,locations(city,district)),users(full_name)&order=viewing_id.desc',
      );
      AqariAppState.instance.setViewingRequestsFromDb(
        viewRows.map(AqariViewingRequest.fromSupabaseJson).toList(),
      );
    } catch (_) {
      try {
        final viewRows = await selectRows(
          'viewing_requests',
          query: 'select=*,units(title,title_ar)&order=viewing_id.desc',
        );
        AqariAppState.instance.setViewingRequestsFromDb(
          viewRows.map(AqariViewingRequest.fromSupabaseJson).toList(),
        );
      } catch (_) {}
    }

    try {
      final purRows = await selectRows(
        'purchase_requests',
        query:
            'select=*,units(title,title_ar),commissions(*),payments(*)&order=request_id.desc',
      );
      AqariAppState.instance.setPurchaseRequestsFromDb(
        purRows.map(AqariPurchaseRequest.fromSupabaseJson).toList(),
      );
    } catch (_) {}

    try {
      final notifRows = await selectRows(
        'notifications',
        query:
            'user_id=eq.$_currentUserId&select=*&order=notification_id.desc',
      );
      if (notifRows.isNotEmpty) {
        AqariAppState.instance.setNotificationsFromDb(
          notifRows.map(AqariNotificationItem.fromSupabaseJson).toList(),
        );
      }
    } catch (_) {}

    try {
      final invRows = await selectRows(
        'investments',
        query:
            'investor_user_id=eq.$_currentUserId&select=*,units(title,title_ar,unit_type,listed_price)&order=investment_id.desc',
      );
      AqariAppState.instance.setMyInvestmentsFromDb(invRows);
    } catch (_) {}
  }

  /// Toggles favorite status locally and persists to `public.favorites` if signed in.
  Future<bool> toggleFavoriteUnit(int unitId) async {
    final state = AqariAppState.instance;
    final wasFav = state.isFavorite(unitId);
    state.toggleFavoriteLocal(unitId);
    if (isConfigured && isSignedIn && _currentUserId != null) {
      try {
        if (wasFav) {
          await deleteRows(
            'favorites',
            filterQuery: 'user_id=eq.$_currentUserId&unit_id=eq.$unitId',
          );
        } else {
          await insertRow('favorites', {
            'user_id': _currentUserId,
            'unit_id': unitId,
          });
        }
      } catch (_) {}
    }
    return !wasFav;
  }

  /// Fetches active booked `(preferred_date, preferred_slot)` pairs for a property
  /// from Supabase `viewing_booked_slots` so no two buyers can book the same viewing slot.
  Future<void> fetchBookedViewingSlots(int unitId) async {
    if (!isConfigured) return;
    final keys = <String>{};
    try {
      final rows = await selectRows(
        'viewing_booked_slots',
        query: 'unit_id=eq.$unitId&select=preferred_date,preferred_slot',
      );
      for (final row in rows) {
        final d = row['preferred_date']?.toString() ?? '';
        final s = row['preferred_slot']?.toString() ?? '';
        if (d.isNotEmpty && s.isNotEmpty) {
          keys.add(AqariAppState.viewingSlotKey(d, s));
        }
      }
      AqariAppState.instance.setRemoteBookedSlots(unitId, keys);
      return;
    } catch (_) {}

    // Fallback query on own viewing_requests if summary table is unavailable
    try {
      final rows = await selectRows(
        'viewing_requests',
        query:
            'unit_id=eq.$unitId&status=not.in.(declined,cancelled,rejected)&select=preferred_date,preferred_slot',
      );
      for (final row in rows) {
        final d = row['preferred_date']?.toString() ?? '';
        final s = row['preferred_slot']?.toString() ?? '';
        if (d.isNotEmpty && s.isNotEmpty) {
          keys.add(AqariAppState.viewingSlotKey(d, s));
        }
      }
      AqariAppState.instance.setRemoteBookedSlots(unitId, keys);
    } catch (_) {}
  }

  /// Creates a viewing request / property inquiry and syncs with Supabase `viewing_requests`.
  Future<AqariViewingRequest> submitViewingRequest({
    required AqariUnit unit,
    required String preferredDate,
    required String preferredSlot,
    String? requesterPhone,
    String notes = '',
  }) async {
    final state = AqariAppState.instance;
    final canonicalSlot = AqariAppState.normalizeViewingSlot(preferredSlot);
    final cleanPhone = requesterPhone?.trim() ?? state.currentUserPhone.trim();
    if (cleanPhone.isNotEmpty) {
      state.setUserProfile(phone: cleanPhone);
    }
    final roleTag = state.isInvestor ? '[Investor Viewing] ' : '';
    final taggedNotes = notes.trim().isNotEmpty
        ? (notes.contains('[Investor Viewing]') ? notes.trim() : '$roleTag${notes.trim()}')
        : roleTag.trim();
    final effectiveNotes = (cleanPhone.isNotEmpty && !taggedNotes.contains(cleanPhone))
        ? (taggedNotes.isNotEmpty ? '$taggedNotes | Phone: $cleanPhone' : 'Phone: $cleanPhone')
        : taggedNotes;

    if (isConfigured) {
      await fetchBookedViewingSlots(unit.unitId);
    }
    if (state.isViewingSlotBooked(unit.unitId, preferredDate, canonicalSlot)) {
      throw const AqariSupabaseException(
        'This viewing date and time slot is already booked. Please select another available slot.',
        409,
      );
    }

    int viewingId = DateTime.now().millisecondsSinceEpoch % 100000;
    if (isConfigured && isSignedIn) {
      await _ensureCurrentUserId();
      if (_currentUserId != null) {
        if (cleanPhone.isNotEmpty) {
          await saveUserPhone(cleanPhone, replaceExisting: true);
        }
        try {
          final inserted = await insertRow('viewing_requests', {
            'unit_id': unit.unitId,
            'requester_id': _currentUserId,
            'preferred_date': preferredDate,
            'preferred_slot': canonicalSlot,
            'notes': effectiveNotes,
            'status': 'pending',
          });
          if (inserted.isNotEmpty) {
            viewingId = (inserted.first['viewing_id'] as num?)?.toInt() ?? viewingId;
          }
          await _createNotificationInDb(
            title: 'Viewing Request Sent',
            titleAr: 'تم إرسال طلب المعاينة',
            body: 'Requested $preferredDate at $canonicalSlot for ${unit.title}.',
            bodyAr: 'تم طلب معاينة يوم $preferredDate الساعة $canonicalSlot لـ ${unit.titleAr}.',
            category: 'viewing',
          );
        } catch (e) {
          final msg = e.toString().toLowerCase();
          if ((e is AqariSupabaseException && e.statusCode == 409) ||
              msg.contains('duplicate') ||
              msg.contains('unique') ||
              msg.contains('uq_viewing_requests_active_slot')) {
            await fetchBookedViewingSlots(unit.unitId);
            throw const AqariSupabaseException(
              'This viewing date and time slot was just booked by another buyer. Please choose another available slot.',
              409,
            );
          }
          rethrow;
        }
      }
    }
    final req = AqariViewingRequest(
      viewingId: viewingId,
      unitId: unit.unitId,
      unitTitle: unit.title,
      unitTitleAr: unit.titleAr,
      locationLabel: unit.locationLabel,
      requesterName: state.currentUserName,
      preferredDate: preferredDate,
      preferredSlot: canonicalSlot,
      notes: effectiveNotes,
      status: 'pending',
    );
    state.addViewingRequestLocal(req);
    state.addNotificationLocal(
      AqariNotificationItem(
        notificationId: viewingId + 1000,
        title: 'Viewing Request Sent',
        titleAr: 'تم إرسال طلب المعاينة',
        body: 'Requested $preferredDate at $canonicalSlot for ${unit.title}.',
        bodyAr: 'تم طلب معاينة يوم $preferredDate الساعة $canonicalSlot لـ ${unit.titleAr}.',
        category: 'viewing',
        isRead: false,
      ),
    );
    return req;
  }

  /// Submits an investment request from the Investor flow into Supabase `investments`
  /// so it appears immediately in the Admin Web (`طلبات الاستثمار`) and syncs back.
  Future<Map<String, dynamic>> submitInvestmentRequest({
    required AqariUnit unit,
    required double amountEgp,
    String notes = '',
  }) async {
    final state = AqariAppState.instance;
    final fallbackRealId = state.publishedUnits
        .where((u) => u.unitId > 0 && u.unitId < 9000)
        .map((u) => u.unitId)
        .firstOrNull;
    final targetUnitId = (unit.unitId > 0 && unit.unitId < 9000)
        ? unit.unitId
        : (fallbackRealId ?? 1);
    var row = <String, dynamic>{
      'investment_id': DateTime.now().millisecondsSinceEpoch % 100000,
      'investor_user_id': _currentUserId ?? state.currentDbUserId ?? 1,
      'unit_id': targetUnitId,
      'amount_invested': amountEgp,
      'current_valuation': amountEgp * 1.12,
      'profit_amount': 0,
      'status': 'pending',
      'units': {
        'title': unit.title,
        'title_ar': unit.titleAr,
        'unit_type': unit.unitType,
        'listed_price': unit.listedPrice,
      },
    };

    if (isConfigured && isSignedIn) {
      await _ensureCurrentUserId();
      if (_currentUserId != null) {
        final inserted = await insertRow('investments', {
          'investor_user_id': _currentUserId,
          'unit_id': targetUnitId,
          'amount_invested': amountEgp,
          'current_valuation': amountEgp * 1.12,
          'profit_amount': 0,
          'status': 'pending',
        });
        if (inserted.isNotEmpty) {
          row = {
            ...inserted.first,
            'units': row['units'],
          };
        }
        await _createNotificationInDb(
          title: 'Investment Request Submitted',
          titleAr: 'تم إرسال طلب الاستثمار',
          body: 'Submitted ${amountEgp.round()} EGP investment request for ${unit.title}.',
          bodyAr: 'تم تقديم طلب استثمار بمبلغ ${amountEgp.round()} ج.م لعقار ${unit.titleAr}.',
          category: 'investment',
        );
      }
    }

    state.addMyInvestmentLocal(row);
    state.addNotificationLocal(
      AqariNotificationItem(
        notificationId: DateTime.now().millisecondsSinceEpoch % 100000,
        title: 'Investment Request Sent',
        titleAr: 'تم إرسال طلب الاستثمار',
        body: 'Your investment request for ${unit.title} is awaiting Admin review.',
        bodyAr: 'طلب الاستثمار الخاص بك لعقار ${unit.titleAr} بانتظار مراجعة الأدمن.',
        category: 'investment',
        isRead: false,
      ),
    );
    return row;
  }

  /// Sends investor escrow funds after Admin marked the viewing as `contracted`.
  Future<void> submitInvestorEscrowTransfer({
    required int viewingId,
    required AqariUnit unit,
    required double amountEgp,
  }) async {
    final state = AqariAppState.instance;
    if (isConfigured && isSignedIn) {
      await updateRows(
        'viewing_requests',
        filterQuery: 'viewing_id=eq.$viewingId',
        values: {'status': 'payment_submitted'},
      );
      await submitInvestmentRequest(
        unit: unit,
        amountEgp: amountEgp,
        notes: 'Escrow transfer for Viewing #$viewingId',
      );
    } else {
      await submitInvestmentRequest(
        unit: unit,
        amountEgp: amountEgp,
        notes: 'Escrow transfer for Viewing #$viewingId',
      );
    }
    state.updateViewingStatusLocal(viewingId, 'payment_submitted');
  }

  /// Updates a viewing request status (`approved`, `rescheduled`, `declined`).
  Future<void> updateViewingStatus(int viewingId, String status) async {
    AqariAppState.instance.updateViewingStatusLocal(viewingId, status);
    if (isConfigured && isSignedIn) {
      try {
        await updateRows(
          'viewing_requests',
          filterQuery: 'viewing_id=eq.$viewingId',
          values: {'status': status},
        );
      } catch (_) {}
    }
  }

  /// Ensures a seller row exists for the signed-in owner and returns `seller_id`.
  Future<int> ensureSellerRecord({
    String sellerType = 'owner',
    String? iban,
  }) async {
    final state = AqariAppState.instance;
    if (state.currentSellerId != null) return state.currentSellerId!;
    if (isConfigured && isSignedIn) {
      await _ensureCurrentUserId();
      if (_currentUserId == null) {
        throw AqariSupabaseException(
          tr(
            'Your database profile was not linked yet. Please sign in again.',
            'لم يتم ربط حسابك بقاعدة البيانات بعد. يرجى تسجيل الدخول مرة أخرى.',
          ),
          401,
        );
      }
      final existing = await selectRows(
        'sellers',
        query: 'user_id=eq.$_currentUserId&select=seller_id',
      );
      if (existing.isNotEmpty) {
        final id = (existing.first['seller_id'] as num?)?.toInt();
        if (id != null) {
          state.currentSellerId = id;
          return id;
        }
      }
      final created = await insertRow('sellers', {
        'user_id': _currentUserId,
        'seller_type': sellerType,
        'display_name': state.displayName,
        if (iban != null && iban.trim().isNotEmpty) 'iban': iban.trim(),
      });
      if (created.isNotEmpty) {
        final id = (created.first['seller_id'] as num?)?.toInt();
        if (id != null) {
          state.currentSellerId = id;
          return id;
        }
      }
      throw AqariSupabaseException(
        tr(
          'Unable to create seller profile in Supabase.',
          'تعذر إنشاء ملف البائع في قاعدة البيانات.',
        ),
        403,
      );
    }
    return 4;
  }

  Future<int> _resolveLocationId(OwnerListingDraft draft) async {
    try {
      final rows = await selectRows(
        'locations',
        query: 'select=location_id,governorate,city,district',
      );
      final targetCity = draft.city.trim().toLowerCase();
      final targetGov = draft.governorate.trim().toLowerCase();
      for (final r in rows) {
        final c = (r['city'] ?? '').toString().trim().toLowerCase();
        if (c.isNotEmpty && c == targetCity) {
          final id = (r['location_id'] as num?)?.toInt();
          if (id != null) return id;
        }
      }
      for (final r in rows) {
        final g = (r['governorate'] ?? '').toString().trim().toLowerCase();
        if (g.isNotEmpty && g == targetGov) {
          final id = (r['location_id'] as num?)?.toInt();
          if (id != null) return id;
        }
      }
      try {
        final created = await insertRow('locations', {
          'governorate': draft.governorate,
          'city': draft.city,
          'district': draft.district,
        });
        if (created.isNotEmpty) {
          final id = (created.first['location_id'] as num?)?.toInt();
          if (id != null) return id;
        }
      } catch (_) {}
      if (rows.isNotEmpty) {
        final id = (rows.first['location_id'] as num?)?.toInt();
        if (id != null) return id;
      }
    } catch (_) {}
    return draft.locationId;
  }

  Future<String> _persistUnitPhotoUrl({
    required int unitId,
    required int index,
    required String rawUrl,
    Uint8List? bytes,
    required String unitType,
    required String title,
  }) async {
    final trimmed = rawUrl.trim();
    if ((trimmed.startsWith('http://') ||
            trimmed.startsWith('https://') ||
            trimmed.startsWith('assets/')) &&
        trimmed.length <= 500) {
      return trimmed;
    }

    Uint8List? uploadBytes = bytes;
    if (uploadBytes == null && trimmed.startsWith('data:image/')) {
      uploadBytes = AqariPropertyImage.tryDecodeDataUri(trimmed);
    }

    if (uploadBytes != null &&
        uploadBytes.isNotEmpty &&
        isConfigured &&
        isSignedIn) {
      final path = 'unit_${unitId}_${DateTime.now().millisecondsSinceEpoch}_$index.jpg';
      for (final bucket in const ['property-images', 'unit-images', 'public', 'avatars']) {
        try {
          final res = await http
              .post(
                Uri.parse('${SupabaseConfig.supabaseUrl}/storage/v1/object/$bucket/$path'),
                headers: {
                  'apikey': SupabaseConfig.supabaseAnonKey,
                  'Authorization':
                      'Bearer ${_accessToken ?? SupabaseConfig.supabaseAnonKey}',
                  'Content-Type': 'image/jpeg',
                  'x-upsert': 'true',
                },
                body: uploadBytes,
              )
              .timeout(const Duration(seconds: 12));
          if (res.statusCode >= 200 && res.statusCode < 300) {
            return '${SupabaseConfig.supabaseUrl}/storage/v1/object/public/$bucket/$path';
          }
        } catch (_) {}
      }
      // Return compact base64 data URI when Storage buckets are not created yet;
      // caller falls back to specMatchedAsset only if DB column rejects TEXT length.
      return 'data:image/jpeg;base64,${base64Encode(uploadBytes)}';
    }

    if (trimmed.startsWith('data:image/')) {
      return trimmed;
    }

    return AqariPropertyImage.specMatchedAsset(
      unitId: unitId + index,
      unitType: unitType,
      title: title,
    );
  }

  /// Publishes or saves draft owner property listing (`units`, `unit_images`, `payment_plans`).
  Future<AqariUnit> saveOwnerUnitListing(
    OwnerListingDraft draft, {
    String status = 'pending',
  }) async {
    final state = AqariAppState.instance;
    int sellerId = state.currentSellerId ?? 4;
    int unitId = draft.editingUnitId ??
        (state.allUnits.isEmpty
            ? 100
            : state.allUnits.map((u) => u.unitId).reduce((a, b) => a > b ? a : b) + 1);

    final locFallback = draft.district.trim().isNotEmpty
        ? draft.district.trim()
        : (draft.city.trim().isNotEmpty ? draft.city.trim() : draft.governorate.trim());
    final title = draft.title.trim().isNotEmpty
        ? draft.title.trim()
        : '${draft.unitType} in $locFallback';
    final titleAr = draft.titleAr.trim().isNotEmpty
        ? draft.titleAr.trim()
        : '${AqariUnit.unitTypeAr(draft.unitType)} في ${AqariUnit.translateLocationAr(locFallback)}';

    final resolvedFallbackAsset = AqariPropertyImage.specMatchedAsset(
      unitId: unitId,
      unitType: draft.unitType,
      title: title,
    );
    final orderedPhotos = <PickedPropertyPhoto>[
      if (draft.pickedPhotos.isNotEmpty) ...[
        draft.pickedPhotos[
            draft.coverPhotoIndex < draft.pickedPhotos.length
                ? draft.coverPhotoIndex
                : 0],
        for (var i = 0; i < draft.pickedPhotos.length; i++)
          if (i != draft.coverPhotoIndex) draft.pickedPhotos[i],
      ],
    ];
    final localUrls = <String>[
      if (orderedPhotos.isNotEmpty)
        ...orderedPhotos.map((p) => p.url ?? '').where((u) => u.isNotEmpty)
      else if (draft.imageUrls.isNotEmpty)
        ...draft.imageUrls
      else
        resolvedFallbackAsset,
    ];
    final persistedDbUrls = <String>[];

    if (isConfigured && !allowOfflineWrites) {
      if (!isSignedIn) {
        throw AqariSupabaseException(
          tr(
            'Please sign in with your account first so the property is saved in Supabase and reaches Admin review.',
            'يرجى تسجيل الدخول بحسابك أولاً ليتم حفظ العقار في قاعدة البيانات وظهوره في مراجعة الأدمن.',
          ),
          401,
        );
      }
      await _ensureCurrentUserId();
      if (_currentUserId == null) {
        throw AqariSupabaseException(
          tr(
            'Could not verify your account record in Supabase. Please sign out and sign in again.',
            'تعذر التحقق من سجل حسابك في قاعدة البيانات. يرجى تسجيل الخروج والدخول مرة أخرى.',
          ),
          401,
        );
      }
    }

    if (isConfigured && !allowOfflineWrites && isSignedIn && _currentUserId != null) {
      final dbSellerId = await ensureSellerRecord();
      sellerId = dbSellerId;
      final resolvedLocId = await _resolveLocationId(draft);
      final payload = {
        'location_id': resolvedLocId,
        'seller_id': dbSellerId,
        'title': title,
        'title_ar': titleAr,
        'unit_type': draft.unitType,
        'purpose': draft.purpose,
        'area_sqm': draft.areaSqm,
        'bedrooms': draft.bedrooms,
        'bathrooms': draft.bathrooms,
        'finishing': draft.finishing,
        'handover_label': draft.handoverLabel,
        'listed_price': draft.listedPrice,
        'status': status,
      };
      if (draft.editingUnitId != null) {
        final updated = await updateRows(
          'units',
          filterQuery: 'unit_id=eq.${draft.editingUnitId}',
          values: payload,
        );
        if (updated.isEmpty) {
          throw AqariSupabaseException(
            tr(
              'Property update was rejected by Supabase permissions. Make sure you own this listing.',
              'تم رفض تعديل العقار من صلاحيات قاعدة البيانات. تأكد أن العقار مسجل بحسابك.',
            ),
            403,
          );
        }
        unitId = (updated.first['unit_id'] as num?)?.toInt() ??
            draft.editingUnitId!;
      } else {
        final inserted = await insertRow('units', payload);
        if (inserted.isEmpty || inserted.first['unit_id'] == null) {
          throw AqariSupabaseException(
            tr(
              'Supabase did not return a saved listing record. Check account permissions.',
              'لم يتم تأكيد حفظ العقار في قاعدة البيانات. تحقق من صلاحيات الحساب.',
            ),
            403,
          );
        }
        unitId = (inserted.first['unit_id'] as num).toInt();
      }

      if (draft.editingUnitId != null) {
        try {
          await deleteRows('unit_images', filterQuery: 'unit_id=eq.$unitId');
        } catch (_) {}
      }

      final photoCount = orderedPhotos.isNotEmpty
          ? orderedPhotos.length
          : localUrls.length;
      for (var i = 0; i < photoCount && i < 12; i++) {
        final p = orderedPhotos.isNotEmpty ? orderedPhotos[i] : null;
        final rawUrl = p?.url ?? localUrls[i];
        var persistedUrl = await _persistUnitPhotoUrl(
          unitId: unitId,
          index: i,
          rawUrl: rawUrl,
          bytes: p?.bytes,
          unitType: draft.unitType,
          title: title,
        );
        try {
          await insertRow('unit_images', {
            'unit_id': unitId,
            'image_url': persistedUrl,
          });
          persistedDbUrls.add(persistedUrl);
        } catch (_) {
          // If unit_images.image_url is still VARCHAR(500) before SQL migration,
          // insert spec-matched asset path so the row never fails silently.
          final fallbackAsset = AqariPropertyImage.specMatchedAsset(
            unitId: unitId + i,
            unitType: draft.unitType,
            title: title,
          );
          try {
            await insertRow('unit_images', {
              'unit_id': unitId,
              'image_url': fallbackAsset,
            });
          } catch (_) {}
          persistedDbUrls.add(fallbackAsset);
        }
      }

      try {
        final dpVal = draft.paymentMode == 0 ? draft.listedPrice : draft.downPayment;
        final moVal = draft.paymentMode == 0 ? 0 : draft.monthlyInstallment;
        final durVal = draft.paymentMode == 0
            ? 1
            : (draft.durationMonths > 0 ? draft.durationMonths : 1);
        final updatedPlans = draft.editingUnitId != null
            ? await updateRows(
                'payment_plans',
                filterQuery: 'unit_id=eq.$unitId&plan_no=eq.1',
                values: {
                  'down_payment': dpVal,
                  'monthly_installment': moVal,
                  'duration_months': durVal,
                },
              )
            : const <Map<String, dynamic>>[];
        if (updatedPlans.isEmpty) {
          await insertRow('payment_plans', {
            'unit_id': unitId,
            'plan_no': 1,
            'down_payment': dpVal,
            'monthly_installment': moVal,
            'duration_months': durVal,
          });
        }
      } catch (_) {}
    }

    final finalGallery =
        persistedDbUrls.any((u) => u.startsWith('http') || u.startsWith('data:image/'))
            ? persistedDbUrls
            : localUrls;

    final savedUnit = AqariUnit(
      unitId: unitId,
      sellerId: sellerId,
      locationId: draft.locationId,
      title: title,
      titleAr: titleAr,
      unitType: draft.unitType,
      purpose: draft.purpose,
      areaSqm: draft.areaSqm,
      bedrooms: draft.bedrooms,
      bathrooms: draft.bathrooms,
      finishing: draft.finishing,
      handoverLabel: draft.handoverLabel,
      listedPrice: draft.listedPrice,
      status: status,
      governorate: draft.governorate,
      city: draft.city,
      district: draft.district,
      developerName: state.currentUserName,
      projectName: draft.sellerCapacity,
      imageUrl: finalGallery.first,
      galleryUrls: finalGallery,
      downPayment: draft.paymentMode == 0 ? draft.listedPrice : draft.downPayment,
      monthlyInstallment:
          draft.paymentMode == 0 ? 0 : draft.monthlyInstallment,
      durationMonths: draft.paymentMode == 0 ? 1 : draft.durationMonths,
      sellerType: 'owner',
      createdAt: DateTime.now(),
    );
    state.myCreatedUnitIds.add(savedUnit.unitId);
    state.upsertUnit(savedUnit);
    return savedUnit;
  }

  /// Updates an owner listing's status (`pending` / `published` / `draft` / `reserved`) in Supabase.
  Future<void> updateOwnerUnitStatus(int unitId, String status) async {
    if (isConfigured && !allowOfflineWrites) {
      if (!isSignedIn) {
        throw AqariSupabaseException(
          tr(
            'Please sign in first to update your property in the database.',
            'يرجى تسجيل الدخول أولاً لتحديث حالة العقار في قاعدة البيانات.',
          ),
          401,
        );
      }
      await _ensureCurrentUserId();
      final updated = await updateRows(
        'units',
        filterQuery: 'unit_id=eq.$unitId',
        values: {'status': status},
      );
      if (updated.isEmpty) {
        throw AqariSupabaseException(
          tr(
            'Unable to update listing #$unitId in Supabase (verify ownership).',
            'تعذر تحديث الإعلان رقم #$unitId في قاعدة البيانات.',
          ),
          403,
        );
      }
    }
    final idx = AqariAppState.instance.allUnits.indexWhere((u) => u.unitId == unitId);
    if (idx >= 0) {
      AqariAppState.instance.upsertUnit(
        AqariAppState.instance.allUnits[idx].copyWith(status: status),
      );
    }
  }

  /// Updates editable property details (`title`, `area_sqm`, `bedrooms`, `bathrooms`,
  /// `listed_price`, `finishing`, `status`) directly in Supabase `public.units`.
  Future<AqariUnit> updateOwnerUnitDetails({
    required AqariUnit unit,
    required double areaSqm,
    required int bedrooms,
    required int bathrooms,
    required double listedPrice,
    required String finishing,
    required String title,
    String? titleAr,
    required String status,
  }) async {
    final cleanTitle = title.trim().isNotEmpty ? title.trim() : unit.title;
    final cleanTitleAr = (titleAr != null && titleAr.trim().isNotEmpty)
        ? titleAr.trim()
        : (unit.titleAr.isNotEmpty ? unit.titleAr : cleanTitle);
    if (isConfigured && !allowOfflineWrites) {
      if (!isSignedIn) {
        throw AqariSupabaseException(
          tr(
            'Please sign in first so property modifications are saved to Supabase.',
            'يرجى تسجيل الدخول أولاً ليتم حفظ تعديلات العقار في قاعدة البيانات.',
          ),
          401,
        );
      }
      await _ensureCurrentUserId();
      final updated = await updateRows(
        'units',
        filterQuery: 'unit_id=eq.${unit.unitId}',
        values: {
          'title': cleanTitle,
          'title_ar': cleanTitleAr,
          'area_sqm': areaSqm,
          'bedrooms': bedrooms,
          'bathrooms': bathrooms,
          'listed_price': listedPrice,
          'finishing': finishing,
          'status': status,
        },
      );
      if (updated.isEmpty) {
        throw AqariSupabaseException(
          tr(
            'Property changes were not saved in Supabase (permission check failed for unit #${unit.unitId}).',
            'لم يتم حفظ التعديلات في قاعدة البيانات (تحقق من ملكية العقار #${unit.unitId}).',
          ),
          403,
        );
      }
    }
    final nextUnit = unit.copyWith(
      title: cleanTitle,
      titleAr: cleanTitleAr,
      areaSqm: areaSqm,
      bedrooms: bedrooms,
      bathrooms: bathrooms,
      listedPrice: listedPrice,
      finishing: finishing,
      status: status,
    );
    AqariAppState.instance.upsertUnit(nextUnit);
    return nextUnit;
  }

  Future<void> deleteOwnerUnit(int unitId) async {
    AqariAppState.instance.removeUnitLocal(unitId);
    if (isConfigured && isSignedIn) {
      try {
        await deleteRows('units', filterQuery: 'unit_id=eq.$unitId');
      } catch (_) {}
    }
  }

  /// Submits a Purchase Request + Commission split + initial pending Payment row.
  Future<AqariPurchaseRequest> createPurchaseRequest({
    required AqariUnit unit,
    String sellerCapacity = 'Direct Owner',
    double buyerRate = 2.0,
    double sellerRate = 2.5,
  }) async {
    final state = AqariAppState.instance;
    int reqId = DateTime.now().millisecondsSinceEpoch % 100000;
    final buyerComm = unit.listedPrice * (buyerRate / 100.0);
    final sellerComm = unit.listedPrice * (sellerRate / 100.0);
    final buyerTotal = unit.listedPrice + buyerComm;
    final sellerNet = unit.listedPrice - sellerComm;

    if (isConfigured && isSignedIn) {
      await _ensureCurrentUserId();
    }
    if (isConfigured && isSignedIn && _currentUserId != null) {
      try {
        final inserted = await insertRow('purchase_requests', {
          'unit_id': unit.unitId,
          'seller_id': unit.sellerId,
          'buyer_id': _currentUserId,
          'seller_capacity': sellerCapacity,
          'listed_price': unit.listedPrice,
          'status': 'initiated',
        });
        if (inserted.isNotEmpty) {
          reqId = (inserted.first['request_id'] as num?)?.toInt() ?? reqId;
        }
        await insertRow('commissions', {
          'request_id': reqId,
          'buyer_rate': buyerRate,
          'buyer_amount': buyerComm,
          'seller_rate': sellerRate,
          'seller_amount': sellerComm,
          'buyer_total': buyerTotal,
          'seller_net': sellerNet,
        });
        await insertRow('payments', {
          'request_id': reqId,
          'expected_amount': buyerTotal,
          'status': 'awaiting_transfer',
        });
      } catch (_) {}
    }

    final req = AqariPurchaseRequest(
      requestId: reqId,
      unitId: unit.unitId,
      sellerId: unit.sellerId,
      unitTitle: unit.title,
      unitTitleAr: unit.titleAr,
      sellerCapacity: sellerCapacity,
      listedPrice: unit.listedPrice,
      buyerRate: buyerRate,
      sellerRate: sellerRate,
      status: 'initiated',
      createdAt: DateTime.now().toIso8601String().split('T').first,
    );
    state.addPurchaseRequestLocal(req);
    return req;
  }

  /// Submits bank transfer reference (`payments` & `purchase_requests`).
  Future<void> submitBankTransfer({
    required int requestId,
    required double expectedAmount,
    required String transferRef,
  }) async {
    AqariAppState.instance.updatePurchasePaymentLocal(
      requestId: requestId,
      status: 'payment_submitted',
      transferRef: transferRef,
    );
    if (isConfigured && isSignedIn) {
      try {
        await updateRows(
          'purchase_requests',
          filterQuery: 'request_id=eq.$requestId',
          values: {'status': 'payment_submitted'},
        );
        final existingPayments = await selectRows(
          'payments',
          query: 'request_id=eq.$requestId&select=payment_id',
        );
        if (existingPayments.isNotEmpty) {
          await updateRows(
            'payments',
            filterQuery: 'request_id=eq.$requestId',
            values: {
              'transfer_ref': transferRef,
              'received_amount': expectedAmount,
              'status': 'submitted_verification',
            },
          );
        } else {
          await insertRow('payments', {
            'request_id': requestId,
            'expected_amount': expectedAmount,
            'received_amount': expectedAmount,
            'status': 'submitted_verification',
            'transfer_ref': transferRef,
          });
        }
      } catch (_) {}
    }
  }

  /// Marks notification as read in `public.notifications` and `AqariAppState`.
  Future<void> markNotificationRead(int notificationId) async {
    AqariAppState.instance.markNotificationReadLocal(notificationId);
    if (isConfigured && isSignedIn) {
      try {
        await updateRows(
          'notifications',
          filterQuery: 'notification_id=eq.$notificationId',
          values: {'is_read': true},
        );
      } catch (_) {}
    }
  }

  /// Updates user's full name, phone, avatar & profile metadata in `public.users`,
  /// `user_phones`, Storage, and Supabase Auth `user_metadata`.
  Future<void> updateUserProfile({
    required String fullName,
    String? phone,
    String? city,
    String? gender,
    String? dob,
    Uint8List? avatarBytes,
    bool photoRemoved = false,
  }) async {
    String? uploadedAvatarUrl;
    if (!photoRemoved &&
        avatarBytes != null &&
        avatarBytes.isNotEmpty &&
        isConfigured &&
        isSignedIn) {
      final path =
          'avatar_${_currentUserId ?? _currentAuthUid ?? 'u'}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      for (final bucket in const ['avatars', 'property-images', 'public']) {
        try {
          final res = await http
              .post(
                Uri.parse('${SupabaseConfig.supabaseUrl}/storage/v1/object/$bucket/$path'),
                headers: {
                  'apikey': SupabaseConfig.supabaseAnonKey,
                  'Authorization':
                      'Bearer ${_accessToken ?? SupabaseConfig.supabaseAnonKey}',
                  'Content-Type': 'image/jpeg',
                  'x-upsert': 'true',
                },
                body: avatarBytes,
              )
              .timeout(const Duration(seconds: 12));
          if (res.statusCode >= 200 && res.statusCode < 300) {
            uploadedAvatarUrl =
                '${SupabaseConfig.supabaseUrl}/storage/v1/object/public/$bucket/$path';
            break;
          }
        } catch (_) {}
      }
    }

    AqariAppState.instance.setUserProfile(
      fullName: fullName,
      phone: phone,
      city: city,
      gender: gender,
      dob: dob,
      avatarUrl: uploadedAvatarUrl,
      photoRemoved: photoRemoved,
    );

    if (isConfigured && isSignedIn && _currentAuthUid != null) {
      try {
        await updateRows(
          'users',
          filterQuery: 'auth_uid=eq.$_currentAuthUid',
          values: {'full_name': fullName.trim()},
        );
      } catch (_) {}
      // Optional columns (if AQARI_Storage_And_Fixes.sql has been applied)
      try {
        final extPatch = <String, dynamic>{
          if (city != null) 'city': city,
          if (gender != null) 'gender': gender,
          if (dob != null) 'date_of_birth': dob,
          if (photoRemoved) 'avatar_url': null else if (uploadedAvatarUrl != null) 'avatar_url': uploadedAvatarUrl,
        };
        if (extPatch.isNotEmpty) {
          await updateRows(
            'users',
            filterQuery: 'auth_uid=eq.$_currentAuthUid',
            values: extPatch,
          );
        }
      } catch (_) {}
      if (phone != null && phone.trim().isNotEmpty) {
        await saveUserPhone(phone.trim(), replaceExisting: true);
      }
      // Persist extended profile into Supabase Auth user_metadata as universal sync fallback.
      try {
        await _request(
          'PUT',
          '${SupabaseConfig.authBaseUrl}/user',
          body: {
            'data': {
              'full_name': fullName.trim(),
              if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
              if (city != null) 'city': city,
              if (gender != null) 'gender': gender,
              if (dob != null) 'dob': dob,
              'photo_removed': photoRemoved,
              if (photoRemoved)
                'avatar_url': ''
              else if (uploadedAvatarUrl != null)
                'avatar_url': uploadedAvatarUrl,
            },
          },
        );
      } catch (_) {}
      await _persistAuthTokens();
    }
  }

  Future<void> _createNotificationInDb({
    required String title,
    required String titleAr,
    required String body,
    required String bodyAr,
    String category = 'general',
  }) async {
    if (!isConfigured || !isSignedIn || _currentUserId == null) return;
    try {
      await insertRow('notifications', {
        'user_id': _currentUserId,
        'title': title,
        'title_ar': titleAr,
        'body': body,
        'body_ar': bodyAr,
        'category': category,
      });
    } catch (_) {}
  }

  void _captureAuthSession(
    Map<String, dynamic> res, {
    required String fallbackEmail,
  }) {
    final token = res['access_token'];
    if (token is String && token.isNotEmpty) {
      _accessToken = token;
    }
    final refresh = res['refresh_token'];
    if (refresh is String && refresh.isNotEmpty) {
      _refreshToken = refresh;
    }
    final user = res['user'];
    if (user is Map<String, dynamic>) {
      _currentAuthUid = user['id']?.toString();
      _currentEmail = user['email']?.toString() ?? fallbackEmail;
    }
  }

  void _ensureConfigured() {
    if (!isConfigured) {
      throw const AqariSupabaseException(
        'Supabase is not configured yet.',
      );
    }
  }

  /// Searches the bilingual dataset table (`public.real_estate_search_properties`)
  /// using the Supabase `search_aqari_properties` RPC when uploaded, safely
  /// falling back to `AqariAppState.instance.filterUnits` if unavailable.
  Future<List<AqariUnit>> searchDatasetCatalog(
    String rawQuery, {
    int limit = 40,
  }) async {
    final parsed = AqariAppState.parseNaturalSearchQuery(rawQuery);
    if (!isConfigured) {
      return AqariAppState.instance.filterUnits(queryOverride: rawQuery);
    }
    try {
      final raw = await _requestRaw(
        'POST',
        '${SupabaseConfig.restBaseUrl}/rpc/search_aqari_properties',
        body: {
          'q_text': parsed.residualTokens.join(' '),
          'p_type': parsed.unitType,
          'p_gov': null,
          'p_district': parsed.locationQuery,
          'p_plan': parsed.planMode,
          'p_max_price': parsed.maxPriceMillions != null
              ? parsed.maxPriceMillions! * 1000000
              : null,
          'p_min_price': parsed.minPriceMillions != null
              ? parsed.minPriceMillions! * 1000000
              : null,
          'p_min_beds': parsed.exactBedrooms,
          'p_limit': limit,
        },
      );
      if (raw is List && raw.isNotEmpty) {
        return raw.whereType<Map<String, dynamic>>().map((r) {
          final pid = (r['property_id'] as num?)?.toInt() ?? 0;
          final type = (r['type'] ?? 'Apartment').toString();
          final typeAr = (r['type_ar'] ?? type).toString();
          final district = (r['city_district'] ?? '').toString();
          final districtAr = (r['city_district_ar'] ?? district).toString();
          final gov = (r['governorate'] ?? 'Cairo').toString();
          final compound = (r['compound'] ?? 'No Compound').toString();
          final compoundAr = (r['compound_ar'] ?? compound).toString();
          final plan = (r['plan_type'] ?? 'Ready').toString();
          final planAr = (r['plan_type_ar'] ?? plan).toString();
          final price = (r['price_egp'] as num?)?.toDouble() ?? 0;
          final area = (r['area_sqm'] as num?)?.toDouble() ?? 0;
          final beds = (r['beds'] as num?)?.toInt() ?? 0;
          final baths = (r['baths'] as num?)?.toInt() ?? 1;
          final dp = (r['down_payment_egp'] as num?)?.toDouble() ?? 0;
          final locPart = compound != 'No Compound' ? compound : district;
          final locPartAr = compound != 'No Compound' ? compoundAr : districtAr;
          final title = '$type in $locPart';
          final titleAr = '$typeAr في $locPartAr';
          final asset = AqariPropertyImage.specMatchedAsset(
            unitId: pid,
            unitType: type,
            title: title,
            city: district,
            governorate: gov,
          );
          return AqariUnit(
            unitId: pid,
            sellerId: 1,
            locationId: 1,
            title: title,
            titleAr: titleAr,
            unitType: type,
            purpose: 'For Sale',
            areaSqm: area,
            bedrooms: beds,
            bathrooms: baths,
            finishing: 'Ultra Super Lux',
            handoverLabel: plan.toLowerCase().contains('off')
                ? 'Off-Plan • $planAr'
                : 'Ready to Move • $planAr',
            listedPrice: price,
            status: 'published',
            governorate: gov,
            city: district,
            district: compound != 'No Compound' ? compound : district,
            developerName: compound != 'No Compound' ? compound : 'Verified Seller',
            projectName: compound,
            imageUrl: asset,
            galleryUrls: [asset],
            downPayment: dp,
          );
        }).toList();
      }
    } catch (_) {}
    return AqariAppState.instance.filterUnits(queryOverride: rawQuery);
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? extraHeaders,
  }) async {
    final raw = await _requestRaw(
      method,
      url,
      body: body,
      extraHeaders: extraHeaders,
    );
    if (raw is Map<String, dynamic>) return raw;
    return {'data': raw};
  }

  Future<dynamic> _requestRaw(
    String method,
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? extraHeaders,
  }) async {
    final client = http.Client();
    try {
      final req = http.Request(method, Uri.parse(url));
      req.headers.addAll(_headers);
      if (extraHeaders != null) {
        req.headers.addAll(extraHeaders);
      }
      if (body != null) {
        req.body = jsonEncode(body);
      }
      final streamed = await client.send(req).timeout(const Duration(seconds: 30));
      final res = await http.Response.fromStream(streamed);
      final text = utf8.decode(res.bodyBytes);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        String errMsg = 'HTTP ${res.statusCode}';
        try {
          final parsed = jsonDecode(text);
          if (parsed is Map<String, dynamic>) {
            errMsg = (parsed['error_description'] ??
                    parsed['msg'] ??
                    parsed['message'] ??
                    errMsg)
                .toString();
          }
        } catch (_) {}
        throw AqariSupabaseException(errMsg, res.statusCode);
      }
      if (text.trim().isEmpty) return {};
      return jsonDecode(text);
    } finally {
      client.close();
    }
  }
}
