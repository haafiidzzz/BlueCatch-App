// Model data untuk satu toko/penjual.
class Store {
  final String id;
  final String name;
  final String logoUrl;
  final String city;
  final double rating;
  final String description;

  const Store({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.city,
    required this.rating,
    required this.description,
  });

  factory Store.fromMap(Map<String, dynamic> map) {
    return Store(
      id: map['id'] as String,
      name: map['name'] as String,
      logoUrl: map['logo_url'] as String? ?? '',
      city: map['city'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      description: map['description'] as String? ?? '',
    );
  }
}