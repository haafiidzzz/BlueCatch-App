import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/product.dart';
import '../models/store.dart';
import '../services/product_service.dart';
import '../widgets/app_section.dart';
import '../widgets/app_skeleton.dart';
import '../widgets/app_state_view.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

/// Store profile page with BRImo-inspired deep navy header and clean product grid.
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
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final products = await ProductService.fetchProductsByStore(
        widget.store.id,
      );
      if (!mounted) return;
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat produk toko.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadProducts,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Deep marine navy app bar
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: const Border(),
              iconTheme: const IconThemeData(color: Colors.white),
              title: Text(
                store.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            // Store identity block
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: AppColors.brandHeaderGradient,
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.white,
                              backgroundImage: store.logoUrl.isNotEmpty
                                  ? NetworkImage(store.logoUrl)
                                  : null,
                              child: store.logoUrl.isEmpty
                                  ? const Icon(
                                      Icons.storefront_rounded,
                                      color: AppColors.primary,
                                      size: 26,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 16,
                                      color: Color(0xFF7FD1FF),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        store.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  store.city.isNotEmpty
                                      ? 'Mitra Resmi • ${store.city}'
                                      : 'Mitra Resmi BlueCatch',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Clean 3-stat strip
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.divider),
                        ),
                      ),
                      child: Row(
                        children: [
                          _StoreStat(
                            value: store.rating.toStringAsFixed(1),
                            label: 'Rating Toko',
                            icon: Icons.star_rounded,
                            iconColor: AppColors.amber,
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: AppColors.divider,
                          ),
                          _StoreStat(
                            value: store.city.isNotEmpty ? store.city : '-',
                            label: 'Kota Asal',
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: AppColors.divider,
                          ),
                          _StoreStat(
                            value: _isLoading ? '-' : '${_products.length}',
                            label: 'Produk',
                          ),
                        ],
                      ),
                    ),

                    if (store.description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          store.description,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.55,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: AppSectionGap()),

            // Store products section
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Produk Toko',
                          style: AppTextStyles.sectionTitle,
                        ),
                        const Spacer(),
                        if (!_isLoading && _errorMessage == null)
                          Text(
                            '${_products.length} item',
                            style: AppTextStyles.caption,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_isLoading)
                      const ProductGridSkeleton(itemCount: 4)
                    else if (_errorMessage != null)
                      AppStateView.error(
                        title: _errorMessage!,
                        onAction: _loadProducts,
                      )
                    else if (_products.isEmpty)
                      const AppStateView(
                        icon: Icons.inventory_2_outlined,
                        title: 'Belum ada produk',
                        message: 'Toko ini belum menambahkan produk ke katalog.',
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.59,
                        ),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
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
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreStat extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final Color? iconColor;

  const _StoreStat({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: iconColor ?? AppColors.primary),
                const SizedBox(width: 3),
              ],
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: AppColors.textDark,
                    fontFeatures: AppTextStyles.tabular,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
