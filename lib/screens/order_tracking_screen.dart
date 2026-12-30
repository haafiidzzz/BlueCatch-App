import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_theme.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../widgets/app_section.dart';
import '../widgets/app_state_view.dart';
import '../widgets/app_status_badge.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/order_tracking_timeline.dart';

/// Order tracking screen featuring an authoritative BRImo-inspired status
/// header band, realtime timeline, and crisp delivery metadata.
class OrderTrackingScreen extends StatefulWidget {
  final Order order;

  const OrderTrackingScreen({super.key, required this.order});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late Order _order;
  late Stream<Order> _orderStream;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _orderStream = OrderService.watchOrder(_order.id);
  }

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    try {
      final fresh = await OrderService.fetchOrderById(_order.id);
      if (!mounted) return;
      setState(() => _order = fresh);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Gagal memuat status terbaru.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  void _copyOrderId(String id) {
    Clipboard.setData(ClipboardData(text: id));
    showAppSnackBar(
      context,
      'ID pesanan disalin',
      isSuccess: true,
      duration: const Duration(seconds: 1),
    );
  }

  String _shortId(String id) {
    return id.length >= 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Lacak Pesanan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
            onPressed: _isRefreshing ? null : _refresh,
          ),
        ],
      ),
      body: StreamBuilder<Order>(
        stream: _orderStream,
        initialData: _order,
        builder: (context, snapshot) {
          final order = snapshot.data ?? _order;
          final totalWeight = order.items.fold<double>(
            0,
            (sum, item) => sum + item.quantityKg,
          );

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (snapshot.hasError)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: AppBanner.warning(
                      message:
                          'Pembaruan otomatis belum tersedia. Tarik ke bawah untuk memuat status terbaru.',
                    ),
                  ),

                // Status header band
                AppSection(
                  bottomBorder: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppStatusBadge.orderStatus(order.status),
                          const Spacer(),
                          InkWell(
                            onTap: () => _copyOrderId(order.id),
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusXs),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '#${_shortId(order.id)}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                      fontFeatures: AppTextStyles.tabular,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.copy_rounded,
                                    size: 13,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        order.items.isEmpty
                            ? 'Pesanan'
                            : order.items.length == 1
                                ? order.items.first.productName
                                : '${order.items.first.productName} +${order.items.length - 1} produk lain',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.items.length} produk • ${formatKg(totalWeight)} kg • ${formatRupiah(order.grandTotal)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textGrey,
                          fontFeatures: AppTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                ),

                const AppSectionGap(),

                // Timeline section
                AppSection(
                  topBorder: true,
                  bottomBorder: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status Pengiriman',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 16),
                      OrderTrackingTimeline(order: order),
                    ],
                  ),
                ),

                if (order.items.isNotEmpty) ...[
                  const AppSectionGap(),
                  AppSection(
                    topBorder: true,
                    bottomBorder: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Produk dalam Pesanan',
                          style: AppTextStyles.sectionTitle,
                        ),
                        const SizedBox(height: 12),
                        for (int i = 0; i < order.items.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 18, color: AppColors.divider),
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
                      ],
                    ),
                  ),
                ],

                const AppSectionGap(),

                // Delivery metadata
                AppSection(
                  topBorder: true,
                  bottomBorder: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Pengiriman',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 14),
                      _infoRow(
                        Icons.location_on_outlined,
                        'Alamat Pengiriman',
                        order.address,
                      ),
                      const Divider(height: 22, color: AppColors.divider),
                      _infoRow(
                        Icons.scale_outlined,
                        'Total Berat',
                        '${formatKg(totalWeight)} kg',
                      ),
                      if (order.courier != null) ...[
                        const Divider(height: 22, color: AppColors.divider),
                        _infoRow(
                          Icons.local_shipping_outlined,
                          'Kurir',
                          order.courier!,
                        ),
                      ],
                      if (order.trackingNumber != null) ...[
                        const Divider(height: 22, color: AppColors.divider),
                        _infoRow(
                          Icons.confirmation_number_outlined,
                          'No. Resi',
                          order.trackingNumber!,
                        ),
                      ],
                      const Divider(height: 22, color: AppColors.divider),
                      _infoRow(
                        Icons.payments_outlined,
                        'Metode Pembayaran',
                        order.paymentMethod,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomCtaBar(
        child: SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton.icon(
            onPressed: _isRefreshing ? null : _refresh,
            icon: _isRefreshing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.sync_rounded, size: 18),
            label: Text(_isRefreshing ? 'Memperbarui...' : 'Perbarui Status'),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
