import 'package:blinkit_clone/data/app_data.dart';
import 'package:blinkit_clone/data/models/category_model.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:lottie/lottie.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/custom_image_class.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/hive_storage/cart_Service.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/theme_provider.dart';
import '../cart/cart.dart';
import '../home_page/widgets/sections_home.dart';

class ProductScreen extends StatefulWidget {
  final SubCategory subCategory;

  ProductScreen({required this.subCategory});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final List<SubCategory> sidebarItems = [
    SubCategory(
        id: 1,
        name: "Fresh Vegetables",
        imageUrl: "assets/images/demo_image.jpg"),
    SubCategory(
        id: 2, name: "Fresh Fruits", imageUrl: "assets/images/demo_image.jpg"),
    SubCategory(
        id: 3, name: "Exotics", imageUrl: "assets/images/demo_image.jpg"),
    SubCategory(
        id: 4,
        name: "Coriander & Others",
        imageUrl: "assets/images/demo_image.jpg"),
    SubCategory(
        id: 5,
        name: "Flowers & Leaves",
        imageUrl: "assets/images/demo_image.jpg"),
    SubCategory(
        id: 6, name: "Seasonal", imageUrl: "assets/images/demo_image.jpg"),
  ];

  final CartService _cartService = CartService();
  final List<Product> products = AppData.products;

  int _selectedCategoryIndex = 0; // Track selected category
  Box<Product>? _cartBox;

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    _cartBox = await _cartService.productBox;
    setState(() {});
  }

  // Filter products based on selected category
  List<Product> getFilteredProducts() {
    if (_selectedCategoryIndex == 0) {
      return products; // Show all products for first category
    }

    // For demonstration, filter by category name
    final selectedCategory = sidebarItems[_selectedCategoryIndex];
    return products.where((product) {
      // Handle null category by returning false
      if (product.category == null) return false;

      // Ensure both strings are lowercase for case-insensitive comparison
      return product.category!
          .toLowerCase()
          .contains(selectedCategory.name.toLowerCase());
    }).toList();
  }

  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final theme = Theme.of(context);
    final filteredProducts = getFilteredProducts();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: Navigator.of(context).canPop()
            ? IconButton(
          icon: const Icon(Icons.arrow_back,),
          onPressed: () {
            Navigator.of(context).pop();
          },
        )
            : null,
        centerTitle: true,
        title: Text(
          sidebarItems[_selectedCategoryIndex].name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: Icon(
              Icons.search,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Row(
          children: [
            /// Sidebar
            Container(
              width: 80,
              color: themeProvider.isDarkMode ? Colors.black26 : Colors.grey[50],
              child: ListView.separated(
                padding: EdgeInsets.symmetric(vertical: 8),
                itemCount: sidebarItems.length,
                separatorBuilder: (context, index) => SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = sidebarItems[index];
                  final isSelected = index == _selectedCategoryIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategoryIndex = index;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: isSelected
                            ? Border(
                          right: BorderSide( // Changed from left to right
                            color: Colors.green,
                            width: 3, // Thick line
                          ),
                        )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 2,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: CircleAvatar(
                                radius: 20,
                                backgroundImage: item.imageUrl.startsWith('http')
                                    ? NetworkImage(item.imageUrl)
                                    : AssetImage(item.imageUrl) as ImageProvider,
                              ),
                            ),
                          ),
                          SizedBox(height: 4),
                          SizedBox(
                            width: 70,
                            child: Text(
                              item.name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? Colors.green
                                    : themeProvider.isDarkMode
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                          // Removed the dot indicator below
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            /// Main Section
            Expanded(
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Header & Filters
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              FilterChip(
                                label: Text("Filters",
                                    style: TextStyle(color: Colors.white)),
                                onSelected: (_) {},
                                backgroundColor: Colors.green,
                              ),
                              SizedBox(width: 8),
                              FilterChip(
                                label: Text(
                                  "Sort",
                                ),
                                onSelected: (_) {},
                              ),
                              SizedBox(width: 8),
                              FilterChip(
                                label: Text(
                                  "Banana 🍌",
                                ),
                                onSelected: (_) {},
                              ),
                              SizedBox(width: 8),
                              FilterChip(
                                label: Text(
                                  "Apple 🍎",
                                ),
                                onSelected: (_) {},
                              ),
                            ],
                          ),
                        ),
                      ),

                      /// Banner
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          border: Border.all(color: Colors.green[100]!),
                        ),
                        child: Center(
                          child: Text(
                            "Special ${sidebarItems[_selectedCategoryIndex].name.toLowerCase()}\nGet the best quality products",
                            style: TextStyle(
                              color: Color(0xff0C831F),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),

                      /// Products Grid
                      Expanded(
                        child: filteredProducts.isEmpty
                            ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Lottie.asset(
                                'assets/lottie/no_data.json',
                                width: 200,
                                height: 200,
                                repeat: true,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                "No products found in this category",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        )
                            : GridView.builder(
                          padding: EdgeInsets.all(12),
                          itemCount: filteredProducts.length,
                          gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.55,
                          ),
                          itemBuilder: (context, index) {
                            final product = filteredProducts[index];
                            return CustomProductCard(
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
                              productList: filteredProducts,
                              index: index,
                              showFavoriteButton: true,
                              showCartButton: true,
                              useProviderForFavorites: true,
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  /// Floating Cart Button
                  Positioned(
                    bottom: 16,
                    left: 35,
                    right: 35,
                    child: ValueListenableBuilder<Box<Product>?>(
                      valueListenable: _cartBox?.listenable() ??
                          ValueNotifier<Box<Product>?>(null),
                      builder: (context, box, _) {
                        if (box == null || box.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final itemCount = box.length;
                        final totalItems = box.values
                            .fold(0, (sum, item) => sum + item.quantity);
                        final cartItems = box.values.toList().take(3).toList();
                        return GestureDetector(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => CartPage())),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Color(0xff0C831F),
                              borderRadius: BorderRadius.circular(50),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Stacked product images
                                SizedBox(
                                  width: 60,
                                  height: 40,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      for (int i = 0; i < cartItems.length; i++)
                                        Positioned(
                                          left: i * 15,
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Color(0xff0C831F),
                                                width: 2,
                                              ),
                                            ),
                                            child: ClipOval(
                                              child: cartItems[i]
                                                  .imageUrl
                                                  .startsWith('http')
                                                  ? Image.network(
                                                cartItems[i].imageUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                const Icon(
                                                    Icons.shopping_bag),
                                              )
                                                  : Image.asset(
                                                cartItems[i].imageUrl,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (itemCount > 3)
                                        Positioned(
                                          left: 45,
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.white,
                                              border: Border.all(
                                                color: Color(0xff0C831F),
                                                width: 2,
                                              ),
                                            ),
                                            child: Center(
                                              child: Text(
                                                '+${itemCount - 3}',
                                                style: TextStyle(
                                                  color: Color(0xff0C831F),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 30),

                                // Cart info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'View Cart',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        '$totalItems Items',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Arrow icon
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xff0C831F),
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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

class ProductTile extends StatefulWidget {
  final Product product;

  const ProductTile({
    Key? key,
    required this.product,
  }) : super(key: key);

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  late final CartService _cartService;
  bool _isInCart = false;
  bool _isLoading = false;
  int _quantity = 0;

  @override
  void initState() {
    super.initState();
    _cartService = CartService();
    _initCart();
  }

  Future<void> _initCart() async {
    try {
      final cartBox = await _cartService.productBox;
      _checkIfInCart(cartBox);
      cartBox.listenable().addListener(_checkIfInCart);
      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error initializing cart: $e');
      setState(() => _isLoading = false);
    }
  }

  void _checkIfInCart([Box<Product>? box]) async {
    if (box == null) {
      box = await _cartService.productBox;
    }

    final product = box.get(widget.product.id);
    if (mounted) {
      setState(() {
        _isInCart = product != null;
        _quantity = product?.quantity ?? 0;
      });
    }
  }

  @override
  void dispose() {
    _cartService.productBox.then((box) {
      box.listenable().removeListener(_checkIfInCart);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: EdgeInsets.all(Responsive.widthPercentage(context, 2.5)),
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? Colors.black26 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha:0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: 1,
                child: widget.product.imageUrl.startsWith('http')
                    ? Image.network(
                        widget.product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.shopping_bag,
                              color: Colors.grey),
                        ),
                      )
                    : Image.asset(
                        widget.product.imageUrl,
                        fit: BoxFit.cover,
                      ),
              ),
            ),

            // Product Details
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  SizedBox(
                    height: 20,
                    child: Marquee(
                      text: widget.product.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: Responsive.fontSize(context, 14),
                      ),
                      pauseAfterRound: const Duration(seconds: 1),
                      velocity: 50,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Price
                  Text(
                    "₹${widget.product.price}",
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 16),
                      fontWeight: FontWeight.bold,
                      color: Color(0xff0C831F),
                    ),
                  ),

                  const SizedBox(height: 8),
                  // Add to Cart or Quantity Selector
                  _isLoading
                      ? const CircularProgressIndicator()
                      : _isInCart
                          ? _buildQuantitySelector()
                          : _buildAddToCartButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddToCartButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          setState(() => _isLoading = true);
          try {
            await _cartService.addProductToCart(Product(
              id: widget.product.id,
              name: widget.product.name,
              price: widget.product.price,
              imageUrl: widget.product.imageUrl,
              quantity: 1,
            ));
            _checkIfInCart();
          } catch (e) {
            debugPrint('Error adding to cart: $e');
          } finally {
            if (mounted) {
              setState(() => _isLoading = false);
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xff0C831F),
          padding: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          'ADD TO CART',
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 12),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildQuantitySelector() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Container(
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? Colors.black38 : Colors.green[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.remove, color: Color(0xff0C831F)),
            onPressed: () async {
              setState(() => _isLoading = true);
              try {
                if (_quantity > 1) {
                  await _cartService.updateProductQuantity(
                      widget.product.id, _quantity - 1);
                  _checkIfInCart();
                } else {
                  await _cartService.removeProductFromCart(widget.product.id);
                  _checkIfInCart();
                  // Show snackbar if needed
                }
              } catch (e) {
                debugPrint('Error updating quantity: $e');
              } finally {
                if (mounted) {
                  setState(() => _isLoading = false);
                }
              }
            },
          ),
          Text(
            '$_quantity',
            style: TextStyle(
              color: themeProvider.isDarkMode ? Colors.white : Colors.black,
              fontSize: Responsive.fontSize(context, 14),
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: Icon(Icons.add, color: Color(0xff0C831F)),
            onPressed: () async {
              setState(() => _isLoading = true);
              try {
                await _cartService.updateProductQuantity(
                    widget.product.id, _quantity + 1);
                _checkIfInCart();
              } catch (e) {
                debugPrint('Error updating quantity: $e');
              } finally {
                if (mounted) {
                  setState(() => _isLoading = false);
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
