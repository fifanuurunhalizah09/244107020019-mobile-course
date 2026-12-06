/// Konfigurasi publik aplikasi yang disuntikkan saat build via `--dart-define`.
///
/// Catatan keamanan: hanya gunakan `--dart-define` untuk konfigurasi publik
/// seperti nama environment atau base URL API. Jangan pernah menaruh token
/// privat, password, atau keystore di sini karena dapat diekstrak dari biner klien.
class AppConfig {
  const AppConfig._();

  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://example-campus-api.test',
  );

  static bool get isProduction => appEnv.toLowerCase() == 'production';
}
