import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/cart_item.dart';
import '../widgets/bottom_cta_bar.dart';

// Halaman keranjang belanja.
// StatefulWidget karena qty tiap item bisa diubah, item bisa dihapus,
// dan sekarang tiap item juga bisa dicentang/di-uncheck untuk menentukan
// mana yang mau dibawa ke checkout.
class CartScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final Function(int index) onRemove;
  final Function(int index, double newQty) onUpdateQty;
  final Function(List<CartItem> selectedItems) onCheckout;

  const CartScreen({
    super.key,
    required this.cartItems,
    required this.onRemove,
    required this.onUpdateQty,
    required this.onCheckout,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Index item yang lagi dicentang. Default semua tercentang.
  late Set<int> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set.from(List.generate(widget.cartItems.length, (i) => i));
  }

  bool get _allSelected =>
      widget.cartItems.isNotEmpty && _selected.length == widget.cartItems.length;

  double get _selectedTotal {
    double total = 0;
    for (final i in _selected) {
      if (i < widget.cartItems.length) total += widget.cartItems[i].subtotal;
    }
    return total;
  }

  void _toggleSelectAll(bool? value) {
    setState(() {
      if (value == true) {
        _selected = Set.from(List.generate(widget.cartItems.length, (i) => i));
      } else {
        _selected.clear();
      }
    });
  }

  void _toggleItem(int index, bool? value) {
    setState(() {
      if (value == true) {
        _selected.add(index);
      } else {
        _selected.remove(index);
      }
    });
  }

  void _handleCheckout() {
    final selectedItems = [
      for (final i in _selected)
        if (i < widget.cartItems.length) widget.cartItems[i],
    ];
    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal 1 produk untuk checkout')),
      );
      return;
    }
    widget.onCheckout(selectedItems);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Keranjang Saya',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: widget.cartItems.isEmpty
          // Tampilan jika keranjang kosong
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shopping_cart_outlined,
                        size: 48, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  const Text('Keranjang masih kosong',
                      style: TextStyle(
                          color: AppColors.textGrey,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: widget.cartItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = widget.cartItems[index];
                final isSelected = _selected.contains(index);
                return _CartItemCard(
                  item: item,
                  isSelected: isSelected,
                  onSelectedChanged: (value) => _toggleItem(index, value),
                  onDecrement: () {
                    if (item.quantityKg > 0.5) {
                      widget.onUpdateQty(index, item.quantityKg - 0.5);
                    }
                  },
                  onIncrement: () => widget.onUpdateQty(index, item.quantityKg + 0.5),
                  onRemove: () => widget.onRemove(index),
                );
              },
            ),

      // Ringkasan total & tombol checkout
      bottomNavigationBar: widget.cartItems.isEmpty
          ? null
          : BottomCtaBar(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 16),
              child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: _allSelected,
                      activeColor: AppColors.primary,
                      onChanged: _toggleSelectAll,
                    ),
                    const Text('Select All',
                        style: TextStyle(fontSize: 12.5, color: AppColors.textDark, fontWeight: FontWeight.w600)),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Total',
                              style: TextStyle(color: AppColors.textGrey, fontSize: 11)),
                          const SizedBox(height: 2),
                          Text(
                            formatRupiah(_selectedTotal),
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: _handleCheckout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryDark,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppColors.radiusPill),
                          ),
                        ),
                        child: const Text('Checkout',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
            ),
    );
  }
}

// Satu kartu produk di keranjang: checkbox + gambar di baris atas,
// lalu wishlist + stepper qty di baris bawah — sesuai tata letak yang
// diminta (checkbox kiri atas, gambar kanan atas, aksi di bawah).
class _CartItemCard extends StatefulWidget {
  final CartItem item;
  final bool isSelected;
  final ValueChanged<bool?> onSelectedChanged;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.isSelected,
    required this.onSelectedChanged,
    required this.onDecrement,
    required this.onIncrement,
    required this.onRemove,
  });

  @override
  State<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<_CartItemCard> {
  bool _isFavorite = false; // status wishlist, hanya tampilan lokal

  @override
  Widget build(BuildContext context) {
    final product = widget.item.product;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        boxShadow: widget.isSelected ? AppColors.shadowFloating : AppColors.shadowCard,
        border: widget.isSelected ? Border.all(color: AppColors.primary, width: 1.4) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.translate(
                offset: const Offset(-6, -6),
                child: Checkbox(
                  value: widget.isSelected,
                  activeColor: AppColors.primary,
                  onChanged: widget.onSelectedChanged,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 12.5, color: AppColors.textGrey),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            formatRupiah(product.finalPrice),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14.5, color: AppColors.textDark),
                          ),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.danger.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${product.discountPercent!.toInt()}% off',
                                style: const TextStyle(
                                    color: AppColors.danger, fontSize: 10, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(height: 2),
                        Text(
                          formatRupiah(product.price),
                          style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 11,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product.imageUrl,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 64,
                    height: 64,
                    color: AppColors.primaryLight,
                    child: const Icon(Icons.set_meal, color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              InkWell(
                onTap: () => setState(() => _isFavorite = !_isFavorite),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 19,
                    color: _isFavorite ? AppColors.danger : AppColors.textGrey,
                  ),
                ),
              ),
              InkWell(
                onTap: widget.onRemove,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.delete_outline, size: 19, color: AppColors.textGrey),
                ),
              ),
              const Spacer(),
              _MiniQtyButton(icon: Icons.remove, onTap: widget.onDecrement),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('${widget.item.quantityKg}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              _MiniQtyButton(icon: Icons.add, onTap: widget.onIncrement),
            ],
          ),
        ],
      ),
    );
  }
}

// Tombol kecil bulat untuk qty di dalam cart item
class _MiniQtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniQtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryDark, size: 14),
      ),
    );
  }
}
