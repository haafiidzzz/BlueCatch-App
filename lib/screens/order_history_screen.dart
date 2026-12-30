import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/order.dart';
import '../widgets/app_card.dart';
import '../widgets/app_state_view.dart';
import '../widgets/app_status_badge.dart';
import '../widgets/detail_bottom_sheet.dart';
import 'order_tracking_screen.dart';

/// Order history screen with Tokopedia-style status filter tabs and clean
/// order rows with direct tracking access.
class OrderHistoryScreen extends StatefulWidget {
  final List<Order> orders;

  const OrderHistoryScreen({super.key, required this.orders});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String _selectedStatus = 'Semua';

  static const _statusFilters = [
    'Semua',
    OrderStatus.diproses,
    OrderStatus.dikirim,
    OrderStatus.selesai,
    OrderStatus.dibatalkan,
  ];

  List<Order> get _filteredOrders {
    if (_selectedStatus == 'Semua') return widget.orders;
    return widget.orders.where((o) => o.status == _selectedStatus).toList();
  }

  String _formatDate(DateTime date) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final jam = date.hour.toString().padLeft(2, '0');
    final menit = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${bulan[date.month - 1]} ${date.year}, $jam:$menit';
  }

  String _shortId(String id) {
    return id.length >= 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return AppColors.success;
      case 'Dikirim':
        return AppColors.primary;
      case 'Dibatalkan':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Selesai':
        return Icons.check_circle_outline_rounded;
      case 'Dikirim':
        return Icons.local_shipping_outlined;
      case 'Dibatalkan':
        return Icons.cancel_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  void _openTracking(BuildContext context, Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderTrackingScreen(order: order),
      ),
    );
  }

  void _showOrderDetail(BuildContext context, Order order) {
    showAppDetailSheet(
      context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pesanan #${_shortId(order.id)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _formatDate(order.date),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                AppStatusBadge.orderStatus(order.status),
              ],
            ),
            const Divider(height: 24, color: AppColors.divider),
            for (int i = 0; i < order.items.length; i++) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${order.items[i].productName} (${formatKg(order.items[i].quantityKg)} kg)',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatRupiah(order.items[i].subtotal),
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
            const Divider(height: 24, color: AppColors.divider),
            _row('Alamat', order.address),
            const SizedBox(height: 8),
            _row('Metode Bayar', order.paymentMethod),
            const SizedBox(height: 8),
            _row('Ongkos Kirim', formatRupiah(order.shippingCost)),
            const Divider(height: 24, color: AppColors.divider),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Tagihan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  formatRupiah(order.grandTotal),
                  style: AppTextStyles.priceMd,
                ),
              ],
            ),
            if (!order.isCancelled) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _openTracking(context, order);
                  },
                  icon: const Icon(Icons.local_shipping_outlined, size: 18),
                  label: const Text('Lacak Pesanan'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: AppTextStyles.caption),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredOrders;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Daftar Pesanan'),
      ),
      body: Column(
        children: [
          if (widget.orders.isNotEmpty)
            Container(
              height: 50,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.divider),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: _statusFilters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final status = _statusFilters[index];
                  final selected = _selectedStatus == status;
                  return InkWell(
                    onTap: () => setState(() => _selectedStatus = status),
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryLight
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppColors.radiusPill,
                        ),
                        border: Border.all(
                          color:
                              selected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: filtered.isEmpty
                ? AppStateView(
                    icon: Icons.receipt_long_outlined,
                    title: widget.orders.isEmpty
                        ? 'Belum ada pesanan'
                        : 'Tidak ada pesanan "$_selectedStatus"',
                    message: widget.orders.isEmpty
                        ? 'Pesanan yang kamu buat akan muncul di sini.'
                        : 'Coba pilih filter status pesanan lain.',
                    actionLabel:
                        _selectedStatus != 'Semua' ? 'Tampilkan Semua' : null,
                    onAction: _selectedStatus != 'Semua'
                        ? () => setState(() => _selectedStatus = 'Semua')
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = filtered[index];
                      final statusColor = _statusColor(order.status);
                      final firstItemName = order.items.isEmpty
                          ? 'Pesanan #${_shortId(order.id)}'
                          : order.items.length == 1
                              ? order.items.first.productName
                              : '${order.items.first.productName} +${order.items.length - 1} lainnya';

                      return AppCard(
                        onTap: () => _showOrderDetail(context, order),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _statusIcon(order.status),
                                  size: 16,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '#${_shortId(order.id)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                    color: AppColors.textDark,
                                    fontFeatures: AppTextStyles.tabular,
                                  ),
                                ),
                                const Spacer(),
                                AppStatusBadge.orderStatus(order.status),
                              ],
                            ),
                            const Divider(height: 18, color: AppColors.divider),
                            Text(
                              firstItemName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_formatDate(order.date)} • ${order.items.length} produk',
                              style: AppTextStyles.caption,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Total Belanja',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      formatRupiah(order.grandTotal),
                                      style: AppTextStyles.priceSm,
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                if (!order.isCancelled)
                                  OutlinedButton(
                                    onPressed: () =>
                                        _openTracking(context, order),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      minimumSize: const Size(0, 34),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppColors.radiusSm,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Lacak',
                                      style: TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
