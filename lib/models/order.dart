// Ringkasan satu item di dalam pesanan (snapshot harga saat pembelian,
// bukan referensi live ke produk — supaya riwayat tidak berubah
// meski harga produk asli berubah di kemudian hari).
class OrderItemSummary {
  final String productName;
  final double quantityKg;
  final double priceAtPurchase;

  OrderItemSummary({
    required this.productName,
    required this.quantityKg,
    required this.priceAtPurchase,
  });

  double get subtotal => priceAtPurchase * quantityKg;

  factory OrderItemSummary.fromMap(Map<String, dynamic> map) {
    return OrderItemSummary(
      productName: map['product_name'] as String,
      quantityKg: (map['quantity_kg'] as num).toDouble(),
      priceAtPurchase: (map['price_at_purchase'] as num).toDouble(),
    );
  }
}

// Tahapan alur pesanan untuk fitur tracking. Urutan array ini menentukan
// posisi tiap status di dalam timeline (lihat Order.statusStepIndex).
class OrderStatus {
  static const diproses = 'Diproses';
  static const dikirim = 'Dikirim';
  static const selesai = 'Selesai';
  static const dibatalkan = 'Dibatalkan';

  // Urutan normal alur pesanan (di luar status "Dibatalkan" yang terpisah).
  static const List<String> flow = [diproses, dikirim, selesai];
}

// Model satu riwayat pesanan, sekarang berasal dari tabel `orders` di Supabase.
class Order {
  final String id;
  final List<OrderItemSummary> items;
  final double subtotal;
  final double shippingCost;
  final double grandTotal;
  final String address;
  final String paymentMethod;
  final DateTime date;
  final String status;
  // Field opsional untuk tracking pengiriman. Nullable supaya tetap aman
  // dipakai walau kolomnya belum ditambahkan di tabel `orders`.
  final String? courier;
  final String? trackingNumber;
  final DateTime? statusUpdatedAt;

  Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    required this.grandTotal,
    required this.address,
    required this.paymentMethod,
    required this.date,
    this.status = OrderStatus.diproses,
    this.courier,
    this.trackingNumber,
    this.statusUpdatedAt,
  });

  // Posisi status ini di dalam alur normal (0=Diproses, 1=Dikirim, 2=Selesai).
  // Mengembalikan -1 kalau statusnya "Dibatalkan" atau tidak dikenali.
  int get statusStepIndex => OrderStatus.flow.indexOf(status);

  bool get isCancelled => status == OrderStatus.dibatalkan;

  // Mengubah satu baris `orders` + list item terkait menjadi objek Order.
  factory Order.fromMap(Map<String, dynamic> map, List<OrderItemSummary> items) {
    return Order(
      id: map['id'] as String,
      items: items,
      subtotal: (map['subtotal'] as num).toDouble(),
      shippingCost: (map['shipping_cost'] as num).toDouble(),
      grandTotal: (map['grand_total'] as num).toDouble(),
      address: map['address'] as String,
      paymentMethod: map['payment_method'] as String,
      date: DateTime.parse(map['created_at'] as String),
      status: map['status'] as String? ?? OrderStatus.diproses,
      // Kolom-kolom di bawah ini opsional: kalau belum ada di tabel Supabase,
      // map[...] akan bernilai null dan aplikasi tetap jalan normal.
      courier: map['courier'] as String?,
      trackingNumber: map['tracking_number'] as String?,
      statusUpdatedAt: map['status_updated_at'] != null
          ? DateTime.parse(map['status_updated_at'] as String)
          : null,
    );
  }
}