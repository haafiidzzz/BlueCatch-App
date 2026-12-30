import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/cart_item.dart';
import '../widgets/app_state_view.dart';
import '../widgets/app_status_badge.dart';
import '../widgets/bottom_cta_bar.dart';

/// Shopping cart screen with selection, live subtotal calculation, and
/// quantity steppers. Fixes prior interpolation bug for item quantities.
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
  late Set<int> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set.from(List.generate(widget.cartItems.length, (i) => i));
  }

  bool get _allSelected =>
      widget.cartItems.isNotEmpty &&
      _selected.length == widget.cartItems.length;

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
      showAppSnackBar(
        context,
        'Pilih minimal 1 produk untuk checkout',
        isError: true,
      );
      return;
    }
    widget.onCheckout(selectedItems);
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _selected.length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          widget.cartItems.isEmpty
              ? 'Keranjang'
              : 'Keranjang (${widget.cartItems.length})',
        ),
        centerTitle: false,
      ),
      body: widget.cartItems.isEmpty
          ? AppStateView(
              icon: Icons.shopping_cart_outlined,
              title: 'Keranjang masih kosong',
              message: 'Jelajahi hasil laut segar dan tambahkan ke keranjangmu.',
              actionLabel: 'Mulai Belanja',
              onAction: () => Navigator.pop(context),
            )
          : Column(
              children: [
                // Top Select All bar (Tokopedia style)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      bottom: BorderSide(color: AppColors.divider),
                    ),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _allSelected,
                        onChanged: _toggleSelectAll,
                      ),
                      const Text(
                        'Pilih Semua',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(
                          '$selectedCount dipilih',
                          style: AppTextStyles.caption,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    color: AppColors.surface,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: widget.cartItems.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: AppColors.divider,
                      ),
                      itemBuilder: (context, index) {
                        final item = widget.cartItems[index];
                        final isSelected = _selected.contains(index);
                        return _CartItemRow(
                          item: item,
                          isSelected: isSelected,
                          onSelectedChanged: (value) =>
                              _toggleItem(index, value),
                          onDecrement: () {
                            if (item.quantityKg > 0.5) {
                              widget.onUpdateQty(index, item.quantityKg - 0.5);
                            }
                          },
                          onIncrement: () {
                            if (item.quantityKg + 0.5 <= item.product.stockKg) {
                              widget.onUpdateQty(index, item.quantityKg + 0.5);
                            }
                          },
                          onRemove: () => widget.onRemove(index),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: widget.cartItems.isEmpty
          ? null
          : BottomCtaBar(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Harga',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedCount == 0
                              ? 'Rp0'
                              : formatRupiah(_selectedTotal),
                          style: AppTextStyles.priceMd,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: selectedCount == 0 ? null : _handleCheckout,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                      ),
                      child: Text(
                        selectedCount > 0
                            ? 'Beli ($selectedCount)'
                            : 'Beli',
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  final CartItem item;
  final bool isSelected;
  final ValueChanged<bool?> onSelectedChanged;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onRemove;

  const _CartItemRow({
    required this.item,
    required this.isSelected,
    required this.onSelectedChanged,
    required this.onDecrement,
    required this.onIncrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final product = item.product;

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 14, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: isSelected,
            onChanged: onSelectedChanged,
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppColors.radiusSm),
            child: Image.network(
              product.imageUrl,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 72,
                height: 72,
                color: AppColors.primaryLight,
                child: const Icon(
                  Icons.set_meal_outlined,
                  color: AppColors.primary,
                  size: 24,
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
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.textDark,
                    height: 1.3,
                  ),
                ),
                if (product.store != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    product.store!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      formatRupiah(product.finalPrice),
                      style: AppTextStyles.priceSm,
                    ),
                    const Text(
                      '/kg',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textGrey,
                      ),
                    ),
                    if (product.hasDiscount) ...[
                      const SizedBox(width: 6),
                      AppStatusBadge(
                        label: '-${product.discountPercent!.toInt()}%',
                        color: AppColors.danger,
                        backgroundColor: AppColors.dangerLight,
                      ),
                    ],
                  ],
                ),
                if (product.hasDiscount) ...[
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(product.price),
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 11,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: AppColors.textGrey,
                      fontFeatures: AppTextStyles.tabular,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    InkWell(
                      onTap: onRemove,
                      borderRadius: BorderRadius.circular(AppColors.radiusSm),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _MiniQtyStepper(
                      qtyText: '${formatKg(item.quantityKg)} kg',
                      canDecrement: item.quantityKg > 0.5,
                      canIncrement: item.quantityKg + 0.5 <= product.stockKg,
                      onDecrement: onDecrement,
                      onIncrement: onIncrement,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniQtyStepper extends StatelessWidget {
  final String qtyText;
  final bool canDecrement;
  final bool canIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _MiniQtyStepper({
    required this.qtyText,
    required this.canDecrement,
    required this.canIncrement,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stepBtn(Icons.remove_rounded, canDecrement ? onDecrement : null),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              qtyText,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: AppColors.textDark,
                fontFeatures: AppTextStyles.tabular,
              ),
            ),
          ),
          _stepBtn(Icons.add_rounded, canIncrement ? onIncrement : null),
        ],
      ),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusSm),
      child: SizedBox(
        width: 28,
        height: 28,
        child: Icon(
          icon,
          size: 16,
          color: onTap != null ? AppColors.primary : AppColors.textDisabled,
        ),
      ),
    );
  }
}
