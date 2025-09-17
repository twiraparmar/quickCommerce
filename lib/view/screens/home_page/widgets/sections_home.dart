
import 'package:blinkit_clone/view/screens/product_detail/product_detail.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../data/hive_storage/cart_Service.dart';
import '../../../../data/hive_storage/favorite_storage.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/providers/favorite_provider.dart';
import '../../../../data/providers/theme_provider.dart';

class CategoryItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const CategoryItem({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(Responsive.widthPercentage(context, 2)),
      child: Column(
        children: [
          CircleAvatar(
            radius: Responsive.widthPercentage(context, 8),
            backgroundColor: Colors.green[100],
            child: Icon(
              icon,
              size: Responsive.fontSize(context, 20),
              color: Color(0xff0C831F),
            ),
          ),
          SizedBox(height: Responsive.heightPercentage(context, 0.5)),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 12),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomProductCard extends StatefulWidget {
  final String name;
  final String timeRemaining;
  final String discount;
  final String currentPrice;
  final String originalPrice;
  final String imageUrl;
  final String category;
  final String id;
  final List<Product> productList;
  final int index;

  // Customization options
  final bool showFavoriteButton;
  final bool showCartButton;
  final bool showCategory;
  final bool showTimeRemaining;
  final bool showDiscount;
  final double imageHeightRatio;
  final bool useProviderForFavorites;
  final CartService? cartService;
  final FavoritesService? favoritesService;

  // Height customization options
  final double? fixedHeight;
  final double? fixedWidth;
  final double? imageHeight;
  final double? imageWidth;
  final BoxFit imageFit;

  const CustomProductCard({
    super.key,
    required this.name,
    required this.timeRemaining,
    required this.discount,
    required this.currentPrice,
    required this.originalPrice,
    required this.imageUrl,
    required this.category,
    required this.id,
    required this.productList,
    required this.index,
    this.showFavoriteButton = true,
    this.showCartButton = true,
    this.showCategory = true,
    this.showTimeRemaining = true,
    this.showDiscount = true,
    this.imageHeightRatio = 0.7,
    this.useProviderForFavorites = false,
    this.cartService,
    this.favoritesService,

    // Height customization
    this.fixedHeight,
    this.fixedWidth,
    this.imageHeight,
    this.imageWidth,
    this.imageFit = BoxFit.cover,
  });

  @override
  State<CustomProductCard> createState() => _CustomProductCardState();
}

class _CustomProductCardState extends State<CustomProductCard> {
  late final CartService _cartService;
  late final FavoritesService? _favoritesService;
  bool _isInCart = false;
  bool _isFavorite = false;
  int _quantity = 0;
  bool _isFavoriteLoading = false;
  bool _showLottieAnimation = false;
  bool _animationCompleted = false;
  bool _isAddingToFavorites = false;

  @override
  void initState() {
    super.initState();

    // Initialize services
    _cartService = widget.cartService ?? CartService();
    _favoritesService = widget.favoritesService;

    _initCart();

    // Only initialize favorites if using service (not provider)
    if (!widget.useProviderForFavorites && widget.showFavoriteButton) {
      _initFavorites();
    }
  }

  Future<void> _initCart() async {
    if (!widget.showCartButton) return;

    try {
      final cartBox = await _cartService.productBox;
      _checkIfInCart(cartBox);
      cartBox.listenable().addListener(() => _checkIfInCart(cartBox));
    } catch (e) {
      debugPrint('Error initializing cart: $e');
    }
  }

  Future<void> _initFavorites() async {
    if (!widget.showFavoriteButton || _favoritesService == null) return;

    try {
      final favoritesBox = await _favoritesService.favoriteBox;
      _checkIfFavorite(favoritesBox);
      favoritesBox
          .listenable()
          .addListener(() => _checkIfFavorite(favoritesBox));
    } catch (e) {
      debugPrint('Error initializing favorites: $e');
    }
  }

  void _checkIfInCart(Box<Product> cartBox) {
    final product = cartBox.get(widget.id);
    if (mounted) {
      setState(() {
        _isInCart = product != null;
        _quantity = product?.quantity ?? 0;
      });
    }
  }

  void _checkIfFavorite(Box<Product> favoritesBox) {
    final isFavorite = favoritesBox.containsKey(widget.id);
    if (mounted) {
      setState(() {
        _isFavorite = isFavorite;
      });
    }
  }

  Future<void> _toggleFavoriteService() async {
    if (_isFavoriteLoading || _favoritesService == null) return;

    final isAdding = !_isFavorite;

    setState(() {
      _isFavoriteLoading = true;
      _isAddingToFavorites = isAdding;
      _showLottieAnimation = isAdding;
      _animationCompleted = false;
    });

    try {
      if (_isFavorite) {
        await _favoritesService.removeFromFavorites(widget.id);
      } else {
        final product = Product(
          id: widget.id,
          name: widget.name,
          price: widget.currentPrice,
          imageUrl: widget.imageUrl,
          quantity: 1,
          discount: widget.discount,
          timeRemaining: widget.timeRemaining,
          originalPrice: widget.originalPrice,
          category: widget.category,
        );
        await _favoritesService.addToFavorites(product);
      }
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
    } finally {
      if (!_isAddingToFavorites && mounted) {
        setState(() {
          _isFavoriteLoading = false;
        });
      }
    }
  }

  Future<void> _toggleFavoriteProvider() async {
    final favoritesProvider =
        Provider.of<FavoritesProvider>(context, listen: false);

    try {
      final isAdding = !favoritesProvider.isFavorite(widget.id);

      setState(() {
        _isAddingToFavorites = isAdding;
        _showLottieAnimation = isAdding;
        _animationCompleted = false;
      });

      final product = Product(
        id: widget.id,
        name: widget.name,
        price: widget.currentPrice,
        imageUrl: widget.imageUrl,
        quantity: 1,
        discount: widget.discount,
        timeRemaining: widget.timeRemaining,
        originalPrice: widget.originalPrice,
        category: widget.category,
      );
      await favoritesProvider.toggleFavorite(product);

      if (!isAdding && mounted) {
        setState(() {
          _showLottieAnimation = false;
        });
      }
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      if (mounted) {
        setState(() {
          _showLottieAnimation = false;
        });
      }
    }
  }

  void _onAnimationComplete() {
    if (mounted) {
      setState(() {
        _animationCompleted = true;
        _showLottieAnimation = false;
        _isFavoriteLoading = false;
      });
    }
  }

  double _calculateImageHeight(double containerWidth) {
    // Priority: fixed image height > fixed container height > ratio-based height
    if (widget.imageHeight != null) {
      return widget.imageHeight!;
    } else if (widget.fixedHeight != null) {
      // If fixed height is set, calculate image height accordingly
      return widget.fixedHeight! * 0.6; // 60% of card height for image
    } else {
      return containerWidth * widget.imageHeightRatio;
    }
  }

  double _calculateImageWidth(double containerWidth) {
    return widget.imageWidth ?? containerWidth;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final favoritesProvider = widget.useProviderForFavorites
        ? Provider.of<FavoritesProvider>(context)
        : null;


    final isFavorite = widget.useProviderForFavorites
        ? favoritesProvider?.isFavorite(widget.id) ?? false
        : _isFavorite;

    return GestureDetector(
      onTap: () {
        print("product-image-${widget.productList[widget.index].id} ");
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailPage(
              products: widget.productList,
              initialIndex: widget.index,
            ),
          ),
        );
      },
      child: Container(
        width: widget.fixedWidth,
        height: widget.fixedHeight,
        margin: EdgeInsets.symmetric(
          vertical: 8,
          horizontal: isSmallScreen ? 4 : 8,
        ),
        decoration: BoxDecoration(
          color: theme.cardColor, // Use theme's card color for proper background
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final containerWidth = constraints.maxWidth;
            final imageHeight = _calculateImageHeight(containerWidth);
            final imageWidth = _calculateImageWidth(containerWidth);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image Section with Hero
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Hero widget wrapping the image
                    Hero(
                      tag:
                          'product-image-${widget.productList[widget.index].id}', // Unique tag
                      child: Material(
                        type: MaterialType.transparency,
                        child: Container(
                          height: imageHeight,
                          width: imageWidth,
                          decoration: BoxDecoration(
                            color: theme.cardColor.withOpacity(0.1), // Light background for image container
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              topRight: Radius.circular(12),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                            child: widget.imageUrl.startsWith('http')
                                ? Image.network(
                                    widget.imageUrl,
                                    fit: widget.imageFit,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.image,
                                          color: Colors.grey),
                                    ),
                                  )
                                : Image.asset(
                                    widget.imageUrl,
                                    fit: widget.imageFit,
                                  ),
                          ),
                        ),
                      ),
                    ),

                    // Favorite icon (top right)
                    if (widget.showFavoriteButton)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => widget.useProviderForFavorites
                              ? _toggleFavoriteProvider()
                              : _toggleFavoriteService(),
                          child: Container(
                            width: 32,
                            height: 32,
                            child: _showLottieAnimation && _isAddingToFavorites
                                ? Lottie.asset(
                                    'assets/lottie/favorite_lottie.json',
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.cover,
                                    onLoaded: (composition) {
                                      Future.delayed(composition.duration, () {
                                        _onAnimationComplete();
                                      });
                                    },
                                  )
                                : (widget.useProviderForFavorites
                                        ? favoritesProvider?.isLoading ?? false
                                        : _isFavoriteLoading)
                                    ? Center(
                                        child: SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.red,
                                            ),
                                          ),
                                        ),
                                      )
                                    : Icon(
                                        isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: isFavorite
                                            ? Colors.red
                                            : Colors.grey[700],
                                        size: 20,
                                      ),
                          ),
                        ),
                      ),

                    // Quantity selector (bottom right)
                    if (widget.showCartButton)
                      Positioned(
                        bottom: -12,
                        right: 8,
                        child: _isInCart
                            ? _buildQuantitySelector(isSmallScreen)
                            : SizedBox(
                                width: isSmallScreen ? 56 : 64,
                                height: 32,
                                child: _buildAddToCartButton(isSmallScreen),
                              ),
                      ),
                  ],
                ),

                // Content Section
                if (widget.fixedHeight != null)
                  Expanded(
                    child: _buildContentSection(isSmallScreen),
                  )
                else
                  _buildContentSection(isSmallScreen),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContentSection(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Category label
          if (widget.showCategory)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 6 : 10,
                vertical: isSmallScreen ? 4 : 6,
              ),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                widget.category.toUpperCase(),
                style: TextStyle(
                  fontSize: isSmallScreen ? 10 : 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),

          if (widget.showCategory) SizedBox(height: isSmallScreen ? 4 : 8),

          // Product name
          Text(
            widget.name,
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          SizedBox(height: isSmallScreen ? 4 : 8),

          // Time remaining and discount
          if (widget.showTimeRemaining || widget.showDiscount)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (widget.showTimeRemaining)
                  Text(
                    widget.timeRemaining,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 10 : 12,
                      color: Colors.grey,
                    ),
                  ),
                if (widget.showDiscount && !isSmallScreen)
                  Text(
                    widget.discount,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),

          if (widget.showTimeRemaining || widget.showDiscount)
            SizedBox(height: isSmallScreen ? 4 : 8),

          // Price section
          Row(
            children: [
              Text(
                '₹${widget.currentPrice}',
                style: TextStyle(
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: isSmallScreen ? 4 : 8),
              Text(
                '₹${widget.originalPrice}',
                style: TextStyle(
                  fontSize: isSmallScreen ? 10 : 12,
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ),

          if (isSmallScreen && widget.showDiscount) SizedBox(height: 4),
          if (isSmallScreen && widget.showDiscount)
            Text(
              widget.discount,
              style: TextStyle(
                fontSize: 10,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAddToCartButton(bool isSmallScreen) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return OutlinedButton(
      onPressed: () async {
        await _cartService.addProductToCart
          (Product(
          id: widget.id,
          name: widget.name,
          price: widget.currentPrice,
          imageUrl: widget.imageUrl,
          quantity: 1,
          discount: widget.discount,
          timeRemaining: widget.timeRemaining,
          originalPrice: widget.originalPrice,
          category: widget.category,
        ));
      },
      style: ButtonStyle(
        minimumSize:
            WidgetStateProperty.all<Size>(Size(isSmallScreen ? 40 : 64, 32)),
        padding: WidgetStateProperty.all<EdgeInsets>(EdgeInsets.zero),
        side: WidgetStateProperty.all<BorderSide>(
          BorderSide(
            color: AppColors.primaryLight,
            width: 1.5,
          ),
        ),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        backgroundColor: themeProvider.isDarkMode
            ? WidgetStateProperty.all<Color>(Colors.black87)
            : WidgetStateProperty.all<Color>(Colors.white),
        overlayColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) {
            if (states.contains(WidgetState.pressed)) {
              return AppColors.primaryLight.withValues(alpha:0.2);
            }
            return Colors.transparent;
          },
        ),
        foregroundColor: WidgetStateProperty.all<Color>(AppColors.primaryLight),
      ),
      child: Text(
        'ADD',
        style: TextStyle(
            fontSize: isSmallScreen ? 12 : 14,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryLight),
      ),
    );
  }

  Widget _buildQuantitySelector(bool isSmallScreen) {
    return Container(
      height: 28, // Reduced height
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [
            Color(0xff1DAF37),
            Color(0xff0C831F),
            Color(0xff076318),
          ],
          stops: [0.0, 0.5, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrease button
          GestureDetector(
            onTap: () async {
              if (_quantity > 1) {
                await _cartService.updateProductQuantity(widget.id, _quantity - 1);
              } else {
                await _cartService.removeProductFromCart(widget.id);
              }
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.remove, size: 14, color: Colors.white),
            ),
          ),

          Text(
            '$_quantity',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          // Increase button
          GestureDetector(
            onTap: () async {
              await _cartService.updateProductQuantity(widget.id, _quantity + 1);
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.add, size: 14, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class OfferCard extends StatelessWidget {
  final String discount;
  final String description;
  final Color color;

  const OfferCard({
    super.key,
    required this.discount,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Card(
      color: color,
      margin: EdgeInsets.all(Responsive.widthPercentage(context, 2.5)),
      child: Padding(
        padding: EdgeInsets.all(Responsive.widthPercentage(context, 5)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              discount,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 22),
                fontWeight: FontWeight.bold,
                color: themeProvider.isDarkMode ? Colors.black : Colors.black,
              ),
            ),
            Text(
              description,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 14),
                color: themeProvider.isDarkMode ? Colors.black : Colors.black,
              ),
            ),
            SizedBox(height: Responsive.heightPercentage(context, 2)),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xff0C831F),
              ),
              child: Text(
                'Shop Now',
                style: TextStyle(
                    fontSize: Responsive.fontSize(context, 12),
                    color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAllTap; // Nullable

  const SectionHeader({
    super.key,
    required this.title,
    this.onViewAllTap, // Optional now
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.widthPercentage(context, 5),
        vertical: Responsive.heightPercentage(context, 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 18),
              fontWeight: FontWeight.bold,
            ),
          ),
          // Only show button if onViewAllTap is not null
          if (onViewAllTap != null)
            TextButton(
              onPressed: onViewAllTap,
              child: Text(
                'View All',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: Responsive.fontSize(context, 14),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
