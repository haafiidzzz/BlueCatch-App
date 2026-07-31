import 'store.dart';

// Model data untuk satu produk hasil laut.
// Setiap produk wajib dimiliki oleh satu toko (storeId).
class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final double? discountPercent;
  final String imageUrl;
  final String description;
  final String origin;
  final double rating;
  final double stockKg;
  final String storeId;
  final Store? store;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.discountPercent,
    required this.imageUrl,
    required this.description,
    required this.origin,
    required this.rating,
    required this.stockKg,
    required this.storeId,
    this.store,
  });

  // Mengubah satu baris data dari Supabase (Map) menjadi objek Product.
  // Kalau query pakai join `select('*, store:stores(*)')`, data toko
  // otomatis ikut ter-parse ke field `store`.
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      price: (map['price'] as num).toDouble(),
      discountPercent: map['discount_percent'] != null
          ? (map['discount_percent'] as num).toDouble()
          : null,
      imageUrl: map['image_url'] as String? ?? '',
      description: map['description'] as String? ?? '',
      origin: map['origin'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      stockKg: (map['stock_kg'] as num).toDouble(),
      storeId: map['store_id'] as String,
      store: map['store'] != null
          ? Store.fromMap(map['store'] as Map<String, dynamic>)
          : null,
    );
  }

  double get finalPrice {
    if (discountPercent == null) return price;
    return price - (price * discountPercent! / 100);
  }

  bool get hasDiscount => discountPercent != null && discountPercent! > 0;
}