import 'package:hive/hive.dart';
import '../models/product_model.dart';


class FavoritesService {
  static const String _favoritesBoxName = 'favorites';
  Box<Product>? _favoritesBox;

  Future<Box<Product>> get favoriteBox async {
    _favoritesBox ??= await Hive.openBox<Product>(_favoritesBoxName);
    return _favoritesBox!;
  }

  Future<void> addToFavorites(Product product) async {
    final box = await favoriteBox;
    await box.put(product.id, product);
  }

  Future<List<Product>> getFavorites() async {
    final box = await favoriteBox;
    return box.values.toList();
  }

  Future<Product?> getFavoriteById(String productId) async {
    final box = await favoriteBox;
    return box.get(productId);
  }

  Future<void> removeFromFavorites(String productId) async {
    final box = await favoriteBox;
    await box.delete(productId);
  }

  Future<bool> isFavorite(String productId) async {
    final box = await favoriteBox;
    return box.containsKey(productId);
  }

  Future<void> clearFavorites() async {
    final box = await favoriteBox;
    await box.clear();
  }

  Future<int> getFavoritesCount() async {
    final box = await favoriteBox;
    return box.length;
  }
}