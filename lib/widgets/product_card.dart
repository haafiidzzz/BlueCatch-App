import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../data/wishlist_store.dart';
import '../models/product.dart';

/// Information-rich yet calm product card modeled after Tokopedia's catalog
/// card proportions with BRImo's clean borders and typography.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final bool showFavoriteButton;
  final double photoAspectRatio;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.showFavoriteButton = true,
    this.photoAspectRatio = 1.25,
  });

  @override
  Widget build(BuildContext context) {
    final isBestSeller = product.rating >= 4.8 && !product.hasDiscount;
    final isLowStock = product.stockKg > 0 && product.stockKg <= 5;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: AppColors.shadowCard,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean 5:4 product photo
              AspectRatio(
                aspectRatio: photoAspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ProductPhoto(product: product),
                    if (isBestSeller)
                      const Positioned(
                        top: 8,
                        left: 8,
                        child: _OverlayTag(
                          text: 'Terlaris',
                          color: AppColors.primaryDark,
                        ),
                      )
                    else if (isLowStock)
                      const Positioned(
                        top: 8,
                        left: 8,
                        child: _OverlayTag(
                          text: 'Stok Terbatas',
                          color: AppColors.warning,
                        ),
                      ),
                    if (showFavoriteButton)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: _FavoriteButton(product: product),
                      ),
                  ],
                ),
              ),

              // Structured product metadata (zero-overflow layout)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDark,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              formatRupiah(product.finalPrice),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.priceSm,
                            ),
                          ),
                          const Text(
                            '/kg',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.dangerLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${product.discountPercent!.toInt()}%',
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: AppTextStyles.tabular,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                formatRupiah(product.price),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textGrey,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: AppColors.textGrey,
                                  fontFeatures: AppTextStyles.tabular,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: AppColors.amber,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              fontFeatures: AppTextStyles.tabular,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              '•',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textDisabled,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              product.origin,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (product.store != null) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 12,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                product.store!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textGrey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductPhoto extends StatelessWidget {
  final Product product;

  const _ProductPhoto({required this.product});

  @override
  Widget build(BuildContext context) {
    final url = product.imageUrl.trim();
    // The demo catalog previously used randomized Picsum photos, which often
    // showed unrelated subjects. Use a category-specific fallback instead.
    if (url.isEmpty || url.contains('picsum.photos')) {
      return _placeholder();
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppColors.surfaceSubtle,
          child: const Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryBorder,
              ),
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() {
    final category = product.category.toLowerCase();
    final icon = category.contains('udang')
        ? Icons.cruelty_free_outlined
        : category.contains('cumi')
            ? Icons.water_outlined
            : category.contains('kepiting') || category.contains('lobster')
                ? Icons.pets_outlined
                : category.contains('rumput')
                    ? Icons.eco_outlined
                    : Icons.set_meal_outlined;
    return Container(
      color: AppColors.aquaLight,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 34, color: AppColors.primary),
            const SizedBox(height: 5),
            Text(
              product.category,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final Product product;

  const _FavoriteButton({required this.product});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: WishlistStore.listenable,
      builder: (context, ids, _) {
        final isFav = ids.contains(product.id);
        return Material(
          color: Colors.white.withValues(alpha: 0.9),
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
              message: isFav ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 16,
                  color: isFav ? AppColors.danger : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OverlayTag extends StatelessWidget {
  final String text;
  final Color color;

  const _OverlayTag({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppColors.radiusXs),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}
