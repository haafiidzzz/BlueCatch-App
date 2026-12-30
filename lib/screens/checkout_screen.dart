import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/address_service.dart';
import '../services/order_service.dart';
import '../widgets/app_section.dart';
import '../widgets/app_state_view.dart';
import '../widgets/app_status_badge.dart';
import '../widgets/bottom_cta_bar.dart';
import 'address_form_screen.dart';
import 'address_list_screen.dart';

/// Checkout flow organized in flat white sections separated by 8px neutral gaps
/// (Tokopedia checkout clarity + BRImo payment confirmation precision).
class CheckoutScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final double totalPrice;
  final Function(Order order) onOrderPlaced;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.totalPrice,
    required this.onOrderPlaced,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Address? _selectedAddress;
  bool _isLoadingAddress = true;
  String _paymentMethod = 'Transfer Bank';
  bool _isProcessing = false;

  static const List<_PaymentOption> _paymentOptions = [
    _PaymentOption(
      value: 'Transfer Bank',
      title: 'Transfer Bank',
      description: 'Virtual account / transfer rekening bank',
      icon: Icons.account_balance_outlined,
    ),
    _PaymentOption(
      value: 'COD',
      title: 'Bayar di Tempat (COD)',
      description: 'Bayar tunai saat pesanan diterima',
      icon: Icons.payments_outlined,
    ),
    _PaymentOption(
      value: 'Dompet Digital',
      title: 'Dompet Digital',
      description: 'Pembayaran instan melalui e-wallet',
      icon: Icons.account_balance_wallet_outlined,
    ),
  ];

  static const double _shippingCost = 15000;

  double get _grandTotal => widget.totalPrice + _shippingCost;
  int get _totalItemCount => widget.cartItems.length;

  @override
  void initState() {
    super.initState();
    _loadDefaultAddress();
  }

  Future<void> _loadDefaultAddress() async {
    try {
      final addresses = await AddressService.fetchMyAddresses();
      if (!mounted) return;
      setState(() {
        _selectedAddress = addresses.isNotEmpty ? addresses.first : null;
        _isLoadingAddress = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingAddress = false);
    }
  }

  Future<void> _handleChooseAddress() async {
    final result = await Navigator.push<Address>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddressListScreen(selectMode: true),
      ),
    );
    if (result != null && mounted) {
      setState(() => _selectedAddress = result);
    }
  }

  Future<void> _handleAddAddress() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AddressFormScreen()),
    );
    if (saved == true) _loadDefaultAddress();
  }

  Future<void> _submitOrder() async {
    if (_selectedAddress == null) {
      showAppSnackBar(
        context,
        'Pilih atau tambahkan alamat pengiriman dulu',
        isError: true,
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final order = await OrderService.placeOrder(
        cartItems: widget.cartItems,
        subtotal: widget.totalPrice,
        shippingCost: _shippingCost,
        grandTotal: _grandTotal,
        address: _selectedAddress!.formattedForOrder,
        paymentMethod: _paymentMethod,
      );

      if (!mounted) return;
      setState(() => _isProcessing = false);
      _showSuccessDialog(order);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      showAppSnackBar(
        context,
        'Gagal membuat pesanan. Silakan coba lagi.',
        isError: true,
      );
    }
  }

  void _showSuccessDialog(Order order) {
    final shortId = order.id.length >= 8
        ? order.id.substring(0, 8).toUpperCase()
        : order.id.toUpperCase();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.successLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.success,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pesanan Berhasil Dibuat',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pesananmu sedang diproses oleh penjual dan dapat dipantau melalui menu Pesanan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppColors.radiusSm),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  _DialogRow(label: 'Kode Pesanan', value: '#$shortId'),
                  const SizedBox(height: 6),
                  _DialogRow(label: 'Metode', value: order.paymentMethod),
                  const SizedBox(height: 6),
                  _DialogRow(
                    label: 'Total',
                    value: formatRupiah(order.grandTotal),
                    bold: true,
                  ),
                ],
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onOrderPlaced(order);
              },
              child: const Text('Kembali ke Beranda'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Konfirmasi Pesanan'),
      ),
      body: ListView(
        children: [
          // 1. Address band
          AppSection(
            bottomBorder: true,
            padding: EdgeInsets.zero,
            child: InkWell(
              onTap: _selectedAddress != null
                  ? _handleChooseAddress
                  : _handleAddAddress,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.location_on_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Alamat Pengiriman',
                                style: AppTextStyles.sectionTitle,
                              ),
                              if (_selectedAddress != null) ...[
                                const SizedBox(width: 8),
                                AppStatusBadge(
                                  label: _selectedAddress!.label,
                                  color: AppColors.primary,
                                  backgroundColor: AppColors.primaryLight,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_isLoadingAddress)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          else if (_selectedAddress == null)
                            const Text(
                              'Belum ada alamat tersimpan. Ketuk untuk menambahkan alamat pengiriman.',
                              style: TextStyle(
                                color: AppColors.textGrey,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            )
                          else ...[
                            Text(
                              '${_selectedAddress!.recipientName} • ${_selectedAddress!.phone}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _selectedAddress!.shortSummary,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textGrey,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const AppSectionGap(),

          // 2. Order items
          AppSection(
            topBorder: true,
            bottomBorder: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesanan ($_totalItemCount item)',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < widget.cartItems.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 20, color: AppColors.divider),
                  _CheckoutItemRow(item: widget.cartItems[i]),
                ],
                const Divider(height: 24, color: AppColors.divider),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(AppColors.radiusSm),
                      ),
                      child: const Icon(
                        Icons.local_shipping_outlined,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pengiriman Cold Chain',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Estimasi tiba 2–3 hari kerja',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatRupiah(_shippingCost),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        fontFeatures: AppTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const AppSectionGap(),

          // 3. Payment method selection
          AppSection(
            topBorder: true,
            bottomBorder: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Metode Pembayaran',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 10),
                const AppBanner(
                  message:
                      'Pilihan pembayaran bersifat simulasi pada prototype ini.',
                ),
                const SizedBox(height: 12),
                for (final option in _paymentOptions) ...[
                  _PaymentOptionTile(
                    option: option,
                    selected: _paymentMethod == option.value,
                    onTap: () => setState(() => _paymentMethod = option.value),
                  ),
                  if (option != _paymentOptions.last)
                    const SizedBox(height: 8),
                ],
              ],
            ),
          ),

          const AppSectionGap(),

          // 4. Cost breakdown
          AppSection(
            topBorder: true,
            bottomBorder: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rincian Pembayaran',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 12),
                _PriceRow(
                  label: 'Subtotal ($_totalItemCount produk)',
                  value: widget.totalPrice,
                ),
                const SizedBox(height: 8),
                _PriceRow(
                  label: 'Ongkos Kirim',
                  value: _shippingCost,
                ),
                const Divider(height: 24, color: AppColors.divider),
                _PriceRow(
                  label: 'Total Tagihan',
                  value: _grandTotal,
                  isBold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: BottomCtaBar(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Tagihan', style: AppTextStyles.caption),
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(_grandTotal),
                    style: AppTextStyles.priceMd,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _submitOrder,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Buat Pesanan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutItemRow extends StatelessWidget {
  final CartItem item;

  const _CheckoutItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppColors.radiusSm),
          child: Image.network(
            product.imageUrl,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 56,
              height: 56,
              color: AppColors.primaryLight,
              child: const Icon(
                Icons.set_meal_outlined,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${formatKg(item.quantityKg)} kg × ${formatRupiah(product.finalPrice)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textGrey,
                  fontFeatures: AppTextStyles.tabular,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          formatRupiah(item.subtotal),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
            fontFeatures: AppTextStyles.tabular,
          ),
        ),
      ],
    );
  }
}

class _PaymentOption {
  final String value;
  final String title;
  final String description;
  final IconData icon;

  const _PaymentOption({
    required this.value,
    required this.title,
    required this.description,
    required this.icon,
  });
}

class _PaymentOptionTile extends StatelessWidget {
  final _PaymentOption option;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryLight : AppColors.surface,
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppColors.radiusMd),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: selected ? AppColors.surface : AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppColors.radiusSm),
                ),
                child: Icon(
                  option.icon,
                  size: 18,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color:
                            selected ? AppColors.primaryDark : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      option.description,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? AppColors.primary : AppColors.borderStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;

  const _PriceRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 14 : 13,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            color: isBold ? AppColors.textDark : AppColors.textSecondary,
          ),
        ),
        Text(
          formatRupiah(value),
          style: TextStyle(
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: isBold ? AppColors.primaryDark : AppColors.textDark,
            fontFeatures: AppTextStyles.tabular,
          ),
        ),
      ],
    );
  }
}

class _DialogRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _DialogRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.caption),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: bold ? AppColors.primaryDark : AppColors.textDark,
            fontFeatures: AppTextStyles.tabular,
          ),
        ),
      ],
    );
  }
}
