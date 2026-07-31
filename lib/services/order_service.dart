import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

// Service untuk membuat pesanan baru dan mengambil riwayat pesanan
// milik user yang sedang login.
class OrderService {
  static final _client = Supabase.instance.client;

  // Menyimpan pesanan baru: insert 1 baris ke `orders`, lalu insert
  // beberapa baris ke `order_items` yang terhubung lewat order_id.
  static Future<Order> placeOrder({
    required List<CartItem> cartItems,
    required double subtotal,
    required double shippingCost,
    required double grandTotal,
    required String address,
    required String paymentMethod,
  }) async {
    final userId = _client.auth.currentUser!.id;

    // .select().single() supaya kita langsung dapat kembali baris yang baru
    // dibuat, termasuk `id` dan `created_at` yang digenerate oleh database.
    final orderRow = await _client
        .from('orders')
        .insert({
          'user_id': userId,
          'subtotal': subtotal,
          'shipping_cost': shippingCost,
          'grand_total': grandTotal,
          'address': address,
          'payment_method': paymentMethod,
        })
        .select()
        .single();

    final orderId = orderRow['id'] as String;

    final itemRows = cartItems
        .map((item) => {
              'order_id': orderId,
              'product_id': item.product.id,
              'product_name': item.product.name,
              'quantity_kg': item.quantityKg,
              'price_at_purchase': item.product.finalPrice,
            })
        .toList();

    await _client.from('order_items').insert(itemRows);

    final items = cartItems
        .map((item) => OrderItemSummary(
              productName: item.product.name,
              quantityKg: item.quantityKg,
              priceAtPurchase: item.product.finalPrice,
            ))
        .toList();

    return Order.fromMap(orderRow, items);
  }

  // Mengambil semua pesanan milik user yang login, lengkap dengan item-itemnya,
  // diurutkan dari yang paling baru.
  static Future<List<Order>> fetchMyOrders() async {
    final userId = _client.auth.currentUser!.id;

    final orderRows = await _client
        .from('orders')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    final orders = <Order>[];

    for (final orderRow in orderRows as List) {
      final itemRows = await _client
          .from('order_items')
          .select()
          .eq('order_id', orderRow['id']);

      final items = (itemRows as List)
          .map((row) => OrderItemSummary.fromMap(row as Map<String, dynamic>))
          .toList();

      orders.add(Order.fromMap(orderRow as Map<String, dynamic>, items));
    }

    return orders;
  }

  // Helper internal: ambil item-item dari `order_items` untuk satu order_id.
  static Future<List<OrderItemSummary>> _fetchItems(String orderId) async {
    final itemRows = await _client
        .from('order_items')
        .select()
        .eq('order_id', orderId);

    return (itemRows as List)
        .map((row) => OrderItemSummary.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  // Mengambil satu pesanan berdasarkan id, lengkap dengan item-itemnya.
  // Dipakai untuk refresh manual di halaman tracking pesanan.
  static Future<Order> fetchOrderById(String orderId) async {
    final orderRow = await _client
        .from('orders')
        .select()
        .eq('id', orderId)
        .single();

    final items = await _fetchItems(orderId);
    return Order.fromMap(orderRow, items);
  }

  // Memantau perubahan status pesanan secara real-time lewat Supabase
  // Realtime. Setiap kali baris `orders` ini berubah (mis. admin mengubah
  // status dari "Diproses" jadi "Dikirim"), stream ini otomatis memancarkan
  // Order terbaru tanpa perlu user menekan tombol refresh.
  //
  // Catatan: Realtime harus diaktifkan untuk tabel `orders` di Supabase
  // (Database > Replication, atau `alter publication supabase_realtime
  // add table orders;`).
  static Stream<Order> watchOrder(String orderId) {
    return _client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .asyncMap((rows) async {
          if (rows.isEmpty) {
            throw Exception('Pesanan tidak ditemukan');
          }
          final items = await _fetchItems(orderId);
          return Order.fromMap(rows.first, items);
        });
  }
}