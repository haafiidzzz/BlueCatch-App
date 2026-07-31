import '../models/product.dart';
import 'dummy_stores.dart';

// Data dummy produk hasil laut.
// Nantinya bagian ini bisa diganti dengan data dari API/database.
final List<Product> dummyProducts = [
  Product(
    id: 'p1',
    name: 'Ikan Kakap Merah',
    category: 'Ikan',
    price: 65000,
    discountPercent: 17,
    imageUrl: 'https://picsum.photos/seed/kakap/400/300',
    description:
        'Ikan kakap merah segar hasil tangkapan nelayan lokal. Daging tebal, cocok untuk digoreng atau dibakar.',
    origin: 'Muncar, Banyuwangi',
    rating: 4.7,
    stockKg: 25,
    storeId: 's1',
    store: storeById('s1'),
  ),
  Product(
    id: 'p2',
    name: 'Udang Vaname',
    category: 'Udang',
    price: 85000,
    discountPercent: 20,
    imageUrl: 'https://picsum.photos/seed/udang/400/300',
    description:
        'Udang vaname segar ukuran sedang, hasil tambak dengan kualitas ekspor.',
    origin: 'Lampung',
    rating: 4.8,
    stockKg: 15,
    storeId: 's2',
    store: storeById('s2'),
  ),
  Product(
    id: 'p3',
    name: 'Kepiting Bakau',
    category: 'Kepiting',
    price: 120000,
    discountPercent: null,
    imageUrl: 'https://picsum.photos/seed/kepiting/400/300',
    description:
        'Kepiting bakau hidup, daging padat dan manis, favorit untuk olahan saus padang.',
    origin: 'Cilacap',
    rating: 4.6,
    stockKg: 8,
    storeId: 's3',
    store: storeById('s3'),
  ),
  Product(
    id: 'p4',
    name: 'Cumi-Cumi Segar',
    category: 'Cumi',
    price: 55000,
    discountPercent: 10,
    imageUrl: 'https://picsum.photos/seed/cumi/400/300',
    description:
        'Cumi-cumi segar ukuran besar, tanpa bau amis, langsung dari kapal nelayan.',
    origin: 'Pekalongan',
    rating: 4.5,
    stockKg: 30,
    storeId: 's3',
    store: storeById('s3'),
  ),
  Product(
    id: 'p5',
    name: 'Ikan Tuna Sirip Kuning',
    category: 'Ikan',
    price: 95000,
    discountPercent: null,
    imageUrl: 'https://picsum.photos/seed/tuna/400/300',
    description:
        'Tuna sirip kuning kualitas sashimi grade, dipotong loin, siap olah.',
    origin: 'Bitung, Sulawesi Utara',
    rating: 4.9,
    stockKg: 12,
    storeId: 's4',
    store: storeById('s4'),
  ),
  Product(
    id: 'p6',
    name: 'Lobster Air Laut',
    category: 'Lobster',
    price: 250000,
    discountPercent: 15,
    imageUrl: 'https://picsum.photos/seed/lobster/400/300',
    description:
        'Lobster laut hidup ukuran jumbo, cocok untuk hidangan spesial.',
    origin: 'Pacitan',
    rating: 4.8,
    stockKg: 5,
    storeId: 's5',
    store: storeById('s5'),
  ),
  Product(
    id: 'p7',
    name: 'Ikan Bandeng Tanpa Duri',
    category: 'Ikan',
    price: 45000,
    discountPercent: 12,
    imageUrl: 'https://picsum.photos/seed/bandeng/400/300',
    description:
        'Bandeng segar sudah dibersihkan durinya, praktis untuk dimasak.',
    origin: 'Sidoarjo',
    rating: 4.4,
    stockKg: 40,
    storeId: 's1',
    store: storeById('s1'),
  ),
  Product(
    id: 'p8',
    name: 'Rumput Laut Kering',
    category: 'Lainnya',
    price: 30000,
    discountPercent: null,
    imageUrl: 'https://picsum.photos/seed/rumputlaut/400/300',
    description:
        'Rumput laut kering kualitas premium, cocok untuk campuran salad atau minuman.',
    origin: 'Takalar, Sulawesi Selatan',
    rating: 4.3,
    stockKg: 50,
    storeId: 's6',
    store: storeById('s6'),
  ),
];

// Helper: ambil daftar kategori unik dari semua produk
List<String> get allCategories {
  final categories = dummyProducts.map((p) => p.category).toSet().toList();
  categories.sort();
  return ['Semua', ...categories];
}