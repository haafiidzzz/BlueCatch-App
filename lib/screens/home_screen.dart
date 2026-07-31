import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/store.dart';
import '../services/product_service.dart';
import '../services/order_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import 'store_screen.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'profile_screen.dart';
import 'order_history_screen.dart';
import 'analytics_screen.dart';
import 'announcements_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  final List<CartItem> _cart = [];
  final TextEditingController _searchController = TextEditingController();

  // State untuk data produk dari Supabase
  List<Product> _allProducts = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Jumlah info/pengumuman dari pihak BlueCatch yang belum dibaca.
  // Diset ulang ke 0 setelah user membuka halaman Info & Update.
  int _unreadAnnouncements = Announcement.unreadCount;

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

  // Mengambil produk dari Supabase. Dipanggil saat pertama kali halaman
  // dibuka, dan juga saat user melakukan pull-to-refresh.
  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final products = await ProductService.fetchAllProducts();
      setState(() {
        _allProducts = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat produk. Cek koneksi internet kamu.';
        _isLoading = false;
      });
    }
  }

  void _addToCart(Product product, double qty) {
    setState(() {
      final existingIndex =
          _cart.indexWhere((item) => item.product.id == product.id);
      if (existingIndex >= 0) {
        _cart[existingIndex].quantityKg += qty;
      } else {
        _cart.add(CartItem(product: product, quantityKg: qty));
      }
    });
  }

  // Hapus hanya item yang tadi dipilih & sudah berhasil di-checkout,
  // biar item lain yang belum dicentang tetap ada di keranjang.
  void _removeCheckedOutItems(List<CartItem> items) {
    final orderedProductIds = items.map((i) => i.product.id).toSet();
    setState(() => _cart.removeWhere((i) => orderedProductIds.contains(i.product.id)));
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
            final selectedTotal = selectedItems.fold<double>(0, (sum, item) => sum + item.subtotal);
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

  void _openStore(Store store) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoreScreen(store: store, onAddToCart: _addToCart),
      ),
    );
  }

  Future<void> _openAnnouncements() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnnouncementsScreen()),
    );
    // Anggap semua sudah "dibaca" begitu user kembali dari halaman ini.
    if (mounted) setState(() => _unreadAnnouncements = 0);
  }

  void _openAnalytics() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  // Membuka riwayat/tracking pesanan langsung dari home, tanpa harus
  // melalui halaman profil terlebih dahulu.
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
      Navigator.pop(context); // tutup loading dialog

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderHistoryScreen(orders: orders),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // tutup loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Gagal memuat pesanan. Cek koneksi internet kamu.')),
      );
    }
  }

  int get _totalCartItems => _cart.length;

  List<String> get _categories => extractCategories(_allProducts);

  List<Product> get _filteredProducts {
    var list = _allProducts;

    if (_selectedCategory != 'Semua') {
      list = list.where((p) => p.category == _selectedCategory).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      list = list.where((p) => p.name.toLowerCase().contains(query)).toList();
    }

    return list;
  }

  // Produk yang lagi diskon dari hasil yang sedang tampil (mengikuti
  // filter kategori/pencarian aktif), diurutkan dari diskon terbesar.
  List<Product> get _discountedProducts {
    final discounted = _filteredProducts.where((p) => p.hasDiscount).toList();
    discounted.sort((a, b) => b.discountPercent!.compareTo(a.discountPercent!));
    return discounted;
  }

  // Toko unik dari seluruh produk yang ada, diurutkan dari rating
  // tertinggi, buat ditampilkan sebagai rekomendasi toko.
  List<Store> get _recommendedStores {
    final seen = <String>{};
    final stores = <Store>[];
    for (final product in _allProducts) {
      final store = product.store;
      if (store != null && seen.add(store.id)) {
        stores.add(store);
      }
    }
    stores.sort((a, b) => b.rating.compareTo(a.rating));
    return stores.take(8).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProducts,
          color: AppColors.primary,
          child: _buildBody(),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ================= HEADER (logo + keranjang) =================
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/images/logo_full.png',
                height: 40,
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Tombol info/pengumuman dari pihak BlueCatch, dengan badge unread
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  boxShadow: AppColors.shadowFloating,
                ),
                child: IconButton(
                  icon: const Icon(Icons.campaign_outlined,
                      color: AppColors.textDark, size: 22),
                  tooltip: 'Info & Update',
                  onPressed: _openAnnouncements,
                ),
              ),
              if (_unreadAnnouncements > 0)
                Positioned(
                  top: -4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_unreadAnnouncements',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
          // Tombol keranjang dengan badge jumlah item
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  boxShadow: AppColors.shadowFloating,
                ),
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined,
                      color: AppColors.textDark, size: 22),
                  onPressed: _openCart,
                ),
              ),
              if (_totalCartItems > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_totalCartItems',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= BANNER PROMO =================
  Widget _buildPromoBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Ornamen lingkaran dekoratif di kanan
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: -40,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hasil Laut Segar,\nLangsung dari Nelayan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Kualitas terjamin, harga bersaing',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Gratis Ongkir',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sailing, color: Colors.white, size: 28),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= SEARCH BAR =================
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Mau cari ikan apa nie?',
          hintStyle:
              const TextStyle(color: AppColors.textGrey, fontSize: 13),
          prefixIcon:
              const Icon(Icons.search, color: AppColors.textGrey, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close,
                      color: AppColors.textGrey, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  // ================= DISKON SPESIAL (strip horizontal) =================
  Widget _buildDiscountSection() {
    final products = _discountedProducts.take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.local_fire_department, color: AppColors.danger, size: 18),
              const SizedBox(width: 6),
              const Text(
                'Diskon Spesial',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 246,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = products[index];
              return SizedBox(
                width: 156,
                child: ProductCard(
                  product: product,
                  onTap: () => _openProductDetail(product),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= TOKO REKOMENDASI (strip horizontal) =================
  Widget _buildStoreSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Toko Rekomendasi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _recommendedStores.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final store = _recommendedStores[index];
              return _StoreCard(store: store, onTap: () => _openStore(store));
            },
          ),
        ),
      ],
    );
  }

  // ================= BOTTOM NAVIGATION =================
  Widget _buildBottomNav() {
    return AppBottomNav(
      activeIndex: 0,
      items: [
        AppBottomNavItem(icon: Icons.home_rounded, label: 'Beranda', onTap: () {}),
        AppBottomNavItem(icon: Icons.insights_outlined, label: 'Analitik', onTap: _openAnalytics),
        AppBottomNavItem(
            icon: Icons.receipt_long_outlined, label: 'Pesanan', onTap: _openOrderTracking),
        AppBottomNavItem(icon: Icons.person_outline_rounded, label: 'Profil', onTap: _openProfile),
      ],
    );
  }

  // Membangun isi body sesuai kondisi: loading, error, atau data siap.
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (_errorMessage != null) {
      return ListView(
        children: [
          const SizedBox(height: 100),
          const Icon(Icons.wifi_off, size: 56, color: AppColors.border),
          const SizedBox(height: 12),
          Center(
            child: Text(_errorMessage!,
                style: const TextStyle(color: AppColors.textGrey)),
          ),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton(
              onPressed: _loadProducts,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Coba Lagi'),
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverToBoxAdapter(child: _buildSearchBar()),
        SliverToBoxAdapter(child: _buildPromoBanner()),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Builder(
              builder: (context) {
                // Kategori dari database + "Bahan Jadi" (tampilan saja,
                // otomatis hilang duplikatnya kalau sudah ada di database).
                final displayCategories = [
                  ..._categories,
                  if (!_categories.contains('Bahan Jadi')) 'Bahan Jadi',
                ];

                return GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.78,
                  children: displayCategories.map((cat) {
                    return CategoryChip(
                      label: cat,
                      isSelected: _selectedCategory == cat,
                      onTap: () => setState(() => _selectedCategory = cat),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ),

        if (_discountedProducts.isNotEmpty) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          SliverToBoxAdapter(child: _buildDiscountSection()),
        ],

        if (_recommendedStores.isNotEmpty) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          SliverToBoxAdapter(child: _buildStoreSection()),
        ],

        const SliverToBoxAdapter(child: SizedBox(height: 18)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _searchQuery.isNotEmpty
                  ? 'Hasil pencarian "$_searchQuery"'
                  : (_selectedCategory == 'Semua'
                      ? 'Semua Produk'
                      : 'Kategori: $_selectedCategory'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (_filteredProducts.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: const [
                  Icon(Icons.search_off, size: 56, color: AppColors.border),
                  SizedBox(height: 12),
                  Text('Produk tidak ditemukan',
                      style: TextStyle(color: AppColors.textGrey)),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.60,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final product = _filteredProducts[index];
                  return ProductCard(
                    product: product,
                    onTap: () => _openProductDetail(product),
                  );
                },
                childCount: _filteredProducts.length,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

// Kartu toko pada strip "Toko Rekomendasi".
class _StoreCard extends StatelessWidget {
  final Store store;
  final VoidCallback onTap;

  const _StoreCard({required this.store, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        radius: AppColors.radiusMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.primaryLight,
              backgroundImage: store.logoUrl.isNotEmpty ? NetworkImage(store.logoUrl) : null,
              child: store.logoUrl.isEmpty
                  ? const Icon(Icons.storefront, color: AppColors.primaryDark, size: 22)
                  : null,
            ),
            const SizedBox(height: 8),
            Text(
              store.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star, size: 12, color: AppColors.amber),
                const SizedBox(width: 2),
                Text(store.rating.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
