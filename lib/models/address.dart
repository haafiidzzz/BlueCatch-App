// Model data untuk satu alamat pengiriman milik user.
class Address {
  final String id;
  final String label;
  final String recipientName;
  final String phone;
  final String fullAddress;
  final String city;
  final bool isDefault;

  const Address({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.fullAddress,
    required this.city,
    this.isDefault = false,
  });

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      id: map['id'] as String,
      label: map['label'] as String,
      recipientName: map['recipient_name'] as String,
      phone: map['phone'] as String,
      fullAddress: map['full_address'] as String,
      city: map['city'] as String,
      isDefault: map['is_default'] as bool? ?? false,
    );
  }

  String get shortSummary => '$fullAddress, $city';

  // Format lengkap untuk disimpan sebagai teks alamat di tabel `orders`.
  String get formattedForOrder => '$recipientName ($phone)\n$fullAddress, $city';
}