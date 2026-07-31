import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

// Service untuk mengambil data produk dari Supabase.
// Memisahkan logic "ambil data" dari widget UI supaya HomeScreen
// tidak perlu tahu detail cara query ke database.
class ProductService {
  static final _client = Supabase.instance.client;

  // Alias join: setiap produk otomatis ikut membawa data tokonya.
  static const _selectWithStore = '*, store:stores(*)';

  // Mengambil semua produk beserta data tokonya, diurutkan berdasarkan nama.
  static Future<List<Product>> fetchAllProducts() async {
    final response = await _client
        .from('products')
        .select(_selectWithStore)
        .order('name', ascending: true);

    return (response as List)
        .map((row) => Product.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  // Mengambil semua produk milik satu toko tertentu.
  static Future<List<Product>> fetchProductsByStore(String storeId) async {
    final response = await _client
        .from('products')
        .select(_selectWithStore)
        .eq('store_id', storeId)
        .order('name', ascending: true);

    return (response as List)
        .map((row) => Product.fromMap(row as Map<String, dynamic>))
        .toList();
  }
}

// Helper: ambil daftar kategori unik dari list produk yang sudah di-fetch.
List<String> extractCategories(List<Product> products) {
  final categories = products.map((p) => p.category).toSet().toList();
  categories.sort();
  return ['Semua', ...categories];
}