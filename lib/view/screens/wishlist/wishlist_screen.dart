import 'package:blinkit_clone/view/screens/home_page/widgets/sections_home.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../data/hive_storage/favorite_storage.dart';
import '../../../data/models/product_model.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  final FavoritesService _favoritesService = FavoritesService();
  late Future<List<Product>> _favoritesFuture;
  final ValueNotifier<int> _favoritesCount = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    setState(() {
      _favoritesFuture = _favoritesService.getFavorites();
    });
    _updateFavoritesCount();
  }

  Future<void> _updateFavoritesCount() async {
    final count = await _favoritesService.getFavoritesCount();
    _favoritesCount.value = count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
        centerTitle: true,
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: _favoritesCount,
            builder: (context, count, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Center(
                  child: Text(
                    '$count items',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: FutureBuilder<List<Product>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Error loading wishlist',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadFavorites,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Your wishlist is empty',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start adding items you love!',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );

          } else {
            final favorites = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.6,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final product = favorites[index];
                  return CustomProductCard(
                      name: product.name,
                      timeRemaining: product.timeRemaining.toString(),
                      discount: product.discount.toString(),
                      currentPrice: product.price,
                      originalPrice: product.originalPrice.toString(),
                      imageUrl: product.imageUrl,
                      category: product.category.toString(),
                      id: product.id,
                      productList: favorites,
                      index: index);
                },
              ),
            );
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _favoritesCount.dispose();
    super.dispose();
  }
}
