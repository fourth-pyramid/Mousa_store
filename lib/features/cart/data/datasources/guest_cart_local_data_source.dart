import 'dart:convert';

import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class GuestCartLocalDataSource {
  Future<CartResponse> getCart();
  Future<CartResponse> addItem(CartItem item);
  Future<CartResponse> updateItemQuantity({
    required int propertyId,
    required int quantity,
  });
  Future<void> removeItem({required int propertyId});
  Future<void> clear();
}

class GuestCartLocalDataSourceImpl implements GuestCartLocalDataSource {
  const GuestCartLocalDataSourceImpl();

  static const String _guestCartKey = 'guest_cart_items';

  Future<List<CartItem>> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_guestCartKey);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(CartItem.fromJson)
        .toList();
  }

  Future<CartResponse> _saveAndBuildResponse(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _guestCartKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
    if (items.isEmpty) {
      return const CartResponse(success: true);
    }
    final total = items.fold<double>(0, (sum, item) {
      final base = double.tryParse(item.price) ?? 0;
      final discount = (item.offers?.isNotEmpty ?? false)
          ? item.offers!.first.discountPrice
          : 0.0;
      final unit = base * (1 - discount / 100);
      return sum + (unit * item.quantity);
    });
    return CartResponse(
      success: true,
      cart: Cart(id: 0, userId: 0, total: total, items: items),
    );
  }

  @override
  Future<CartResponse> getCart() async {
    final items = await _loadItems();
    if (items.isEmpty) return const CartResponse(success: true);
    return _saveAndBuildResponse(items);
  }

  @override
  Future<CartResponse> addItem(CartItem item) async {
    final items = List<CartItem>.from(await _loadItems());
    final targetPropId = item.propertyId ?? item.id;
    final index = items.indexWhere(
      (e) => (e.propertyId ?? e.id) == targetPropId,
    );
    if (index >= 0) {
      final existing = items[index];
      items[index] = existing.copyWith(
        quantity: existing.quantity + item.quantity,
      );
    } else {
      items.add(item);
    }
    return _saveAndBuildResponse(items);
  }

  @override
  Future<CartResponse> updateItemQuantity({
    required int propertyId,
    required int quantity,
  }) async {
    final items = List<CartItem>.from(await _loadItems());
    final index = items.indexWhere((e) => (e.propertyId ?? e.id) == propertyId);
    if (index >= 0) {
      items[index] = items[index].copyWith(quantity: quantity);
    }
    return _saveAndBuildResponse(items);
  }

  @override
  Future<void> removeItem({required int propertyId}) async {
    final items = List<CartItem>.from(await _loadItems())
      ..removeWhere((e) => (e.propertyId ?? e.id) == propertyId);
    await _saveAndBuildResponse(items);
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_guestCartKey);
  }
}
