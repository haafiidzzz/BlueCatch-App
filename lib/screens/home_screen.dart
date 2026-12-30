import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_theme.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../services/product_service.dart';
import '../services/order_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_section.dart';
import '../widgets/app_skeleton.dart';
import '../widgets/app_state_view.dart';
import '../widgets/category_chip.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'profile_screen.dart';
import 'order_history_screen.dart';
import 'promo_screen.dart';
import 'address_list_screen.dart';

enum _ProductSort { defaultOrder, discountOnly, highestRating, lowestPrice }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _activeTab = 0; // Beranda, Promo, Pesanan, Profil
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  _ProductSort _selectedSort = _ProductSort.defaultOrder;
  final List<CartItem> _cart = [];
  final TextEditingController _searchController = TextEditingController();

  List<Product> _allProducts = [];
  List<Order> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final products = await ProductService.fetchAllProducts();
      if (!mounted) return;
      setState(() {
        _allProducts = products;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat produk. Periksa koneksi internet kamu.';
        _isLoading = false;
      });
    }
  }

  void _addToCart(Product product, double qty) {
    setState(() {
      final existingIndex = _cart.indexWhere(
        (item) => item.product.id == product.id,
      );
      if (existingIndex >= 0) {
        _cart[existingIndex].quantityKg += qty;
      } else {
        _cart.add(CartItem(product: product, quantityKg: qty));
      }
    });
  }

  void _removeCheckedOutItems(List<CartItem> items) {
    final orderedProductIds = items.map((i) => i.product.id).toSet();
    setState(
      () => _cart.removeWhere((i) => orderedProductIds.contains(i.product.id)),
    );
  }

  void _removeFromCart(int index) {
    setState(() => _cart.removeAt(index));
  }

  void _updateCartQty(int index, double newQty) {
    setState(() => _cart[index].quantityKg = newQty);
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          cartItems: _cart,
          onRemove: (index) {
            _removeFromCart(index);
            Navigator.pop(context);
            _openCart();
          },
          onUpdateQty: (index, qty) {
            _updateCartQty(index, qty);
            Navigator.pop(context);
            _openCart();
          },
          onCheckout: (selectedItems) {
            final selectedTotal = selectedItems.fold<double>(
              0,
              (sum, item) => sum + item.subtotal,
            );
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CheckoutScreen(
                  cartItems: selectedItems,
                  totalPrice: selectedTotal,
                  onOrderPlaced: (order) {
                    _removeCheckedOutItems(selectedItems);
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          product: product,
          onAddToCart: _addToCart,
          onBuyNow: (product, qty) {
            _addToCart(product, qty);
            Navigator.pop(context);
            _openCart();
          },
        ),
      ),
    );
  }

  void _openProfile() {
    setState(() => _activeTab = 3);
  }

  Future<void> _openOrderTracking() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final orders = await OrderService.fetchMyOrders();
      if (!mounted) return;
      Navigator.pop(context);

      setState(() {
        _orders = orders;
        _activeTab = 2;
      });
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(context);
      showAppSnackBar(
        context,
        'Gagal memuat pesanan. Periksa koneksi internet kamu.',
        isError: true,
      );
    }
  }

  int get _totalCartItems => _cart.length;

  int get _promoCount => _allProducts.where((p) => p.hasDiscount).length;

  int get _storeCount =>
      _allProducts.map((p) => p.storeId).toSet().length;

  List<String> get _categories => extractCategories(_allProducts);

  List<Product> get _filteredProducts {
    var list = [..._allProducts];

    if (_selectedCategory != 'Semua') {
      list = list.where((p) => p.category == _selectedCategory).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      list = list
          .where(
            (p) =>
                p.name.toLowerCase().contains(query) ||
                p.origin.toLowerCase().contains(query) ||
                p.category.toLowerCase().contains(query) ||
                (p.store?.name.toLowerCase().contains(query) ?? false),
          )
          .toList();
    }

    switch (_selectedSort) {
      case _ProductSort.discountOnly:
        list = list.where((p) => p.hasDiscount).toList();
        list.sort(
          (a, b) => (b.discountPercent ?? 0).compareTo(a.discountPercent ?? 0),
        );
        break;
      case _ProductSort.highestRating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case _ProductSort.lowestPrice:
        list.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
        break;
      case _ProductSort.defaultOrder:
        break;
    }

    return list;
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = 'Semua';
      _selectedSort = _ProductSort.defaultOrder;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(
        index: _activeTab,
        children: [
          RefreshIndicator(
            onRefresh: _loadProducts,
            color: AppColors.primary,
            child: _buildBody(),
          ),
          PromoScreen(
            products: _allProducts,
            isLoading: _isLoading,
            onRefresh: _loadProducts,
            onTapProduct: _openProductDetail,
            cartCount: _totalCartItems,
            onOpenCart: _openCart,
          ),
          OrderHistoryScreen(orders: _orders),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const HomeLoadingSkeleton();
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          AppStateView.error(
            title: 'Tidak dapat memuat katalog',
            message: _errorMessage,
            onAction: _loadProducts,
          ),
        ],
      );
    }

    final products = _filteredProducts;
    final hasActiveFilter = _searchQuery.isNotEmpty ||
        _selectedCategory != 'Semua' ||
        _selectedSort != _ProductSort.defaultOrder;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // Ocean-blue location and search header inspired by the reference.
        SliverPersistentHeader(
          pinned: true,
          delegate: _HomeHeaderDelegate(
            searchController: _searchController,
            searchQuery: _searchQuery,
            cartCount: _totalCartItems,
            topInset: MediaQuery.paddingOf(context).top,
            onSearchChanged: (value) => setState(() => _searchQuery = value),
            onClearSearch: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
            onOpenCart: _openCart,
            onTapLocation: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddressListScreen()),
            ),
            onTapFilter: () => setState(() {
              _selectedSort = _selectedSort == _ProductSort.discountOnly
                  ? _ProductSort.defaultOrder
                  : _ProductSort.discountOnly;
            }),
          ),
        ),

        // Discovery banner and compact catalog summary.
        if (_searchQuery.isEmpty)
          SliverToBoxAdapter(
            child: AppSection(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              bottomBorder: true,
              child: Column(
                children: [
                  _HomePromoBanner(
                    promoCount: _promoCount,
                    onTap: () => setState(() {
                      _selectedCategory = 'Semua';
                      _selectedSort = _ProductSort.discountOnly;
                    }),
                  ),
                  const SizedBox(height: 18),
                  _FreshnessSummaryCard(
                    productCount: _allProducts.length,
                    promoCount: _promoCount,
                    storeCount: _storeCount,
                    onTapPromo: () => setState(() {
                      _selectedCategory = 'Semua';
                      _selectedSort = _ProductSort.discountOnly;
                    }),
                  ),
                ],
              ),
            ),
          ),

        // Category grid section
        if (_categories.length > 1)
          SliverToBoxAdapter(
            child: AppSection(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              bottomBorder: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Kategori Hasil Laut',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const Spacer(),
                      if (_selectedCategory != 'Semua')
                        GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategory = 'Semua'),
                          child: const Text(
                            'Lihat semua',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 88,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        return SizedBox(
                          width: 66,
                          child: CategoryChip(
                            label: category,
                            isSelected: _selectedCategory == category,
                            onTap: () =>
                                setState(() => _selectedCategory = category),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SliverToBoxAdapter(child: AppSectionGap()),

        // Product catalog header + sort pills
        SliverToBoxAdapter(
          child: Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        _searchQuery.isNotEmpty
                            ? 'Hasil "$_searchQuery"'
                            : _selectedSort == _ProductSort.discountOnly
                                ? 'Flash Sale'
                                : (_selectedCategory == 'Semua'
                                    ? 'Rekomendasi untukmu'
                                    : _selectedCategory),
                        style: AppTextStyles.sectionTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${products.length} produk',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _SortPill(
                        label: 'Semua',
                        selected: _selectedSort == _ProductSort.defaultOrder,
                        onTap: () => setState(
                          () => _selectedSort = _ProductSort.defaultOrder,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SortPill(
                        label: _promoCount > 0 ? 'Promo ($_promoCount)' : 'Promo',
                        selected: _selectedSort == _ProductSort.discountOnly,
                        onTap: () => setState(
                          () => _selectedSort = _ProductSort.discountOnly,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SortPill(
                        label: 'Terlaris',
                        selected: _selectedSort == _ProductSort.highestRating,
                        onTap: () => setState(
                          () => _selectedSort = _ProductSort.highestRating,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SortPill(
                        label: 'Harga Terendah',
                        selected: _selectedSort == _ProductSort.lowestPrice,
                        onTap: () => setState(
                          () => _selectedSort = _ProductSort.lowestPrice,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Product grid or empty state
        if (products.isEmpty)
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              child: AppStateView(
                icon: Icons.search_off_rounded,
                title: 'Produk tidak ditemukan',
                message: 'Coba ubah kata kunci pencarian atau pilih kategori lain.',
                actionLabel: hasActiveFilter ? 'Reset Filter' : null,
                onAction: hasActiveFilter ? _resetFilters : null,
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: _MasonryProductGrid(
                products: products,
                onTapProduct: _openProductDetail,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return AppBottomNav(
      activeIndex: _activeTab,
      items: [
        AppBottomNavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          label: 'Beranda',
          onTap: () => setState(() => _activeTab = 0),
        ),
        AppBottomNavItem(
          icon: Icons.local_offer_outlined,
          activeIcon: Icons.local_offer_rounded,
          label: 'Promo',
          onTap: () => setState(() => _activeTab = 1),
        ),
        AppBottomNavItem(
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long_rounded,
          label: 'Pesanan',
          onTap: _openOrderTracking,
        ),
        AppBottomNavItem(
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          label: 'Profil',
          onTap: _openProfile,
        ),
      ],
    );
  }
}

class _MasonryProductGrid extends StatelessWidget {
  final List<Product> products;
  final ValueChanged<Product> onTapProduct;

  const _MasonryProductGrid({
    required this.products,
    required this.onTapProduct,
  });

  static const _heightFactors = [1.48, 1.74, 1.56, 1.82, 1.62, 1.70];
  static const _photoRatios = [1.42, 1.05, 1.28, 1.0, 1.2, 1.1];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        final columns = <List<int>>[[], []];
        final columnHeights = [0.0, 0.0];

        for (var index = 0; index < products.length; index++) {
          final height = cardWidth * _heightFactors[index % _heightFactors.length];
          final columnIndex = columnHeights[0] <= columnHeights[1] ? 0 : 1;
          columns[columnIndex].add(index);
          columnHeights[columnIndex] += height + 12;
        }

        Widget buildColumn(List<int> indices) {
          return Column(
            children: [
              for (var itemIndex = 0; itemIndex < indices.length; itemIndex++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: itemIndex == indices.length - 1 ? 0 : 12,
                  ),
                  child: SizedBox(
                    height: cardWidth *
                        _heightFactors[indices[itemIndex] % _heightFactors.length],
                    child: ProductCard(
                      product: products[indices[itemIndex]],
                      photoAspectRatio: _photoRatios[
                        indices[itemIndex] % _photoRatios.length
                      ],
                      onTap: () => onTapProduct(products[indices[itemIndex]]),
                    ),
                  ),
                ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: buildColumn(columns[0])),
            const SizedBox(width: 12),
            Expanded(child: buildColumn(columns[1])),
          ],
        );
      },
    );
  }
}

class _HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TextEditingController searchController;
  final String searchQuery;
  final int cartCount;
  final double topInset;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onOpenCart;
  final VoidCallback onTapLocation;
  final VoidCallback onTapFilter;

  const _HomeHeaderDelegate({
    required this.searchController,
    required this.searchQuery,
    required this.cartCount,
    required this.topInset,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onOpenCart,
    required this.onTapLocation,
    required this.onTapFilter,
  });

  @override
  double get minExtent => 180 + topInset;

  @override
  double get maxExtent => 180 + topInset;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.deepOceanGradient,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppColors.radiusXl),
          ),
          boxShadow: AppColors.shadowFloating,
        ),
        padding: EdgeInsets.fromLTRB(18, topInset + 8, 16, 12),
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onTapLocation,
                  borderRadius: BorderRadius.circular(AppColors.radiusSm),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.location_on_rounded, color: AppColors.accent, size: 18),
                        SizedBox(width: 5),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Lokasi pengiriman', style: TextStyle(color: Colors.white70, fontSize: 10)),
                              Text('Pilih alamat kamu', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 17),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(AppColors.radiusPill)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.ac_unit_rounded, color: Color(0xFF8CE6EC), size: 13),
                  SizedBox(width: 4),
                  Text('Cold Chain', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                ]),
              ),
              const SizedBox(width: 8),
              _CartIconButton(count: cartCount, onTap: onOpenCart),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onChanged: onSearchChanged,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textDark,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Cari ikan, udang, asal, atau toko...',
                hintStyle: const TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textGrey,
                  size: 20,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textGrey,
                          size: 18,
                        ),
                        onPressed: onClearSearch,
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 0,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.4,
                  ),
                ),
              ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(AppColors.radiusMd),
                child: InkWell(
                  onTap: onTapFilter,
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  child: const SizedBox(width: 42, height: 42, child: Icon(Icons.tune_rounded, color: Colors.white, size: 20)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _HeaderBenefit(
                icon: Icons.set_meal_outlined,
                label: 'Hasil laut segar',
              ),
              _HeaderBenefit(
                icon: Icons.local_offer_outlined,
                label: 'Promo harian',
              ),
              _HeaderBenefit(
                icon: Icons.ac_unit_rounded,
                label: 'Kirim dingin',
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _HomeHeaderDelegate oldDelegate) {
    return oldDelegate.searchQuery != searchQuery ||
        oldDelegate.cartCount != cartCount;
  }
}

class _HeaderBenefit extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeaderBenefit({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF9BEAF0)),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartIconButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _CartIconButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(AppColors.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppColors.radiusSm),
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.textDark,
                size: 20,
              ),
              if (count > 0)
                Positioned(
                  top: -5,
                  right: -5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    constraints: const BoxConstraints(minWidth: 18),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(AppColors.radiusPill),
                      border: Border.all(color: AppColors.surface, width: 1.5),
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppTextStyles.tabular,
                      ),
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

class _HomePromoBanner extends StatelessWidget {
  final int promoCount;
  final VoidCallback onTap;

  const _HomePromoBanner({required this.promoCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppColors.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
        child: Container(
          width: double.infinity,
          height: 142,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: AppColors.promoAccentGradient,
            borderRadius: BorderRadius.circular(AppColors.radiusLg),
            boxShadow: AppColors.shadowCard,
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -30,
                child: Icon(
                  Icons.waves_rounded,
                  size: 175,
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
              Positioned(
                right: 15,
                bottom: 7,
                child: Icon(
                  Icons.set_meal_rounded,
                  size: 105,
                  color: Colors.white.withValues(alpha: 0.20),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 15, 120, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(AppColors.radiusPill),
                      ),
                      child: const Text(
                        'PILIHAN LAUT SEGAR',
                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Segarnya langsung\ndari pesisir',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, height: 1.12),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      promoCount > 0
                          ? '$promoCount penawaran spesial menanti'
                          : 'Jelajahi hasil laut pilihan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.86), fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 13,
                bottom: 13,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact BRImo-inspired marine status & catalog summary card.
class _FreshnessSummaryCard extends StatelessWidget {
  final int productCount;
  final int promoCount;
  final int storeCount;
  final VoidCallback? onTapPromo;

  const _FreshnessSummaryCard({
    required this.productCount,
    required this.promoCount,
    required this.storeCount,
    this.onTapPromo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: AppColors.brandHeaderGradient,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              value: '$productCount',
              label: 'Produk Segar',
            ),
          ),
          _verticalDivider(),
          Expanded(
            child: _SummaryMetric(
              value: '$storeCount',
              label: 'Mitra Toko',
            ),
          ),
          _verticalDivider(),
          Expanded(
            child: InkWell(
              onTap: onTapPromo,
              borderRadius: BorderRadius.circular(AppColors.radiusSm),
              child: _SummaryMetric(
                value: '$promoCount',
                label: 'Promo Aktif',
                highlight: promoCount > 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white.withValues(alpha: 0.18),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String value;
  final String label;
  final bool highlight;

  const _SummaryMetric({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            color: highlight ? const Color(0xFFFFD67A) : Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            fontFeatures: AppTextStyles.tabular,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SortPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusPill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(AppColors.radiusPill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
