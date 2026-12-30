import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../data/reviews_store.dart';
import '../data/wishlist_store.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../widgets/app_section.dart';
import '../widgets/app_state_view.dart';
import '../widgets/app_status_badge.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/hero_image_with_controls.dart';
import '../widgets/review_card.dart';
import '../widgets/review_form_sheet.dart';
import 'store_screen.dart';

/// Product detail page structured in flat Tokopedia-style content bands
/// separated by 8px neutral gaps, with BRImo-inspired typography and calm hierarchy.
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
  double _quantity = 1;
  bool _descExpanded = false;

  void _increment() {
    setState(() {
      if (_quantity + 0.5 <= widget.product.stockKg) {
        _quantity += 0.5;
      }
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
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppColors.radiusLg),
        ),
      ),
      builder: (context) {
        return ReviewFormSheet(
          productId: widget.product.id,
          onSubmit: (Review review) {
            setState(() => ReviewsStore.addReview(review));
            showAppSnackBar(
              context,
              'Ulasan tersimpan selama sesi ini.',
              isSuccess: true,
            );
          },
        );
      },
    );
  }

  void _handleAddToCart() {
    widget.onAddToCart(widget.product, _quantity);
    showAppSnackBar(
      context,
      '${widget.product.name} (${formatKg(_quantity)} kg) ditambahkan ke keranjang',
      isSuccess: true,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final totalPrice = product.finalPrice * _quantity;
    final isLowStock = product.stockKg > 0 && product.stockKg <= 5;
    final isOutOfStock = product.stockKg <= 0;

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
            // Edge-to-edge hero image
            HeroImageWithControls(
              imageUrl: product.imageUrl,
              height: 300,
              onBack: () => Navigator.pop(context),
              topRightAction: ValueListenableBuilder<Set<String>>(
                valueListenable: WishlistStore.listenable,
                builder: (context, ids, _) {
                  final isFav = ids.contains(product.id);
                  return Material(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        final added = WishlistStore.toggle(product.id);
                        showAppSnackBar(
                          context,
                          added
                              ? '${product.name} disimpan ke Favorit'
                              : '${product.name} dihapus dari Favorit',
                          duration: const Duration(seconds: 1),
                        );
                      },
                      child: Tooltip(
                        message:
                            isFav ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: AppColors.shadowFloating,
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
                            color: isFav
                                ? AppColors.danger
                                : AppColors.textDark,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              bottomOverlay: Row(
                children: [
                  if (product.hasDiscount)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: AppStatusBadge(
                        label: 'Diskon ${product.discountPercent!.toInt()}%',
                        color: Colors.white,
                        backgroundColor: AppColors.danger,
                      ),
                    ),
                  if (product.rating >= 4.8)
                    const AppStatusBadge(
                      label: 'Terlaris',
                      color: Colors.white,
                      backgroundColor: AppColors.primaryDark,
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(AppColors.radiusXs),
                    ),
                    child: Text(
                      product.category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 1. Price, title, rating, stock band
            AppSection(
              bottomBorder: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formatRupiah(product.finalPrice),
                        style: AppTextStyles.priceLg,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '/kg',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      AppStatusBadge(
                        label: isOutOfStock
                            ? 'Stok habis'
                            : isLowStock
                                ? 'Sisa ${formatKg(product.stockKg)} kg'
                                : 'Stok ${formatKg(product.stockKg)} kg',
                        color: isOutOfStock
                            ? AppColors.danger
                            : isLowStock
                                ? AppColors.warning
                                : AppColors.success,
                        backgroundColor: isOutOfStock
                            ? AppColors.dangerLight
                            : isLowStock
                                ? AppColors.warningLight
                                : AppColors.successLight,
                        pill: true,
                      ),
                    ],
                  ),
                  if (product.hasDiscount) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        AppStatusBadge(
                          label: '-${product.discountPercent!.toInt()}%',
                          color: AppColors.danger,
                          backgroundColor: AppColors.dangerLight,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatRupiah(product.price),
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 13,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: AppColors.textGrey,
                            fontFeatures: AppTextStyles.tabular,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      height: 1.3,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amberLight,
                          borderRadius: BorderRadius.circular(AppColors.radiusXs),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.amber,
                              size: 15,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              displayRating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                                fontFeatures: AppTextStyles.tabular,
                              ),
                            ),
                            if (reviewCount > 0) ...[
                              const SizedBox(width: 3),
                              Text(
                                '($reviewCount)',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                  fontFeatures: AppTextStyles.tabular,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.textGrey,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          product.origin,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const AppSectionGap(),

            // 2. Assurance strip
            AppSection(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              topBorder: true,
              bottomBorder: true,
              child: const Row(
                children: [
                  Expanded(
                    child: _AssuranceItem(
                      icon: Icons.ac_unit_rounded,
                      label: 'Cold Chain',
                    ),
                  ),
                  Expanded(
                    child: _AssuranceItem(
                      icon: Icons.verified_outlined,
                      label: 'Mitra Resmi',
                    ),
                  ),
                  Expanded(
                    child: _AssuranceItem(
                      icon: Icons.local_shipping_outlined,
                      label: 'Kirim Cepat',
                    ),
                  ),
                ],
              ),
            ),

            // 3. Store section
            if (product.store != null) ...[
              const AppSectionGap(),
              AppSection(
                topBorder: true,
                bottomBorder: true,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryLight,
                      backgroundImage: product.store!.logoUrl.isNotEmpty
                          ? NetworkImage(product.store!.logoUrl)
                          : null,
                      child: product.store!.logoUrl.isEmpty
                          ? const Icon(
                              Icons.storefront_rounded,
                              color: AppColors.primary,
                              size: 20,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  product.store!.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.amber,
                                size: 13,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                product.store!.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                  fontFeatures: AppTextStyles.tabular,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  '•',
                                  style: TextStyle(color: AppColors.textDisabled),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  product.store!.city,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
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
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        minimumSize: const Size(0, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppColors.radiusSm),
                        ),
                      ),
                      child: const Text(
                        'Kunjungi',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const AppSectionGap(),

            // 4. Description section
            AppSection(
              topBorder: true,
              bottomBorder: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Produk',
                    style: AppTextStyles.sectionTitle,
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Kategori', value: product.category),
                  const Divider(height: 18, color: AppColors.divider),
                  _DetailRow(label: 'Asal Tangkapan', value: product.origin),
                  const Divider(height: 18, color: AppColors.divider),
                  _DetailRow(
                    label: 'Ketersediaan',
                    value: isOutOfStock
                        ? 'Habis'
                        : '${formatKg(product.stockKg)} kg',
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.description,
                    maxLines: _descExpanded ? null : 3,
                    overflow: _descExpanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.55,
                      fontSize: 13.5,
                    ),
                  ),
                  if (product.description.length > 120)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _descExpanded = !_descExpanded),
                        child: Text(
                          _descExpanded ? 'Sembunyikan' : 'Baca selengkapnya',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const AppSectionGap(),

            // 5. Reviews section
            AppSection(
              topBorder: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Ulasan Pembeli',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _openReviewForm,
                        icon: const Icon(
                          Icons.edit_note_rounded,
                          size: 18,
                        ),
                        label: const Text('Tulis Ulasan'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.amber,
                        size: 24,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        displayRating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                          fontFeatures: AppTextStyles.tabular,
                        ),
                      ),
                      const Text(
                        ' / 5.0',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        reviewCount > 0
                            ? '$reviewCount ulasan'
                            : 'Belum ada ulasan',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const AppBanner(
                    message:
                        'Ulasan di bawah adalah data contoh. Ulasan baru hanya tersimpan selama sesi ini.',
                  ),
                  const SizedBox(height: 8),
                  if (reviews.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: AppStateView(
                        icon: Icons.rate_review_outlined,
                        title: 'Belum ada ulasan',
                        message: 'Jadilah yang pertama mengulas produk ini.',
                        padding: EdgeInsets.zero,
                      ),
                    )
                  else
                    for (int i = 0; i < reviews.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: AppColors.divider),
                      ReviewCard(review: reviews[i]),
                    ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),

      // Docked purchase bar
      bottomNavigationBar: BottomCtaBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Subtotal', style: AppTextStyles.caption),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(totalPrice),
                      style: AppTextStyles.priceMd,
                    ),
                  ],
                ),
                const Spacer(),
                _QtyButton(
                  icon: Icons.remove_rounded,
                  onTap: _quantity > 0.5 ? _decrement : null,
                ),
                Container(
                  width: 66,
                  alignment: Alignment.center,
                  child: Text(
                    '${formatKg(_quantity)} kg',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      fontFeatures: AppTextStyles.tabular,
                    ),
                  ),
                ),
                _QtyButton(
                  icon: Icons.add_rounded,
                  onTap: _quantity + 0.5 <= product.stockKg
                      ? _increment
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: isOutOfStock ? null : _handleAddToCart,
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    label: const Text('Keranjang'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      minimumSize: const Size(0, 46),
                    ),
                  ),
                ),
                if (widget.onBuyNow != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: isOutOfStock
                            ? null
                            : () => widget.onBuyNow!(product, _quantity),
                        child: const Text('Beli Sekarang'),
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

class _AssuranceItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _AssuranceItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 128,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textGrey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QtyButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusSm),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface : AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppColors.radiusSm),
          border: Border.all(
            color: enabled ? AppColors.borderStrong : AppColors.divider,
          ),
        ),
        child: Icon(
          icon,
          color: enabled ? AppColors.primary : AppColors.textDisabled,
          size: 18,
        ),
      ),
    );
  }
}
