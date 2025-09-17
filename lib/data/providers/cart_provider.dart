// providers/cart_provider.dart
import 'package:flutter/foundation.dart';

import '../hive_storage/cart_Service.dart';
import '../models/product_model.dart';

class CartProvider with ChangeNotifier {
  final CartService _cartService;
  Map<String, Product> _cartItems = {};
  bool _isLoading = false;

  CartProvider(this._cartService);

  Map<String, Product> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  int get cartItemCount => _cartItems.length;
  double get totalPrice {
    return _cartItems.values.fold(0, (sum, item) {
      final price = double.tryParse(item.price) ?? 0;
      return sum + (price * item.quantity);
    });
  }

  Future<void> loadCartItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      final cartList = await _cartService.getCartProducts();
      _cartItems = {for (var product in cartList) product.id: product};
    } catch (e) {
      debugPrint('Error loading cart items: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(Product product) async {
    try {
      if (_cartItems.containsKey(product.id)) {
        await updateQuantity(product.id, _cartItems[product.id]!.quantity + 1);
      } else {
        await _cartService.addProductToCart(product);
        _cartItems[product.id] = product;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding to cart: $e');
      rethrow;
    }
  }

  Future<void> updateQuantity(String productId, int newQuantity) async {
    try {
      if (newQuantity <= 0) {
        await removeFromCart(productId);
        return;
      }

      await _cartService.updateProductQuantity(productId, newQuantity);
      if (_cartItems.containsKey(productId)) {
        _cartItems[productId]!.quantity = newQuantity;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating quantity: $e');
      rethrow;
    }
  }

  Future<void> removeFromCart(String productId) async {
    try {
      await _cartService.removeProductFromCart(productId);
      _cartItems.remove(productId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error removing from cart: $e');
      rethrow;
    }
  }

  Future<void> clearCart() async {
    try {
      await _cartService.clearProductsCart();
      _cartItems.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing cart: $e');
      rethrow;
    }
  }

  int getQuantity(String productId) {
    return _cartItems[productId]?.quantity ?? 0;
  }
}
