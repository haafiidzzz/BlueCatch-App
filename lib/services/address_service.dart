import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/address.dart';

// Service untuk CRUD alamat pengiriman milik user yang login.
class AddressService {
  static final _client = Supabase.instance.client;

  static Future<List<Address>> fetchMyAddresses() async {
    final userId = _client.auth.currentUser!.id;
    final rows = await _client
        .from('addresses')
        .select()
        .eq('user_id', userId)
        .order('is_default', ascending: false)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((row) => Address.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  static Future<Address> addAddress({
    required String label,
    required String recipientName,
    required String phone,
    required String fullAddress,
    required String city,
    bool isDefault = false,
  }) async {
    final userId = _client.auth.currentUser!.id;

    // Kalau alamat baru dijadikan utama, matikan status utama
    // di alamat lain milik user ini dulu supaya cuma ada 1 alamat utama.
    if (isDefault) {
      await _client.from('addresses').update({'is_default': false}).eq('user_id', userId);
    }

    final row = await _client
        .from('addresses')
        .insert({
          'user_id': userId,
          'label': label,
          'recipient_name': recipientName,
          'phone': phone,
          'full_address': fullAddress,
          'city': city,
          'is_default': isDefault,
        })
        .select()
        .single();

    return Address.fromMap(row);
  }

  static Future<Address> updateAddress({
    required String id,
    required String label,
    required String recipientName,
    required String phone,
    required String fullAddress,
    required String city,
    bool isDefault = false,
  }) async {
    final userId = _client.auth.currentUser!.id;

    if (isDefault) {
      await _client.from('addresses').update({'is_default': false}).eq('user_id', userId);
    }

    final row = await _client
        .from('addresses')
        .update({
          'label': label,
          'recipient_name': recipientName,
          'phone': phone,
          'full_address': fullAddress,
          'city': city,
          'is_default': isDefault,
        })
        .eq('id', id)
        .select()
        .single();

    return Address.fromMap(row);
  }

  static Future<void> deleteAddress(String id) async {
    await _client.from('addresses').delete().eq('id', id);
  }

  static Future<void> setDefault(String id) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('addresses').update({'is_default': false}).eq('user_id', userId);
    await _client.from('addresses').update({'is_default': true}).eq('id', id);
  }
}