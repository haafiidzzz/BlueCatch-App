import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_theme.dart';
import '../models/product.dart';
import '../widgets/app_section.dart';
import '../widgets/app_skeleton.dart';
import '../widgets/app_state_view.dart';
import '../widgets/app_status_badge.dart';
import '../widgets/product_card.dart';

/// Promo & Voucher prototype tab displaying copyable sample vouchers and
/// live discounted products pulled from the active catalog.
class PromoScreen extends StatelessWidget {
  final List<Product> products;
  final bool isLoading;
  final VoidCallback onRefresh;
  final ValueChanged<Product> onTapProduct;
  final int cartCount;
  final VoidCallback onOpenCart;

  const PromoScreen({
    super.key,
    required this.products,
    required this.isLoading,
    required this.onRefresh,
    required this.onTapProduct,
    required this.cartCount,
    required this.onOpenCart,
  });

  static const List<_VoucherItem> _vouchers = [
    _VoucherItem(
      code: 'FRESH20',
      title: 'Diskon 20% Segar',
      subtitle: 'Min. belanja Rp100.000',
      tag: 'Terbatas',
    ),
    _VoucherItem(
      code: 'ONGKIR10K',
      title: 'Potongan Ongkir',
      subtitle: 'Hemat Rp10.000 kirim dingin',
      tag: 'Gratis Ongkir',
    ),
    _VoucherItem(
      code: 'LAUTSEGAR',
      title: 'Cashback Rp15.000',
      subtitle: 'Khusus pesanan pertama',
      tag: 'Pengguna Baru',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final promoProducts = products.where((p) => p.hasDiscount).toList()
      ..sort(
        (a, b) => (b.discountPercent ?? 0).compareTo(a.discountPercent ?? 0),
      );

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Promo & Voucher'),
        actions: [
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
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => onRefresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            // Hero promo strip
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppColors.brandHeaderGradient,
              ),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppColors.radiusSm),
                    ),
                    child: const Icon(
                      Icons.local_offer_rounded,
                      color: Color(0xFFFFD67A),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Penawaran Hari Ini',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${promoProducts.length} produk sedang diskon • Salin voucher di bawah',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Voucher horizontal list
            AppSection(
              bottomBorder: true,
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text(
                          'Voucher Belanja',
                          style: AppTextStyles.sectionTitle,
                        ),
                        Spacer(),
                        Text(
                          'Pilihan untukmu',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 108,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _vouchers.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) => _VoucherCard(
                        voucher: _vouchers[index],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const AppSectionGap(),

            // Discounted products section
            AppSection(
              topBorder: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Produk Diskon Terbaik',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const Spacer(),
                      if (!isLoading)
                        Text(
                          '${promoProducts.length} produk',
                          style: AppTextStyles.caption,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (isLoading)
                    const ProductGridSkeleton(itemCount: 4)
                  else if (promoProducts.isEmpty)
                    const AppStateView(
                      icon: Icons.local_offer_outlined,
                      title: 'Belum ada produk promo',
                      message: 'Cek kembali nanti untuk penawaran segar berikutnya.',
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
                      itemCount: promoProducts.length,
                      itemBuilder: (context, index) {
                        final product = promoProducts[index];
                        return ProductCard(
                          product: product,
                          onTap: () => onTapProduct(product),
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _VoucherItem {
  final String code;
  final String title;
  final String subtitle;
  final String tag;

  const _VoucherItem({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.tag,
  });
}

class _VoucherCard extends StatelessWidget {
  final _VoucherItem voucher;

  const _VoucherCard({required this.voucher});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 224,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppStatusBadge(
                label: voucher.tag,
                color: AppColors.primary,
                backgroundColor: AppColors.primaryLight,
              ),
              const Spacer(),
              const Icon(
                Icons.confirmation_number_outlined,
                size: 16,
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            voucher.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          Text(
            voucher.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption,
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  voucher.code,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.primaryDark,
                    fontFeatures: AppTextStyles.tabular,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: voucher.code));
                  showAppSnackBar(
                    context,
                    'Kode voucher "${voucher.code}" berhasil disalin',
                    isSuccess: true,
                    duration: const Duration(seconds: 2),
                  );
                },
                borderRadius: BorderRadius.circular(AppColors.radiusXs),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppColors.radiusXs),
                  ),
                  child: const Text(
                    'Salin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
