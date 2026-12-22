/// Konfigurasi backend & endpoint melalui `--dart-define` (Tahap 10 & 17).
///
/// Contoh menjalankan dengan REST API:
/// `flutter run --dart-define=DATA_SOURCE=api --dart-define=API_BASE_URL=https://example.com`
///
/// Contoh menjalankan dengan Supabase (jangan gunakan `service_role` key!):
/// `flutter run --dart-define=DATA_SOURCE=supabase --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...`
///
/// Default `DATA_SOURCE=supabase` memakai `CourseSupabaseService` dengan URL
/// dan publishable key project latihan (masih dapat di-override via
/// `--dart-define=DATA_SOURCE=local` atau `api`).
class AppConfig {
  const AppConfig._();

  static const String dataSourceMode = String.fromEnvironment(
    'DATA_SOURCE',
    defaultValue: 'supabase',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://jsonplaceholder.typicode.com',
  );

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://efmccifkpatfdbtopkyz.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_rBMMs7V_PMvmlCNs1T95ow_4DDov1Br',
  );

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static String get activeBackendLabel {
    switch (dataSourceMode.toLowerCase()) {
      case 'supabase':
        return hasSupabaseConfig
            ? 'Supabase Database'
            : 'Supabase (menunggu URL/key)';
      case 'api':
        return 'REST API ($apiBaseUrl)';
      default:
        return 'Simulasi REST Lokal (tanpa credential)';
    }
  }
}
