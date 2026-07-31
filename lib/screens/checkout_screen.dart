import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/address.dart';
import '../services/order_service.dart';
import '../services/address_service.dart';
import '../widgets/app_card.dart';
import '../widgets/bottom_cta_bar.dart';
import 'address_list_screen.dart';
import 'address_form_screen.dart';

// Halaman checkout: pilih alamat tersimpan, pilih metode pembayaran,
// lalu konfirmasi pesanan.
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
      description: 'Transfer manual lewat rekening bank',
      icon: Icons.account_balance_outlined,
    ),
    _PaymentOption(
      value: 'COD',
      title: 'Bayar di Tempat',
      description: 'Bayar tunai saat pesanan tiba',
      icon: Icons.payments_outlined,
    ),
    _PaymentOption(
      value: 'E-Wallet',
      title: 'E-Wallet',
      description: 'Bayar via dompet digital',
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

  // Ambil alamat utama user (kalau ada) supaya langsung terisi
  // tanpa perlu user pilih manual tiap checkout.
  Future<void> _loadDefaultAddress() async {
    try {
      final addresses = await AddressService.fetchMyAddresses();
      if (!mounted) return;
      setState(() {
        _selectedAddress = addresses.isNotEmpty ? addresses.first : null;
        _isLoadingAddress = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingAddress = false);
    }
  }

  Future<void> _handleChooseAddress() async {
    final result = await Navigator.push<Address>(
      context,
      MaterialPageRoute(builder: (context) => const AddressListScreen(selectMode: true)),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih atau tambahkan alamat pengiriman dulu')),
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
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuat pesanan. Coba lagi.')),
      );
    }
  }

  void _showSuccessDialog(Order order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: AppColors.primary, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pesanan Berhasil!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pesananmu sedang diproses dan akan segera dikirim.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radiusPill)),
              ),
              onPressed: () {
                Navigator.pop(context);
                widget.onOrderPlaced(order);
              },
              child: const Text('Selesai'),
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
        title: const Text(
          'Checkout',
          style: TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ============ ALAMAT PENGIRIMAN ============
          AppCard(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _selectedAddress != null ? _handleChooseAddress : _handleAddAddress,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.location_on_outlined, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Alamat Pengiriman',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                        const SizedBox(height: 8),
                        if (_isLoadingAddress)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                            ),
                          )
                        else if (_selectedAddress == null)
                          const Text(
                            'Kamu belum punya alamat tersimpan. Ketuk untuk menambahkan.',
                            style: TextStyle(color: AppColors.textGrey, fontSize: 12.5),
                          )
                        else ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _selectedAddress!.label,
                                  style: const TextStyle(
                                      color: AppColors.primaryDark, fontSize: 10.5, fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _selectedAddress!.shortSummary,
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.textDark, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 13, color: AppColors.textGrey),
                              const SizedBox(width: 4),
                              Text(_selectedAddress!.recipientName,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                              const SizedBox(width: 10),
                              const Icon(Icons.phone_outlined, size: 13, color: AppColors.textGrey),
                              const SizedBox(width: 4),
                              Text(_selectedAddress!.phone,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textGrey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ============ RINGKASAN PRODUK ============
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ringkasan Pesanan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                const SizedBox(height: 12),
                for (int i = 0; i < widget.cartItems.length; i++) ...[
                  if (i > 0) const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1, color: AppColors.border),
                  ),
                  _CheckoutItemRow(item: widget.cartItems[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ============ PENGIRIMAN ============
          AppCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.local_shipping_outlined, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pengiriman Standar',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                      SizedBox(height: 2),
                      Text('Estimasi tiba 2-3 hari',
                          style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                    ],
                  ),
                ),
                Text(formatRupiah(_shippingCost),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ============ METODE PEMBAYARAN ============
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Metode Pembayaran',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                const SizedBox(height: 10),
                for (final option in _paymentOptions) ...[
                  _PaymentOptionTile(
                    option: option,
                    selected: _paymentMethod == option.value,
                    onTap: () => setState(() => _paymentMethod = option.value),
                  ),
                  if (option != _paymentOptions.last) const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ============ RINCIAN BIAYA ============
          AppCard(
            child: Column(
              children: [
                _PriceRow(label: 'Subtotal ($_totalItemCount item)', value: widget.totalPrice),
                const SizedBox(height: 8),
                _PriceRow(label: 'Ongkos Kirim', value: _shippingCost),
                const Divider(height: 20, color: AppColors.border),
                _PriceRow(label: 'Total', value: _grandTotal, isBold: true),
              ],
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
      bottomNavigationBar: BottomCtaBar(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(_grandTotal),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textDark),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _submitOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radiusPill)),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Checkout',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Satu baris produk di ringkasan pesanan (gambar + nama + kategori + harga + qty).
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
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            product.imageUrl,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 56,
              height: 56,
              color: AppColors.primaryLight,
              child: const Icon(Icons.set_meal, color: AppColors.primary, size: 22),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textDark),
              ),
              const SizedBox(height: 2),
              Text(
                product.category,
                style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(product.finalPrice),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
              ),
            ],
          ),
        ),
        Text('x${item.quantityKg}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey, fontWeight: FontWeight.w600)),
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

// Kartu metode pembayaran yang bisa dipilih (gantikan ChoiceChip lama).
class _PaymentOptionTile extends StatelessWidget {
  final _PaymentOption option;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOptionTile({required this.option, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.bg,
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
          boxShadow: selected ? AppColors.shadowFloating : null,
        ),
        child: Row(
          children: [
            Icon(option.icon, size: 20, color: selected ? AppColors.primaryDark : AppColors.textGrey),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected ? AppColors.primaryDark : AppColors.textDark,
                      )),
                  const SizedBox(height: 1),
                  Text(option.description,
                      style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 18,
              color: selected ? AppColors.primary : AppColors.textGrey,
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;

  const _PriceRow({required this.label, required this.value, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: isBold ? 15 : 13,
      fontWeight: isBold ? FontWeight.w800 : FontWeight.normal,
      color: isBold ? AppColors.textDark : AppColors.textGrey,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(formatRupiah(value), style: style),
      ],
    );
  }
}
