import '../models/review.dart';

// Penyimpanan ulasan produk secara in-memory (dummy, belum terhubung backend).
// Dibuat sebagai class dengan anggota static supaya data ulasan bisa diakses
// dan diperbarui dari layar mana pun (mis. ProductDetailScreen) tanpa perlu
// dioper lewat banyak constructor seperti cart/order di HomeScreen.
class ReviewsStore {
  ReviewsStore._();

  static final Map<String, List<Review>> _reviewsByProduct = {
    'p1': [
      Review(
        id: 'r1',
        productId: 'p1',
        userName: 'Sari Wulandari',
        rating: 5,
        comment: 'Ikannya segar banget, dagingnya masih kenyal. Pengiriman juga cepat!',
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Review(
        id: 'r2',
        productId: 'p1',
        userName: 'Andi Prasetyo',
        rating: 4,
        comment: 'Kualitas bagus, cuma ukurannya sedikit lebih kecil dari foto.',
        date: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ],
    'p2': [
      Review(
        id: 'r3',
        productId: 'p2',
        userName: 'Dewi Anggraini',
        rating: 5,
        comment: 'Udangnya besar-besar dan manis, cocok buat digoreng tepung.',
        date: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ],
    'p5': [
      Review(
        id: 'r4',
        productId: 'p5',
        userName: 'Budi Hartono',
        rating: 5,
        comment: 'Kualitas sashimi grade beneran, seger dan warnanya cerah.',
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Review(
        id: 'r5',
        productId: 'p5',
        userName: 'Rina Kusuma',
        rating: 4,
        comment: 'Enak, tapi harganya lumayan. Sesuai kualitas sih.',
        date: DateTime.now().subtract(const Duration(days: 8)),
      ),
    ],
  };

  static List<Review> getReviews(String productId) {
    final list = _reviewsByProduct[productId] ?? [];
    final sorted = [...list]..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  static void addReview(Review review) {
    _reviewsByProduct.putIfAbsent(review.productId, () => []);
    _reviewsByProduct[review.productId]!.insert(0, review);
  }

  static double averageRating(String productId) {
    final list = getReviews(productId);
    if (list.isEmpty) return 0;
    final total = list.fold<double>(0, (sum, r) => sum + r.rating);
    return total / list.length;
  }

  static int reviewCount(String productId) => getReviews(productId).length;
}