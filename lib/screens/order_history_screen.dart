import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/order.dart';
import '../widgets/app_card.dart';
import '../widgets/detail_bottom_sheet.dart';
import 'order_tracking_screen.dart';

// Halaman riwayat pesanan. Tap satu pesanan untuk lihat detail item.
class OrderHistoryScreen extends StatelessWidget {
  final List<Order> orders;

  const OrderHistoryScreen({super.key, required this.orders});

  String _formatDate(DateTime date) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final jam = date.hour.toString().padLeft(2, '0');
    final menit = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${bulan[date.month - 1]} ${date.year}, $jam:$menit';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return const Color(0xFF2E7D32);
      case 'Dikirim':
        return AppColors.primary;
      case 'Dibatalkan':
        return AppColors.danger;
      default:
        return const Color(0xFFEF6C00);
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Selesai':
        return Icons.check_circle_outline;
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
      MaterialPageRoute(builder: (context) => OrderTrackingScreen(order: order)),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pesanan #${order.id.substring(0, 8).toUpperCase()}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 3),
                        Text(_formatDate(order.date), style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _statusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(color: _statusColor(order.status), fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (int i = 0; i < order.items.length; i++) ...[
                if (i > 0) const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Divider(height: 1, color: AppColors.border),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${order.items[i].productName} x${order.items[i].quantityKg}kg',
                        style: const TextStyle(fontSize: 13, color: AppColors.textDark),
                      ),
                    ),
                    Text(formatRupiah(order.items[i].subtotal),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                  ],
                ),
              ],
              const Divider(height: 28, color: AppColors.border),
              _row('Alamat', order.address),
              const SizedBox(height: 6),
              _row('Metode Bayar', order.paymentMethod),
              const SizedBox(height: 6),
              _row('Ongkos Kirim', formatRupiah(order.shippingCost)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textDark)),
                  Text(formatRupiah(order.grandTotal),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.primaryDark)),
                ],
              ),
              if (!order.isCancelled) ...[
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radiusPill)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _openTracking(context, order);
                    },
                    icon: const Icon(Icons.local_shipping_outlined, size: 18),
                    label: const Text('Lacak Pesanan', style: TextStyle(fontWeight: FontWeight.w700)),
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Riwayat Pesanan',
          style: TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: orders.isEmpty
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
                    child: const Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  const Text('Belum ada pesanan',
                      style: TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.w600)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                final statusColor = _statusColor(order.status);
                return AppCard(
                  onTap: () => _showOrderDetail(context, order),
                  padding: const EdgeInsets.all(14),
                  radius: AppColors.radiusMd,
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(_statusIcon(order.status), color: statusColor, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '#${order.id.substring(0, 8).toUpperCase()}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.textDark),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      order.status,
                                      style: TextStyle(color: statusColor, fontSize: 10.5, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(_formatDate(order.date),
                                  style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${order.items.length} produk • ${formatRupiah(order.grandTotal)}',
                                    style: const TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                                  ),
                                  if (!order.isCancelled)
                                    InkWell(
                                      onTap: () => _openTracking(context, order),
                                      borderRadius: BorderRadius.circular(20),
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.local_shipping_outlined, size: 14, color: AppColors.primary),
                                            SizedBox(width: 4),
                                            Text('Lacak',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.primary)),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                );
              },
            ),
    );
  }
}
