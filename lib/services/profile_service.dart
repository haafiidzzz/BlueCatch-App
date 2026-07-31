import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';

// Service untuk mengambil data profil user yang login, dan untuk logout.
class ProfileService {
  static final _client = Supabase.instance.client;

  static Future<AppUser> fetchCurrentUserProfile() async {
    final user = _client.auth.currentUser!;

    final profileData = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return AppUser.fromSupabase(
      id: user.id,
      email: user.email ?? '',
      profileData: profileData,
    );
  }

  // Memperbarui data profil (nama lengkap & no HP) milik user yang login.
  // Pakai upsert supaya tetap aman meski baris di tabel `profiles`
  // ternyata belum ada untuk user ini.
  static Future<AppUser> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    final user = _client.auth.currentUser!;

    await _client.from('profiles').upsert({
      'id': user.id,
      'full_name': fullName,
      'phone': phone,
    });

    return AppUser.fromSupabase(
      id: user.id,
      email: user.email ?? '',
      profileData: {'full_name': fullName, 'phone': phone},
    );
  }

  static Future<void> signOut() async {
    await _client.auth.signOut();
  }
}