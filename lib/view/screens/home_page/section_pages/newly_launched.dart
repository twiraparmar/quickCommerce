import 'package:flutter/material.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../data/app_data.dart';
import '../widgets/sections_home.dart';

class NewlyLaunchedScreen extends StatelessWidget {
  const NewlyLaunchedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Newly Launched Products'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Header Image
          Container(
              width: double.infinity,
              height: Responsive.heightPercentage(context, 20),
              // 20% of screen height
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/image2.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: SizedBox()
          ),

          // GridView with expanded to take remaining space
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(Responsive.widthPercentage(context, 2.5)),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.4,
              ),
              itemCount: AppData.newlyLaunchedProducts.length,
              itemBuilder: (context, index) {
                final product = AppData.newlyLaunchedProducts[index];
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
                  productList: AppData.newlyLaunchedProducts,
                  index: index,
                  showDiscount: false,
                  showFavoriteButton: true,
                  showCartButton: true,
                  imageHeightRatio: 0.7,
                  useProviderForFavorites: true,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}




