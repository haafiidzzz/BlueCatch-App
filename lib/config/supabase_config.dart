// Konfigurasi koneksi ke Supabase.
// Nilai diambil dari --dart-define-from-file=env.json saat build/run,
// jangan hardcode URL/anon key langsung di sini.
class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String passwordResetRedirect =
      'com.example.projekappsatu://reset-password';
}
