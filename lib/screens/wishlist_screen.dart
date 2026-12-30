import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../data/wishlist_store.dart';
import '../models/product.dart';
import '../widgets/app_state_view.dart';
import '../widgets/product_card.dart';

/// Wishlist / Favorit prototype tab backed by in-memory [WishlistStore].
class WishlistScreen extends StatelessWidget {
  final List<Product> allProducts;
  final ValueChanged<Product> onTapProduct;
  final VoidCallback onExplore;
  final int cartCount;
  final VoidCallback onOpenCart;

  const WishlistScreen({
    super.key,
    required this.allProducts,
    required this.onTapProduct,
    required this.onExplore,
    required this.cartCount,
    required this.onOpenCart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Favorit Saya'),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: WishlistStore.listenable,
            builder: (context, ids, _) {
              if (ids.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () {
                  WishlistStore.clear();
                  showAppSnackBar(context, 'Daftar favorit dikosongkan');
                },
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Hapus Semua'),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Keranjang',
              onPressed: onOpenCart,
              icon: Badge(
                isLabelVisible: cartCount > 0,
                backgroundColor: AppColors.danger,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: WishlistStore.listenable,
        builder: (context, ids, _) {
          final favoriteProducts =
              allProducts.where((p) => ids.contains(p.id)).toList();

          if (favoriteProducts.isEmpty) {
            return AppStateView(
              icon: Icons.favorite_border_rounded,
              title: 'Belum ada produk favorit',
              message:
                  'Ketuk ikon hati pada produk untuk menyimpannya di sini (tersimpan selama sesi ini).',
              actionLabel: 'Jelajahi Produk',
              onAction: onExplore,
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const AppBanner(
                message:
                    'Produk yang kamu simpan terkumpul di sini agar mudah ditemukan kembali.',
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text(
                    'Produk Tersimpan',
                    style: AppTextStyles.sectionTitle,
                  ),
                  const Spacer(),
                  Text(
                    '${favoriteProducts.length} produk',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.59,
                ),
                itemCount: favoriteProducts.length,
                itemBuilder: (context, index) {
                  final product = favoriteProducts[index];
                  return ProductCard(
                    product: product,
                    onTap: () => onTapProduct(product),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
