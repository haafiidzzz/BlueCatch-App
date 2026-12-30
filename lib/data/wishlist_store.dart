import 'package:flutter/foundation.dart';

/// In-memory wishlist/favorites store (prototype, matches ReviewsStore pattern).
/// Uses a ValueNotifier so ProductCard, ProductDetailScreen, WishlistScreen,
/// and the bottom nav badge stay automatically synchronized.
class WishlistStore {
  WishlistStore._();

  static final ValueNotifier<Set<String>> _ids = ValueNotifier<Set<String>>(
    <String>{},
  );

  static ValueListenable<Set<String>> get listenable => _ids;

  static Set<String> get ids => _ids.value;

  static int get count => _ids.value.length;

  static bool isFavorite(String productId) => _ids.value.contains(productId);

  /// Toggles favorite status and returns the new state (true = favorited).
  static bool toggle(String productId) {
    final next = Set<String>.from(_ids.value);
    final added = next.add(productId);
    if (!added) next.remove(productId);
    _ids.value = next;
    return added;
  }

  static void clear() {
    _ids.value = <String>{};
  }
}
