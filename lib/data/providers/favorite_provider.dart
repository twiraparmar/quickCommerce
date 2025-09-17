// providers/favorites_provider.dart
import 'package:flutter/foundation.dart';
import '../hive_storage/favorite_storage.dart';
import '../models/product_model.dart';

class FavoritesProvider with ChangeNotifier {
  final FavoritesService _favoritesService;
  Map<String, Product> _favorites = {};
  bool _isLoading = false;

  FavoritesProvider(this._favoritesService);

  Map<String, Product> get favorites => _favorites;
  bool get isLoading => _isLoading;
  int get favoritesCount => _favorites.length;

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      final favoritesList = await _favoritesService.getFavorites();
      _favorites = {
        for (var product in favoritesList) product.id: product
      };
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(Product product) async {
    try {
      if (_favorites.containsKey(product.id)) {
        await _favoritesService.removeFromFavorites(product.id);
        _favorites.remove(product.id);
      } else {
        await _favoritesService.addToFavorites(product);
        _favorites[product.id] = product;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      rethrow;
    }
  }

  Future<void> removeFromFavorites(String productId) async {
    try {
      await _favoritesService.removeFromFavorites(productId);
      _favorites.remove(productId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error removing favorite: $e');
      rethrow;
    }
  }

  Future<void> clearFavorites() async {
    try {
      await _favoritesService.clearFavorites();
      _favorites.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing favorites: $e');
      rethrow;
    }
  }

  bool isFavorite(String productId) {
    return _favorites.containsKey(productId);
  }
}