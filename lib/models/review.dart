// Model satu ulasan/review produk.
class Review {
  final String id;
  final String productId;
  final String userName;
  final double rating; // skala 1-5
  final String comment;
  final DateTime date;

  Review({
    required this.id,
    required this.productId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.date,
  });
}