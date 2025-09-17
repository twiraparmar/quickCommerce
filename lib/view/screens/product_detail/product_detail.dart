import 'package:blinkit_clone/data/providers/favorite_provider.dart';
import 'package:blinkit_clone/data/providers/theme_provider.dart';
import 'package:blinkit_clone/view/screens/cart/cart.dart';
import 'package:flutter/material.dart';
import '../../../core/utils/custom_dialog.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/hive_storage/cart_Service.dart';
import '../../../data/models/product_model.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/cart_provider.dart';

class ProductDetailPage extends StatefulWidget {
  final List<Product> products;
  final int initialIndex;

  const ProductDetailPage({
    super.key,
    required this.products,
    required this.initialIndex,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _selectedUnitIndex = 0;
  late PageController _pageController;
  late int _currentIndex;
  late CartService _cartService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _initCartService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CartProvider>(context, listen: false).loadCartItems();
    });
  }

  Future<void> _initCartService() async {
    _cartService = CartService();
    await _cartService.productBox;
    setState(() {
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get units {
    final product = widget.products[_currentIndex];
    return [
      {
        "label": "Standard",
        "price": product.price ?? '0',
        "mrp": product.originalPrice ?? '0',
        "discount": product.discount ?? '0% OFF'
      },
      {
        "label": "Large",
        "price":
            (double.tryParse(product.price ?? '0')! * 1.5).toStringAsFixed(0),
        "mrp": (double.tryParse(product.originalPrice ?? '0')! * 1.5)
            .toStringAsFixed(0),
        "discount": product.discount ?? '0% OFF'
      },
    ];
  }

  Future<void> _addToCart() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final product = widget.products[_currentIndex];
    final unit = units[_selectedUnitIndex];
    print(
        " widget.products[_currentIndex] :: ${widget.products[_currentIndex].id.startsWith('a')}");
    try {
      final productModel = Product(
        id: product.id ?? '',
        name: product.name ?? '',
        price: unit['price'], // Use selected unit price
        imageUrl: product.imageUrl ?? '',
        quantity: 1,
        originalPrice: unit['mrp'], // Use selected unit MRP
        discount: unit['discount'], // Use selected unit discount
      );
      if (widget.products[_currentIndex].id.startsWith('a')) {
      } else {
        await cartProvider.addToCart(productModel);
      }

      CustomSnackbar.showSuccess(
        context: context,
        message: '${product.name} added to cart',
      );
    } catch (e) {
      CustomSnackbar.showError(
        context: context,
        message: 'Failed to add to cart: $e',
      );
    }
  }

  Future<void> _updateQuantity(int newQuantity) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final productId = widget.products[_currentIndex].id ?? '';

    try {
      if (newQuantity <= 0) {
        await cartProvider.removeFromCart(productId);
        CustomSnackbar.showSuccess(
          context: context,
          message: '${widget.products[_currentIndex].name} removed from cart',
        );
      } else {
        await cartProvider.updateQuantity(productId, newQuantity);
      }
    } catch (e) {
      CustomSnackbar.showError(
        context: context,
        message: 'Failed to update quantity: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final product = widget.products[_currentIndex];
    final productId = product.id ?? '';
    final currentQuantity = cartProvider.getQuantity(productId);
    final isFavorite = favoritesProvider.isFavorite(productId);

    if (_isLoading) {
      return Scaffold(
        backgroundColor:
            isDarkMode ? AppColors.backgroundDark : AppColors.backgroundLight,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              isDarkMode ? AppColors.primaryDark : AppColors.primaryLight,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor:
          isDarkMode ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(product.name ?? "Product",
            style: TextStyle(
                color: isDarkMode ? AppColors.textDark : AppColors.textLight)),
        backgroundColor:
            isDarkMode ? AppColors.backgroundDark : AppColors.backgroundLight,
        elevation: 0,
        iconTheme: IconThemeData(
            color: isDarkMode ? AppColors.textDark : AppColors.textLight),
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart,
                color: isDarkMode ? AppColors.textDark : AppColors.textLight),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CartPage()),
              );
            },
          ),
          IconButton(
            icon: favoritesProvider.isLoading
                ? CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDarkMode ? AppColors.textDark : AppColors.textLight,
                    ),
                    strokeWidth: 2,
                  )
                : Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color:
                        isDarkMode ? AppColors.textDark : AppColors.textLight,
                  ),
            onPressed: favoritesProvider.isLoading
                ? null
                : () async {
                    try {
                      final productModel = Product(
                        id: productId,
                        name: product.name ?? '',
                        price: product.price,
                        imageUrl: product.imageUrl ?? '',
                        quantity: 1,
                      );
                      await favoritesProvider.toggleFavorite(productModel);
                    } catch (e) {
                      CustomSnackbar.showError(
                        context: context,
                        message: 'Failed to update favorites',
                      );
                    }
                  },
          ),
          const SizedBox(width: 10),
          Icon(Icons.search,
              color: isDarkMode ? AppColors.textDark : AppColors.textLight),
          const SizedBox(width: 10),
          Icon(Icons.share,
              color: isDarkMode ? AppColors.textDark : AppColors.textLight),
          const SizedBox(width: 10),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Product Image with Swipe Feature
            Container(
              height: MediaQuery.of(context).size.height * 0.4,
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.products.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                    _selectedUnitIndex =
                        0; // Reset unit selection when changing products
                  });
                },
                itemBuilder: (context, index) {
                  final product = widget.products[index];
                  return Hero(
                    tag: "product-image-${product.id}",
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                        child: (product.imageUrl != null &&
                                product.imageUrl!.startsWith('http'))
                            ? Image.network(
                                product.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(
                                  Icons.error,
                                  color:
                                      isDarkMode ? Colors.red[200] : Colors.red,
                                ),
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        isDarkMode
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight,
                                      ),
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                              : null,
                                    ),
                                  );
                                },
                              )
                            : Image.asset(
                                product.imageUrl ??
                                    'assets/images/placeholder.png',
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Page Indicator
            Container(
              height: 28,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.products.length, (index) {
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        // Add your page change logic here
                        // _pageController.animateToPage(index, ...);
                      },
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 250),
                        width: _currentIndex == index ? 20 : 10,
                        height: 10,
                        margin: EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: _currentIndex == index
                              ? (isDarkMode
                                  ? AppColors.primaryDark
                                  : AppColors.primaryLight)
                              : Colors.grey.withOpacity(0.3),
                          boxShadow: _currentIndex == index
                              ? [
                                  BoxShadow(
                                    color: (isDarkMode
                                            ? AppColors.primaryDark
                                            : AppColors.primaryLight)
                                        .withOpacity(0.4),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  )
                                ]

                              : null,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product details
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Delivery time chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? AppColors.primaryDark.withOpacity(0.2)
                                  : AppColors.primaryLight.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              product.timeRemaining ?? "8 MINS",
                              style: TextStyle(
                                color: isDarkMode
                                    ? AppColors.primaryDark
                                    : AppColors.primaryLight,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Product name
                          Text(
                            product.name ?? "Product Name",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode
                                  ? AppColors.textDark
                                  : AppColors.textLight,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Price row
                          Row(
                            children: [
                              Text(
                                '₹${units[_selectedUnitIndex]['price']}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDarkMode
                                      ? AppColors.textDark
                                      : AppColors.textLight,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '₹${units[_selectedUnitIndex]['mrp']}',
                                style: TextStyle(
                                  fontSize: 16,
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${units[_selectedUnitIndex]['discount']}',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isDarkMode
                                      ? AppColors.primaryDark
                                      : AppColors.primaryLight,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Units selection

                    SizedBox(
                      height: Responsive.heightPercentage(context, 10),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: units.length,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          final u = units[index];
                          final isSelected = index == _selectedUnitIndex;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedUnitIndex = index),
                            child: Container(
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(12),
                              width: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: isSelected
                                    ? (isDarkMode
                                        ? AppColors.primaryDark.withOpacity(0.1)
                                        : AppColors.primaryLight
                                            .withOpacity(0.1))
                                    : (isDarkMode
                                        ? Colors.grey[800]
                                        : Colors.grey[100]),
                                border: Border.all(
                                  color: isSelected
                                      ? (isDarkMode
                                          ? AppColors.primaryDark
                                          : AppColors.primaryLight)
                                      : (isDarkMode
                                          ? Colors.grey[700]!
                                          : Colors.grey[300]!),
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    u['label'] ?? '',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isDarkMode
                                          ? AppColors.textDark
                                          : AppColors.textLight,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        '₹${u['price']}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isDarkMode
                                              ? AppColors.textDark
                                              : AppColors.textLight,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '₹${u['mrp']}',
                                        style: const TextStyle(
                                          decoration:
                                              TextDecoration.lineThrough,
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${u['discount']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDarkMode
                                          ? AppColors.primaryDark
                                          : AppColors.primaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Features row
                    Container(
                      height: 100,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: const [
                          SizedBox(width: 16),
                          _FeatureItem("Sourced", "Fresh Daily", Icons.eco),
                          SizedBox(width: 16),
                          _FeatureItem("Quality", "Assured", Icons.verified),
                          SizedBox(width: 16),
                          _FeatureItem(
                              "48 hours", "Replacement", Icons.refresh),
                          SizedBox(width: 16),
                          _FeatureItem("24/7", "Support", Icons.headset_mic),
                          SizedBox(width: 16),
                        ],
                      ),
                    ),

                    Divider(
                      height: 20,
                      color: isDarkMode ? Colors.grey[700] : Colors.grey[300],
                    ),

                    // Highlights
                    ExpansionTile(
                      title: Text(
                        "Highlights",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDarkMode
                              ? AppColors.textDark
                              : AppColors.textLight,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            "No description available",
                            style: TextStyle(
                              color: isDarkMode
                                  ? AppColors.textDark
                                  : AppColors.textLight,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Info
                    ExpansionTile(
                      title: Text(
                        "Info",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDarkMode
                              ? AppColors.textDark
                              : AppColors.textLight,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            "Category: ${product.category ?? 'N/A'}\n"
                            "ID: ${product.id ?? 'N/A'}",
                            style: TextStyle(
                              color: isDarkMode
                                  ? AppColors.textDark
                                  : AppColors.textLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Bottom bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                  ),
                ),
                color: isDarkMode
                    ? AppColors.backgroundDark
                    : AppColors.backgroundLight,
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹${units[_selectedUnitIndex]['price']}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode
                              ? AppColors.textDark
                              : AppColors.textLight,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '₹${units[_selectedUnitIndex]['mrp']}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${units[_selectedUnitIndex]['discount']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDarkMode
                                  ? AppColors.primaryDark
                                  : AppColors.primaryLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Quantity controls or Add button
                  if (currentQuantity > 0)
                    Container(
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? AppColors.primaryDark
                            : AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, color: Colors.white),
                            onPressed: () =>
                                _updateQuantity(currentQuantity - 1),
                          ),
                          Text(
                            '$currentQuantity',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add, color: Colors.white),
                            onPressed: () =>
                                _updateQuantity(currentQuantity + 1),
                          ),
                        ],
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: () {
                        if (widget.products[_currentIndex].id.startsWith('a')) {
                          CustomDialog(
                            context: context,

                            message: "Feature Under Implementation",
                            // title: "Please try later",
                            //  icon: const Icon(Icons.exit_to_app, color: Colors.red, size: 28),
                            buttons: [
                              CustomDialogButton(
                                text: "Cancel",
                                onPressed: () => Navigator.pop(context, false),
                              ),
                              // CustomDialogButton(
                              //   text: "Exit",
                              //   onPressed: () => Navigator.pop(context, true),
                              //   textColor: Colors.red,
                              //   borderColor: Colors.red.withValues(alpha:0.5),
                              //   isBold: true,
                              // ),
                            ],
                          ).show();
                        } else {
                          _addToCart();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode
                            ? AppColors.primaryDark
                            : AppColors.primaryLight,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                      child: Text(
                        'ADD',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _FeatureItem(this.title, this.subtitle, this.icon);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return SizedBox(
      width: 80,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isDarkMode ? AppColors.primaryDark : AppColors.primaryLight,
            size: 28,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? AppColors.textDark : AppColors.textLight,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}
