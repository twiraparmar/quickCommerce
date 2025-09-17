import 'package:flutter/material.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../data/app_data.dart';

import '../widgets/sections_home.dart';

class GroceryEssentialsPage extends StatelessWidget {
  const GroceryEssentialsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery Essentials'),
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: EdgeInsets.all(Responsive.widthPercentage(context, 2.5)),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.6,
        ),
        itemCount: AppData.groceryItems.length,
        itemBuilder: (context, index) {
          final product = AppData.groceryItems[index];
          return CustomProductCard(
            imageFit: BoxFit.cover,
            name: product.name,
            imageUrl: product.imageUrl,
            id: product.id,
            timeRemaining: product.timeRemaining.toString(),
            discount: product.discount.toString(),
            currentPrice: product.price,
            originalPrice: product.originalPrice.toString(),
            category: product.category.toString(),
            productList: AppData.groceryItems,
            index: index,
            showFavoriteButton: true,
            showCartButton: true,
            imageHeightRatio: 0.7,
            useProviderForFavorites: true,
          );
        },
      ),
    );
  }
}