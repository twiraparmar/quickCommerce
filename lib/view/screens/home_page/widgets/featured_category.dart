import 'package:blinkit_clone/data/models/product_model.dart';
import 'package:blinkit_clone/view/screens/home_page/section_pages/groccery_essentials_page.dart';
import 'package:blinkit_clone/view/screens/home_page/widgets/sections_home.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/responsive.dart';
import '../../category/category_screen.dart';

class FeaturedCategorySection extends StatelessWidget {
  final String categoryName;
  final String backgroundImageUrl;
  final List<Product> products;
  final double aspectRatio;
  const FeaturedCategorySection({
    super.key,
    required this.categoryName,
    required this.backgroundImageUrl,
    required this.products,
    this.aspectRatio = 1.8,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    // ✅ Dynamic sizes based on screen type
    final crossAxisCount = Responsive.isLarge(context) ? 4 : 2;
    final padding = Responsive.isSmall(context) ? 10.0 : 16.0;
    final productHeight = width * (Responsive.isLarge(context) ? 0.35 : 0.80);
    return Column(
      children: [
        SectionHeader(
          title: categoryName,
        ),
        Container(
          margin: EdgeInsets.symmetric(horizontal: padding, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 6,
                offset: const Offset(0, 3),
              )
            ],
          ),

          child: Stack(
            children: [
              // ✅ Background image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: productHeight * 2.2, // adjusted
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: backgroundImageUrl.startsWith('http')
                          ? NetworkImage(
                              backgroundImageUrl) // ✅ use NetworkImage
                          : AssetImage(backgroundImageUrl)
                              as ImageProvider, // ✅ use AssetImage
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withValues(alpha: 0.3),
                        BlendMode.darken,
                      ),
                    ),
                  ),
                ),
              ),
              // ✅ Foreground content
              Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Grid
                    SizedBox(
                      height: productHeight * 2,
                      child: GridView.count(
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: crossAxisCount,
                        childAspectRatio:
                            Responsive.isLarge(context) ? 0.9 : 0.6,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 12,
                        children:
                            products.take(crossAxisCount * 2).map((product) {
                          return CustomProductCard(
                            // fixedHeight: 180,
                            // fixedWidth: 180,
                            imageFit: BoxFit.cover,
                            imageHeightRatio: 0.6,
                            name: product.name,
                            imageUrl: product.imageUrl,
                            id: product.id,
                            timeRemaining: product.timeRemaining.toString(),
                            discount: product.discount.toString(),
                            currentPrice: product.price,
                            originalPrice: product.originalPrice.toString(),
                            category: product.category.toString(),
                            productList: products,
                            index: products.indexOf(product),
                            showFavoriteButton: true,
                            showCartButton: true,
                            useProviderForFavorites: true,
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 0),

                    // See All Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.symmetric(
                            vertical: Responsive.isSmall(context) ? 10 : 14,
                          ),
                        ),
                        onPressed: () {
                          if (categoryName == 'Grocery Essentials') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const GroceryEssentialsPage()),
                            );
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CategoryScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'SEE ALL $categoryName PRODUCTS',
                          style: TextStyle(
                            fontSize: Responsive.isSmall(context) ? 12 : 14,
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
