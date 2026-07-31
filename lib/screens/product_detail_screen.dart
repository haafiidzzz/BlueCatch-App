import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../data/reviews_store.dart';
import '../widgets/app_card.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/hero_image_with_controls.dart';
import '../widgets/review_card.dart';
import '../widgets/review_form_sheet.dart';
import 'store_screen.dart';

// Halaman detail produk.
// StatefulWidget karena ada input jumlah (qty) yang bisa berubah-ubah
// sebelum user menekan "Tambah ke Keranjang", dan juga menampilkan
// daftar ulasan yang bisa bertambah saat user mengirim ulasan baru.
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final Function(Product product, double qty) onAddToCart;
  final Function(Product product, double qty)? onBuyNow;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
    this.onBuyNow,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  double _quantity = 1; // qty dalam kg, default 1 kg
  bool _isFavorite = false; // status tombol wishlist (hanya tampilan)
  bool _descExpanded = false; // status expand/collapse deskripsi produk

  void _increment() {
    setState(() {
      if (_quantity < widget.product.stockKg) _quantity += 0.5;
    });
  }

  void _decrement() {
    setState(() {
      if (_quantity > 0.5) _quantity -= 0.5;
    });
  }

  void _openReviewForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ReviewFormSheet(
          productId: widget.product.id,
          onSubmit: (Review review) {
            setState(() => ReviewsStore.addReview(review));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Terima kasih atas ulasannya!'),
                backgroundColor: AppColors.primary,
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final totalPrice = product.finalPrice * _quantity;

    final reviews = ReviewsStore.getReviews(product.id);
    final reviewCount = reviews.length;
    final displayRating = reviewCount > 0
        ? ReviewsStore.averageRating(product.id)
        : product.rating;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ============ HERO GAMBAR PRODUK (edge-to-edge) ============
            HeroImageWithControls(
              imageUrl: product.imageUrl,
              height: 300,
              onBack: () => Navigator.pop(context),
              isFavorite: _isFavorite,
              onFavoriteToggle: (fav) => setState(() => _isFavorite = fav),
              topLeftBadges: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (product.hasDiscount)
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(AppColors.radiusSm),
                      ),
                      child: Text(
                        'Diskon ${product.discountPercent!.toInt()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (product.rating >= 4.8)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        borderRadius: BorderRadius.circular(AppColors.radiusSm),
                      ),
                      child: const Text(
                        'Best Seller',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ============ PANEL KONTEN (rounded-top, menumpuk gambar) ============
            Transform.translate(
              offset: const Offset(0, -22),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppColors.radiusLg),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ============ NAMA PRODUK ============
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    product.category,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Asal: ${product.origin}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textGrey, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, color: AppColors.amber, size: 18),
                const SizedBox(width: 4),
                Text(
                  displayRating.toStringAsFixed(1),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.textDark),
                ),
                if (reviewCount > 0) ...[
                  const SizedBox(width: 4),
                  Text('($reviewCount ulasan)',
                      style: const TextStyle(
                          color: AppColors.textGrey, fontSize: 12)),
                ],
                const Spacer(),
                Text(
                  'Stok: ${product.stockKg} kg',
                  style:
                      const TextStyle(color: AppColors.textGrey, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ============ HARGA ============
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatRupiah(product.finalPrice),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 4),
                const Padding(
                  padding: EdgeInsets.only(bottom: 3),
                  child: Text('/kg',
                      style: TextStyle(color: AppColors.textGrey)),
                ),
                if (product.hasDiscount) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${product.discountPercent!.toInt()}% off',
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (product.hasDiscount) ...[
              const SizedBox(height: 2),
              Text(
                formatRupiah(product.price),
                style: TextStyle(
                  color: AppColors.textGrey,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.grey.shade400,
                  fontSize: 13,
                ),
              ),
            ],
            const SizedBox(height: 20),

            // ============ INFO TOKO PENJUAL ============
            if (product.store != null) ...[
              const Text(
                'Dijual oleh',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark),
              ),
              const SizedBox(height: 10),
              AppCard(
                padding: const EdgeInsets.all(12),
                radius: AppColors.radiusMd,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StoreScreen(
                        store: product.store!,
                        onAddToCart: widget.onAddToCart,
                      ),
                    ),
                  );
                },
                child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage: product.store!.logoUrl.isNotEmpty
                            ? NetworkImage(product.store!.logoUrl)
                            : null,
                        child: product.store!.logoUrl.isEmpty
                            ? const Icon(Icons.storefront,
                                color: AppColors.primaryDark, size: 20)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.store!.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.star,
                                    color: AppColors.amber, size: 13),
                                const SizedBox(width: 3),
                                Text(
                                  product.store!.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textGrey),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.location_on,
                                    size: 12, color: AppColors.textGrey),
                                const SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                    product.store!.city,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textGrey),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right,
                          color: AppColors.textGrey),
                    ],
                  ),
              ),
              const SizedBox(height: 20),
            ],

            // ============ DESKRIPSI ============
            const Text(
              'Deskripsi',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark),
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              maxLines: _descExpanded ? null : 3,
              overflow: _descExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Color(0xFF555B67), height: 1.6, fontSize: 13.5),
            ),
            if (product.description.length > 120)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: GestureDetector(
                  onTap: () => setState(() => _descExpanded = !_descExpanded),
                  child: Text(
                    _descExpanded ? 'Sembunyikan' : 'Baca selengkapnya',
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // ============ ULASAN ============
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Ulasan',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark),
                ),
                TextButton.icon(
                  onPressed: _openReviewForm,
                  icon: const Icon(Icons.rate_review_outlined, size: 18),
                  label: const Text('Tulis Ulasan'),
                  style:
                      TextButton.styleFrom(foregroundColor: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (reviews.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Column(
                    children: const [
                      Icon(Icons.reviews_outlined,
                          size: 40, color: AppColors.border),
                      SizedBox(height: 8),
                      Text(
                        'Belum ada ulasan untuk produk ini',
                        style: TextStyle(
                            color: AppColors.textGrey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children:
                    reviews.map((review) => ReviewCard(review: review)).toList(),
              ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ============ BAR BAWAH: QTY + TOTAL + TOMBOL ============
      bottomNavigationBar: BottomCtaBar(
        child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Baris jumlah pesanan
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Jumlah pesanan',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textDark),
                    ),
                    Row(
                      children: [
                        _QtyButton(icon: Icons.remove, onTap: _decrement),
                        Container(
                          width: 64,
                          alignment: Alignment.center,
                          child: Text(
                            '$_quantity kg',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark),
                          ),
                        ),
                        _QtyButton(icon: Icons.add, onTap: _increment),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Total: ${formatRupiah(totalPrice)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 12),
                // Baris tombol aksi
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            widget.onAddToCart(product, _quantity);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    '${product.name} ditambahkan ke keranjang'),
                                duration: const Duration(seconds: 1),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppColors.radiusPill),
                            ),
                          ),
                          label: const Text(
                            'Tambah ke Keranjang',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    if (widget.onBuyNow != null) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => widget.onBuyNow!(product, _quantity),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryDark,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppColors.radiusPill),
                              ),
                            ),
                            child: const Text(
                              'Checkout',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
      ),
    );
  }
}

// Tombol kecil kotak untuk tambah/kurang qty
class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.primaryDark, size: 18),
      ),
    );
  }
}