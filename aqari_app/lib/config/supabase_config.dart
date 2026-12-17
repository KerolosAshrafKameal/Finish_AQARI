/// Shared Supabase Client Configuration for AQARI Mobile App (`aqari_app`).
///
/// Connected to the live shared Supabase project `aqari-db` (also used by the
/// upcoming Admin Web Dashboard via root `.env`).
/// NEVER place `SUPABASE_SERVICE_ROLE_KEY` in mobile code!
class SupabaseConfig {
  SupabaseConfig._();

  static const String projectRef = 'sqehhwktfcnywpulbmgb';

  static const String _defaultUrl = 'https://sqehhwktfcnywpulbmgb.supabase.co';
  static const String _defaultPublishableKey =
      'sb_publishable_IULcmo3ve6J9PbHIxoydDw_AfbkCmZ6';
  static const String _defaultAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNxZWhod2t0ZmNueXdwdWxibWdiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY5Mjk2NzAsImV4cCI6MjExMjUwNTY3MH0.XuHaJrUkIJ5sdbdpzsVkYCXG21U84cAzA2Qpd1Zd9C8';

  static String supabaseUrl = const String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: _defaultUrl,
  );

  static String supabasePublishableKey = const String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: _defaultPublishableKey,
  );

  static String supabaseAnonKey = const String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: _defaultAnonKey,
  );

  /// Returns true once real Supabase URL & API Key are configured.
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      !supabaseUrl.contains('YOUR_PROJECT_REF') &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseAnonKey.contains('YOUR_SUPABASE_ANON_KEY');

  static String get restBaseUrl => '$supabaseUrl/rest/v1';
  static String get authBaseUrl => '$supabaseUrl/auth/v1';
}
