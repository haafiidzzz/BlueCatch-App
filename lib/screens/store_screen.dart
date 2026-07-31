import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/product.dart';
import '../models/store.dart';
import '../services/product_service.dart';
import '../widgets/app_card.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

// Halaman profil toko: menampilkan info toko + semua produk yang dijualnya.
class StoreScreen extends StatefulWidget {
  final Store store;
  final Function(Product product, double qty) onAddToCart;

  const StoreScreen({
    super.key,
    required this.store,
    required this.onAddToCart,
  });

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final products =
          await ProductService.fetchProductsByStore(widget.store.id);
      if (!mounted) return;
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          // ============ HEADER TOKO (gradient hero + kartu mengambang) ============
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 130,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(AppColors.radiusLg),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'Profil Toko',
                          style: TextStyle(
                              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: 90,
                  child: AppCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.primaryLight,
                          backgroundImage: store.logoUrl.isNotEmpty
                              ? NetworkImage(store.logoUrl)
                              : null,
                          child: store.logoUrl.isEmpty
                              ? const Icon(Icons.storefront,
                                  color: AppColors.primaryDark, size: 28)
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                store.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(AppColors.radiusSm),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.local_shipping_outlined,
                                        size: 13, color: AppColors.primaryDark),
                                    SizedBox(width: 4),
                                    Text(
                                      'Gratis Ongkir',
                                      style: TextStyle(
                                        color: AppColors.primaryDark,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 56)),

          // Kartu statistik toko: rating, kota, jumlah produk
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: AppCard(
                padding: const EdgeInsets.symmetric(vertical: 14),
                radius: AppColors.radiusMd,
                child: Row(
                  children: [
                    _StoreStat(
                      icon: Icons.thumb_up_alt_outlined,
                      value: store.rating.toStringAsFixed(1),
                      label: 'Rating',
                    ),
                    Container(width: 1, height: 34, color: AppColors.border),
                    _StoreStat(
                      icon: Icons.location_on_outlined,
                      value: store.city.isNotEmpty ? store.city : '-',
                      label: 'Kota',
                    ),
                    Container(width: 1, height: 34, color: AppColors.border),
                    _StoreStat(
                      icon: Icons.set_meal_outlined,
                      value: _isLoading ? '...' : '${_products.length}',
                      label: 'Produk',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ============ DESKRIPSI TOKO ============
          if (store.description.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  radius: AppColors.radiusMd,
                  child: Text(
                    store.description,
                    style: const TextStyle(
                        color: Color(0xFF555B67),
                        height: 1.6,
                        fontSize: 13.5),
                  ),
                ),
              ),
            ),

          // ============ DAFTAR PRODUK ============
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: const Text(
                'Produk dari toko ini',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: _isLoading
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary)),
                    ),
                  )
                : _products.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'Toko ini belum punya produk',
                              style: TextStyle(color: AppColors.textGrey),
                            ),
                          ),
                        ),
                      )
                    : SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.60,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final product = _products[index];
                            return ProductCard(
                              product: product,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductDetailScreen(
                                      product: product,
                                      onAddToCart: widget.onAddToCart,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          childCount: _products.length,
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// Satu kolom statistik pada kartu info toko.
class _StoreStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StoreStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryDark),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}