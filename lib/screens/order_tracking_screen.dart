import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_theme.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../widgets/order_tracking_timeline.dart';
import '../widgets/app_card.dart';
import '../widgets/bottom_cta_bar.dart';

// Halaman lacak pesanan. Menampilkan timeline status secara real-time
// (langsung update begitu status berubah di server), plus info kurir &
// nomor resi kalau sudah tersedia.
class OrderTrackingScreen extends StatefulWidget {
  final Order order;

  const OrderTrackingScreen({super.key, required this.order});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late Order _order;
  late Stream<Order> _orderStream;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _orderStream = OrderService.watchOrder(_order.id);
  }

  Future<void> _refresh() async {
    try {
      final fresh = await OrderService.fetchOrderById(_order.id);
      if (!mounted) return;
      setState(() => _order = fresh);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat status terbaru.')),
      );
    }
  }

  void _copyOrderId(String id) {
    Clipboard.setData(ClipboardData(text: id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ID pesanan disalin'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Lacak Pesanan',
          style: TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
            onPressed: _refresh,
          ),
        ],
      ),
      body: StreamBuilder<Order>(
        stream: _orderStream,
        initialData: _order,
        builder: (context, snapshot) {
          // Kalau stream realtime error (mis. Realtime belum diaktifkan di
          // Supabase untuk tabel `orders`), tetap tampilkan data terakhir
          // yang berhasil dimuat, tanpa mengganggu pengalaman user.
          final order = snapshot.data ?? _order;
          final totalWeight = order.items.fold<double>(0, (sum, item) => sum + item.quantityKg);

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (snapshot.hasError)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 16, color: Colors.orange.shade600),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Update otomatis tidak tersedia. Tarik ke bawah untuk memuat status terbaru.',
                            style: TextStyle(fontSize: 11, color: Colors.orange.shade800),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ============ RINGKASAN PESANAN ============
                AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.inventory_2_outlined, color: AppColors.primary, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.items.isEmpty
                                  ? 'Pesanan'
                                  : order.items.length == 1
                                      ? order.items.first.productName
                                      : '${order.items.first.productName} +${order.items.length - 1} produk lain',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textDark),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${order.items.length} produk • $totalWeight kg',
                              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => _copyOrderId(order.id),
                              borderRadius: BorderRadius.circular(6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'ID Pesanan: ${order.id.substring(0, 8).toUpperCase()}',
                                    style: const TextStyle(
                                        fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryDark),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.copy_outlined, size: 13, color: AppColors.primaryDark),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ============ KONDISI PENGIRIMAN (IoT cooler box) ============
                if (!order.isCancelled) ...[
                  _IotConditionCard(order: order),
                  const SizedBox(height: 12),
                ],

                // ============ RINCIAN PRODUK (kalau lebih dari 1 item) ============
                if (order.items.length > 1) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Produk dalam Pesanan',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                        const SizedBox(height: 10),
                        for (int i = 0; i < order.items.length; i++) ...[
                          if (i > 0)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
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
                              Text(
                                formatRupiah(order.items[i].subtotal),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // ============ DETAIL PENGIRIMAN ============
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow(Icons.location_on_outlined, 'Dikirim ke', order.address),
                      const SizedBox(height: 12),
                      _infoRow(Icons.scale_outlined, 'Total Berat', '$totalWeight kg'),
                      if (order.courier != null) ...[
                        const SizedBox(height: 12),
                        _infoRow(Icons.local_shipping_outlined, 'Kurir', order.courier!),
                      ],
                      if (order.trackingNumber != null) ...[
                        const SizedBox(height: 12),
                        _infoRow(Icons.confirmation_number_outlined, 'No. Resi', order.trackingNumber!),
                      ],
                      const SizedBox(height: 12),
                      _infoRow(Icons.payments_outlined, 'Pembayaran', order.paymentMethod),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ============ TIMELINE STATUS ============
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Status Pesanan',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                      const SizedBox(height: 14),
                      OrderTrackingTimeline(order: order),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomCtaBar(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.sync, size: 18),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radiusPill)),
            ),
            label: const Text('Perbarui Status', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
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
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
            ],
          ),
        ),
      ],
    );
  }
}

// ============ KARTU KONDISI PENGIRIMAN (sensor IoT cooler box) ============
// "Fase Pengiriman (IoT)": kotak pendingin dilengkapi sensor portabel yang
// melacak suhu, kesegaran, dan lokasi. Karena belum ada hardware/backend
// sensor sungguhan, angkanya disimulasikan (deterministik per order.id
// supaya tetap konsisten tiap kali dibuka, bukan berubah acak), dan diberi
// label "simulasi" biar jujur ke user.
class _IotConditionCard extends StatelessWidget {
  final Order order;

  const _IotConditionCard({required this.order});

  int _seed(String salt) => (order.id + salt).codeUnits.fold(0, (a, b) => a + b);

  double get _temperature => 2.0 + (_seed('temp') % 20) / 10.0; // 2.0 - 3.9 °C
  int get _freshness => 90 + (_seed('fresh') % 9); // 90 - 98 %

  List<double> get _tempTrend {
    final base = _temperature;
    return List.generate(6, (i) => (base - 0.5 + (_seed('trend$i') % 10) / 10.0).clamp(1.0, 5.0));
  }

  bool get _isLive => order.status == OrderStatus.diproses || order.status == OrderStatus.dikirim;

  String get _locationLabel {
    switch (order.status) {
      case OrderStatus.diproses:
        return 'Menunggu penjemputan kurir';
      case OrderStatus.dikirim:
        return 'Dalam perjalanan menuju alamat tujuan';
      case OrderStatus.selesai:
        return 'Tiba di alamat tujuan';
      default:
        return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tempOptimal = _temperature <= 4.0;
    final tempColor = tempOptimal ? const Color(0xFF2E7D32) : AppColors.danger;
    final freshLabel = _freshness >= 95 ? 'Sangat Segar' : 'Segar';
    final trend = _tempTrend;
    final maxTrend = trend.reduce((a, b) => a > b ? a : b);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                child: const Icon(Icons.sensors, size: 15, color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Kondisi Pengiriman (IoT)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
              ),
              if (_isLive) const _LivePulseDot(),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            _isLive
                ? 'Diperbarui beberapa saat lalu • sensor cooler box aktif'
                : 'Kondisi terakhir yang tercatat saat pesanan diterima',
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SensorTile(
                  icon: Icons.thermostat_outlined,
                  label: 'Suhu',
                  value: '${_temperature.toStringAsFixed(1)}°C',
                  status: tempOptimal ? 'Optimal' : 'Waspada',
                  statusColor: tempColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SensorTile(
                  icon: Icons.eco_outlined,
                  label: 'Kesegaran',
                  value: '$_freshness%',
                  status: freshLabel,
                  statusColor: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('Tren Suhu 6 Titik Terakhir',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: trend
                  .map((v) => Expanded(
                        child: Container(
                          height: 32 * (v / maxTrend),
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.7),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_locationLabel,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textDark, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8)),
            child: const Text('Data sensor IoT (simulasi)',
                style: TextStyle(fontSize: 10, color: AppColors.textGrey, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _SensorTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String status;
  final Color statusColor;

  const _SensorTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.status,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppColors.textGrey),
              const SizedBox(width: 5),
              Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(status,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor)),
          ),
        ],
      ),
    );
  }
}

// Titik hijau berkedip pelan, penanda sensor sedang mengirim data live.
class _LivePulseDot extends StatefulWidget {
  const _LivePulseDot();

  @override
  State<_LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<_LivePulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.25).animate(_controller),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          const Text('LIVE',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF2E7D32))),
        ],
      ),
    );
  }
}
