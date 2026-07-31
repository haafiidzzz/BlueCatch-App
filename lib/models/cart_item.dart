import 'product.dart';

// Model untuk satu item di keranjang belanja.
// Menyimpan produk + jumlah (dalam kg) yang dibeli.
class CartItem {
  final Product product;
  double quantityKg;

  CartItem({
    required this.product,
    this.quantityKg = 1,
  });

  double get subtotal => product.finalPrice * quantityKg;
}