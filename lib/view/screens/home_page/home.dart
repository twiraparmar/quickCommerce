import 'dart:async';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:blinkit_clone/data/hive_storage/cart_Service.dart';
import 'package:blinkit_clone/data/providers/address_provider.dart';
import 'package:blinkit_clone/view/screens/home_page/section_pages/groccery_essentials_page.dart';
import 'package:blinkit_clone/view/screens/home_page/section_pages/grocerry_kitchen.dart';
import 'package:blinkit_clone/view/screens/home_page/section_pages/newly_launched.dart';
import 'package:blinkit_clone/view/screens/home_page/section_pages/popular_products_page.dart';
import 'package:blinkit_clone/view/screens/home_page/section_pages/special_offer_page.dart';
import 'package:blinkit_clone/view/screens/home_page/widgets/address_bottomsheet.dart';
import 'package:blinkit_clone/view/screens/home_page/widgets/animated_search.dart';
import 'package:blinkit_clone/view/screens/home_page/widgets/featured_category.dart';
import 'package:blinkit_clone/view/screens/home_page/widgets/sections_home.dart';
import 'package:blinkit_clone/view/screens/profile/profile_screen.dart';
import 'package:blinkit_clone/view/screens/wishlist/wishlist_screen.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/custom_image_class.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/app_data.dart';
import '../../../data/hive_storage/favorite_storage.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/theme_provider.dart';
import '../cart/cart.dart';
import '../category/category_screen.dart';

class HomePage extends StatefulWidget {
  final ScrollController? scrollController; // Add this line

  const HomePage({super.key, this.scrollController}); // Modify constructor

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController; // Change to late
  bool _showBottomNavBar = true;
  double _lastScrollPosition = 0;
  final CartService _cartService = CartService();
  late final FavoritesService _favoritesService;
  late ValueNotifier<List<Product>> _favoritesNotifier;
  Box<Product>? _cartBox;
  late ValueNotifier<int> _cartItemCountNotifier;
  bool _showTopBar = true;
  double _topBarHeight = 250;
  final double _minTopBarHeight = 75; // Height when only tab bar is visible
  double _lastScrollOffset = 0;

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {});
    }
  }

  Future<void> _loadSavedAddress() async {
    final addressProvider =
        Provider.of<AddressProvider>(context, listen: false);
    await addressProvider.loadSavedAddress();
  }

  Future<void> _initFavorites() async {
    final favoritesBox = await _favoritesService.favoriteBox;
    _favoritesNotifier.value = favoritesBox.values.toList();

    // Listen to changes in the favorites box
    favoritesBox.listenable().addListener(() {
      _favoritesNotifier.value = favoritesBox.values.toList();
    });
  }

  late TabController _tabController;
  final List<Color> _tabBackgroundColors = AppData.tabBackgroundColors;
  final List<Map<String, dynamic>> _tabs = AppData.tabs;

  final List<Map<String, dynamic>> imageCards = AppData.imageCards;
  final List<Product> groceryItems = AppData.groceryItems;
  final List<Product> popularProducts = AppData.popularProducts;
  final List<String> _tabBackgroundImages = AppData.tabBackgroundImages;

  final ValueNotifier<Color> _appBarColor =
      ValueNotifier<Color>(Colors.transparent);
  final ValueNotifier<Color> _textColor = ValueNotifier<Color>(Colors.black);
  final ValueNotifier<bool> _isScrolled = ValueNotifier<bool>(false);
  @override
  void initState() {
    super.initState();
    _cartItemCountNotifier = ValueNotifier<int>(0);
    _favoritesService = FavoritesService();
    _favoritesNotifier = ValueNotifier<List<Product>>([]);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    _initHive();
    _initFavorites();
    _loadSavedAddress();
    // Use provided scroll controller or create local one
    _scrollController = widget.scrollController ?? ScrollController();

    // Initialize TabController with initial index 0 (first tab selected)
    _tabController =
        TabController(length: _tabs.length, vsync: this, initialIndex: 0);

    _tabController.addListener(_handleTabChange);
    _scrollController.addListener(_handleScroll);
    _scrollController.addListener(_handleTopBarAnimation);
    _appBarColor.value = _tabBackgroundColors[_tabController.index];
    // Force a rebuild after initialization to ensure first tab is selected
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {});
    });
  }
  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.removeListener(_handleTopBarAnimation);

    // Only dispose if it's a local controller
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }

    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    _cartBox?.listenable().removeListener(_updateCartCount);
    _cartItemCountNotifier.dispose();
    super.dispose();
  }

  // Add this method to handle smooth top bar animation
  void _handleTopBarAnimation() {
    final currentOffset = _scrollController.offset;
    const scrollThreshold = 30.0;

    if (currentOffset > _lastScrollOffset &&
        currentOffset > scrollThreshold &&
        _showTopBar) {
      // Scrolling down - hide top bar
      setState(() {
        _showTopBar = false;
      });
    } else if (currentOffset < _lastScrollOffset && !_showTopBar) {
      // Scrolling up - show top bar
      setState(() {
        _showTopBar = true;
      });
    }

    _lastScrollOffset = currentOffset;
  }

  void _handleScroll() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    if (_scrollController.position.pixels > 100) {
      if (themeProvider.isDarkMode) {
        _appBarColor.value = Colors.black;
        _textColor.value = Colors.black;
        _isScrolled.value = false;
      } else {
        _appBarColor.value = Color(0xFFE8F5E9).withValues(alpha: 0.3);
        _textColor.value = Colors.black;
        _isScrolled.value = true;
      }
    } else {
      _appBarColor.value = _tabBackgroundColors[_tabController.index];
      _textColor.value = Colors.black;
      _isScrolled.value = false;
    }
  }

  Future<void> _initHive() async {
    _cartBox = await _cartService.productBox;
    _updateCartCount();
    _cartBox?.listenable().addListener(_updateCartCount);
    setState(() {});
  }

  void _updateCartCount() {
    _cartItemCountNotifier.value = _cartBox?.length ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return SafeArea(
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(_showTopBar ? 270 : _minTopBarHeight),
          child: ValueListenableBuilder<Color>(
            valueListenable: _appBarColor,
            builder: (context, color, _) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                height: _showTopBar ? 230 : _minTopBarHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // // 🌧 Rain background (full AppBar area)
                    // _showTopBar && (_minTopBarHeight != 75))
                    //     ? Lottie.asset(
                    //         "assets/lottie/FkNEldncf5.json",
                    //         fit: BoxFit.cover,
                    //         repeat: true,
                    //       )
                    //     : SizedBox.shrink(),
                    // Overlay color (optional – if you want to tint the rain)
                    themeProvider.isDarkMode
                        ? SizedBox()
                        : Container(color: color.withOpacity(0.4)),
                    // Foreground content (your bars)
                    OverflowBox(
                      alignment: Alignment.topCenter,
                      maxHeight: 260,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: _showTopBar ? 1.0 : 0.0,
                            child: Visibility(
                              visible: _showTopBar,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildTopBar(),
                                  _buildSearchBar(),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          ),
                          _buildTabBar(),

                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        body: Stack(
          children: [

            // Main scrollable content
            Consumer<ThemeProvider>(builder: (context, themeProvovider, _) {
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              // Background image that resizes based on content height
                              Positioned.fill(
                                child: AnimatedSwitcher(
                                  duration: Duration(milliseconds: 300),
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      return Container(
                                          key: ValueKey<int>(
                                              _tabController.index),
                                          height:
                                              null, // Let it grow based on content
                                          decoration: BoxDecoration(
                                            color: themeProvovider.isDarkMode
                                                ? Colors.black26
                                                : _tabBackgroundColors[
                                                    _tabController.index],
                                          ));
                                    },
                                  ),
                                ),
                              ),
                              // Foreground content
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  //  SizedBox(height: 20),
                                  _buildDynamicTabBarContent(), // <- Auto grows based on data
                                  //  SizedBox(height: 50),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          _buildImageSlider(),
                          SectionHeader(
                            title: 'Featured Products',
                          ),
                          _buildImageCardsSection(),
                          SectionHeader(
                            title: 'Events this week',
                          ),
                          _buildThreeImageLayout(),
                          SectionHeader(
                            title: 'Grocery & Kitchen',
                            onViewAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const GroceryKitchenPage()),
                              );
                            },
                          ),
                          _buildGroceriesAndKitchenContent(),
                          FeaturedCategorySection(
                            categoryName: 'Grocery Essentials',
                            backgroundImageUrl: 'assets/images/background.jpg',
                            products: groceryItems,
                          ),
                          SectionHeader(
                            title: 'Popular Products',
                            onViewAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const PopularProductsPage()),
                              );
                            },
                          ),

                          SizedBox(
                            height: Responsive.heightPercentage(context, 35),
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: popularProducts.length,
                              itemBuilder: (context, index) {
                                final product = popularProducts[index];
                                return Container(
                                  width:
                                      Responsive.widthPercentage(context, 46),
                                  child: CustomProductCard(
                                    // fixedHeight: 200,
                                    // fixedWidth: 150,
                                    imageFit: BoxFit.cover,
                                    name: product.name,
                                    imageUrl: product.imageUrl,
                                    id: product.id,
                                    timeRemaining:
                                        product.timeRemaining.toString(),
                                    discount: product.discount.toString(),
                                    currentPrice: product.price,
                                    originalPrice:
                                        product.originalPrice.toString(),
                                    category: product.category.toString(),
                                    productList:
                                        popularProducts, // Pass the entire product list
                                    index: index,
                                    showFavoriteButton: true,
                                    showCartButton: true,
                                    imageHeightRatio: 0.7,
                                    useProviderForFavorites: true,
                                  ),
                                );
                              },
                            ),
                          ),
                          ValueListenableBuilder<List<Product>>(
                            valueListenable: _favoritesNotifier,
                            builder: (context, favorites, _) {
                              if (favorites.isEmpty) {
                                return SizedBox
                                    .shrink(); // Hide section if no favorites
                              }
                              return Column(
                                children: [
                                  SectionHeader(
                                    title: 'Your Wishlist',
                                    onViewAllTap: () {
                                      setState(() {});
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  WishlistPage()));
                                    },
                                  ),
                                  SizedBox(
                                    height: Responsive.heightPercentage(
                                        context, 35),
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: favorites.length,
                                      itemBuilder: (context, index) {
                                        final product = favorites[index];

                                        return Container(
                                          width: Responsive.widthPercentage(
                                              context, 46),
                                          child: CustomProductCard(
                                            imageFit: BoxFit.cover,
                                            name: product.name,
                                            imageUrl: product.imageUrl,
                                            id: product.id,
                                            timeRemaining: '24 HRS',
                                            discount: 'SAVED',
                                            currentPrice: product.price,
                                            originalPrice:
                                                (double.parse(product.price) *
                                                        1.5)
                                                    .toStringAsFixed(0),
                                            category: 'Wishlist',
                                            // ✅ Pass list of maps instead of mapping on a single product
                                            productList: favorites,
                                            index: index,
                                            showFavoriteButton: true,
                                            showCartButton: true,
                                            imageHeightRatio: 0.7,
                                            useProviderForFavorites: true,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          SectionHeader(
                            title: 'Special Offers',
                            onViewAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const SpecialOffersPage()),
                              );
                            },
                          ),
                          SizedBox(
                            height: Responsive.heightPercentage(context, 25),
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                SizedBox(
                                  width:
                                      Responsive.widthPercentage(context, 70),
                                  child: OfferCard(
                                    discount: '20% OFF',
                                    description: 'On all snacks',
                                    color: Colors.orange[100]!,
                                  ),
                                ),
                                SizedBox(
                                  width:
                                      Responsive.widthPercentage(context, 70),
                                  child: OfferCard(
                                    discount: 'Buy 1 Get 1',
                                    description: 'On beverages',
                                    color: Colors.blue[100]!,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SectionHeader(
                            title: 'Grocery Essentials',
                            onViewAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const GroceryEssentialsPage()),
                              );
                            },
                          ),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            childAspectRatio: 0.58,
                            padding: EdgeInsets.all(
                                Responsive.widthPercentage(context, 2.5)),
                            children:
                                List.generate(groceryItems.length, (index) {
                              final item = groceryItems[index];
                              return CustomProductCard(
                                // imageHeight: 120,
                                // imageWidth: 120,
                                imageFit: BoxFit.cover,
                                name: item.name,
                                imageUrl: item.imageUrl,
                                id: item.id,
                                timeRemaining: item.timeRemaining.toString(),
                                discount: item.discount.toString(),
                                currentPrice: item.price,
                                originalPrice: item.originalPrice.toString(),
                                category: item.category.toString(),
                                productList: AppData
                                    .groceryItems, // Pass the entire product list
                                index: index,
                                showFavoriteButton: true,
                                showCartButton: true,
                                imageHeightRatio: 0.7,
                                useProviderForFavorites: true,
                              );
                            }),
                          ),
                          SizedBox(height: 80), // Space for the cart button
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
            // Floating cart button (positioned at bottom)
            Positioned(
              bottom: 0,
              left: 60,
              right: 60,
              child: ValueListenableBuilder<Box<Product>?>(
                valueListenable: _cartBox?.listenable() ??
                    ValueNotifier<Box<Product>?>(null),
                builder: (context, box, _) {
                  // Handle null or empty box
                  if (box == null || box.isEmpty)
                    return const SizedBox.shrink();
                  final itemCount = box.length;
                  final cartItems = box.values.toList().take(3).toList();

                  return GestureDetector(
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => CartPage())),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color(0xff0C831F),
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Stacked circular product images
                          SizedBox(
                            width: 80, // Adjust based on your needs
                            height: 50,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                for (int i = 0; i < cartItems.length; i++)
                                  Positioned(
                                    left: i * 20, // Overlapping effect
                                    child: Container(
                                      width: 50,
                                      height: 50,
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
                                            ? CustomCachedImage(
                                                imageUrl: cartItems[i].imageUrl,
                                                width: 50,
                                                height: 50,
                                                fit: BoxFit.cover,
                                              )
                                            : Image.asset(
                                                cartItems[i].imageUrl,
                                                width: 50,
                                                height: 50,
                                                fit: BoxFit.cover,
                                              ),
                                      ),
                                    ),
                                  ),
                                if (itemCount > 3)
                                  Positioned(
                                    left: 60,
                                    child: Container(
                                      width: 50,
                                      height: 50,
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
                          const SizedBox(width: 15),

                          // View cart button
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 0),
                            child: Column(
                              children: [
                                Text(
                                  'View Cart',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  "${_cartBox?.length.toString()} Items",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 15),
                          // View cart button
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50),
                                color: Color(0xff0C831F),
                              ),
                              child: Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white,
                              )),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Consumer<AddressProvider>(
      builder: (context, addressProvider, child) {
        final selectedAddress = addressProvider.selectedAddress;
        return ValueListenableBuilder<Color>(
          valueListenable: _textColor, // 👈 listen for color updates
          builder: (context, txtColor, _) {
            final themeProvider =
                Provider.of<ThemeProvider>(context, listen: true);
            print(" themeProvider.isDarkMode :: ${themeProvider.isDarkMode}");
            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        builder: (context) =>
                            const DeliveryLocationBottomSheet(),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Door Step',
                          style: TextStyle(
                              fontSize: 12,
                              color: themeProvider.isDarkMode
                                  ? Colors.white
                                  : txtColor),
                        ),
                        Text(
                          '8 minutes',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.isDarkMode
                                ? Colors.white
                                : txtColor,
                          ),
                        ),
                        Text(
                          selectedAddress?.title ?? 'Select delivery location',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: themeProvider.isDarkMode
                                ? Colors.white
                                : txtColor,
                          ),
                        ),
                        if (selectedAddress != null)
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Text(
                              selectedAddress.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: txtColor.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ProfilePage()),
                      );
                    },
                    child: CircleAvatar(
                      backgroundColor: Colors.grey.shade200,
                      child: const Icon(Icons.person, color: Colors.black),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return ValueListenableBuilder<bool>(
            valueListenable: _isScrolled,
            builder: (context, isScrolled, _) {
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 8),
              child: AnimatedSearchBarHint(),
            );
          }
        );
      },
    );
  }

  Widget _buildTabBar() {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return ValueListenableBuilder<bool>(
          valueListenable: _isScrolled,
          builder: (context, isScrolled, _) {
            return Container(
                margin: EdgeInsets.zero,
                padding: EdgeInsets.zero,
                child: TabBar(
                  isScrollable: true,
                  controller: _tabController,
                  indicatorWeight: 2.0,

                  // 🔹 Selected tab text style
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    //  letterSpacing: 1.2,
                  ),
                  labelColor:
                      themeProvider.isDarkMode ? Colors.white : Colors.black,

                  // 🔹 Unselected tab text style
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),

                  unselectedLabelColor: Colors.grey,
                  padding: EdgeInsets.zero,
                  labelPadding: const EdgeInsets.only(right: 14, left: 14),
                  splashFactory: NoSplash.splashFactory,
                  overlayColor: MaterialStateProperty.all(Colors.transparent),
                  tabAlignment: TabAlignment.start,
                  indicatorPadding: EdgeInsets.zero,
                  tabs: _tabs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final tab = entry.value;
                    final isSelected = _tabController.index == index;
                    return Tab(
                      icon: Image.asset(
                        themeProvider.isDarkMode
                            ? tab['scroll3']
                            : isSelected
                                ? tab['scroll2']
                                : tab['scroll1'],
                        width: 18,
                        height: 18,
                        fit: BoxFit.contain,
                      ),
                      text: tab[
                          'title'], // 👈 text will follow labelStyle / unselectedLabelStyle
                    );
                  }).toList(),
                ));
          },
        );
      },
    );
  }

  Widget _buildGroceriesContent() {
    final List<Map<String, dynamic>> groceryCategories =
        AppData.groceryCategories;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Padding(
          padding: EdgeInsets.all(Responsive.widthPercentage(context, 2.5)),
          child: Column(
            children: [
              SizedBox(height: 20),
              // Grid View with Full Images Only - Fixed Height
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.0, // Square aspect ratio
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 10,
                    mainAxisExtent: Responsive.widthPercentage(
                        context, 40), // Fixed height for each grid item
                  ),
                  itemCount: groceryCategories.length,
                  itemBuilder: (context, index) {
                    final category = groceryCategories[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => CategoryScreen()),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              border: Border.all(
                                color: themeProvider.isDarkMode
                                    ? Colors.grey[700]!.withOpacity(0.5)
                                    : Colors.grey[200]!,
                                width: 1.5,
                              ),
                            ),
                            child: Image.asset(
                              category['image'],
                              fit: BoxFit.cover, // Fill the entire container
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGroceriesAndKitchenContent() {
    final List<Map<String, dynamic>> groceryCategories =
        AppData.groceryKitchenCategories;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Container(

          // Use Container instead of Padding
          margin: EdgeInsets.symmetric(
            // Control horizontal spacing only
            horizontal: Responsive.widthPercentage(context, 2.5),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero, // Remove internal padding
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.7,
              crossAxisSpacing: 10,
              mainAxisSpacing: 0, // No vertical spacing between items
            ),
            itemCount: groceryCategories.length,
            itemBuilder: (context, index) {
              final category = groceryCategories[index];
              final String imagePath = category['image'];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CategoryScreen()),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min, // Minimum vertical space
                  crossAxisAlignment: CrossAxisAlignment.stretch, // Fill width
                  children: [
                    Container(
                      height: 80,
                      decoration: BoxDecoration(

                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: imagePath.startsWith('http')
                              ? NetworkImage(imagePath)
                              : AssetImage(imagePath) as ImageProvider,
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 4), // Minimal spacing if needed
                    Text(
                      category['title'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        height: 1.0, // Remove extra line height
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildElectronicsContent() {
    // Sample electronics categories
    final List<Map<String, dynamic>> electronicsCategories =
        AppData.electronicsCategories;
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Padding(
      padding: EdgeInsets.all(Responsive.widthPercentage(context, 4)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: electronicsCategories.length,
          itemBuilder: (context, index) {
            final category = electronicsCategories[index];
            return Container(
              decoration: BoxDecoration(
                color: themeProvider.isDarkMode
                    ? Colors.grey[800]
                    : Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(category['icon'], size: 40, color: Colors.blue[700]),
                  SizedBox(height: 8),
                  Text(
                    category['title'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFashionContent() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final List<Map<String, dynamic>> fashionCategories =
        AppData.fashionCategories;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.widthPercentage(context, 2),
        vertical: Responsive.widthPercentage(context, 8),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.9,
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
        ),
        itemCount: fashionCategories.length,
        itemBuilder: (context, index) {
          final category = fashionCategories[index];
          return Container(
            decoration: BoxDecoration(
              color:
                  themeProvider.isDarkMode ? Colors.grey[850] : Colors.blue[50],
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                //     horizontal: 10,
                vertical: 14,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    category['icon'],
                    size: 42,
                    color: Colors.purple[700],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    category['title'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDynamicTabBarContent() {
    //   _appBarColor.value = _tabBackgroundColors[_tabController.index];
    _tabController.addListener(_handleScroll);
    switch (_tabController.index) {
      case 0:
        return _buildGroceriesContent();
      case 1:
        return _buildElectronicsContent();
      case 2:
        return _buildFashionContent();
      case 3:
        return _buildFashionContent();
      case 4:
        return _buildFashionContent();
      case 5:
        return _buildFashionContent();
      case 6:
        return _buildFashionContent();
      case 7:
        return _buildFashionContent();
      case 8:
        return _buildFashionContent();
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildImageCardsSection() {
    return Consumer<ThemeProvider>(builder: (context, theme, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Horizontal scrollable cards
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.widthPercentage(context, 2.5),
              ),
              itemCount: imageCards.length,
              itemBuilder: (context, index) {
                final card = imageCards[index];
                final gradientColors = index == 0
                    ? [Color(0xFFB8860B), Color(0xFFFFD700)] // Golden gradient
                    : [Color(0xFF1E3C72), Color(0xFF2A5298)]; // Blue gradient

                if (index == 0) {
                  return _buildNewlyLaunchedCarousel();
                }

                return Container(
                  width: 150,
                  margin: EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradientColors),
                    borderRadius:
                        BorderRadius.circular(24), // Outer border radius
                  ),
                  child: Padding(
                    padding:
                        EdgeInsets.all(3.0), // This controls border thickness
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(4.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              card['imageUrl'].toString().startsWith('http')
                                  ? Image.network(
                                      card['imageUrl'],
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.asset(
                                      card['imageUrl'],
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                              if (index != 0)
                                Container(
                                  margin: EdgeInsets.only(top: 0),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    card['tag'] ?? "New",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

// New method to build the carousel for newly launched products
  Widget _buildNewlyLaunchedCarousel() {
    return StatefulBuilder(
      builder: (context, setState) {
        return _NewlyLaunchedCarousel(
          products: AppData.newlyLaunchedProducts,
        );
      },
    );
  }

  Widget _buildImageSlider() {
    // Sample slider images
    final List<String> sliderImages = [
      'assets/images/image_7.jpg',
      'assets/images/image_8.jpg',
      'assets/images/image_9.jpg',
    ];

    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 180,
            autoPlay: true,
            autoPlayInterval: Duration(seconds: 3),
            autoPlayAnimationDuration: Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            enlargeCenterPage: false, // Disable center page enlargement
            viewportFraction: 0.75, // Shows 1.5 slides (1 / 0.67 ≈ 1.5)
            padEnds: false, // Don't add padding at ends for better peek effect
          ),
          items: sliderImages.map((imageUrl) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  width: MediaQuery.of(context).size.width,
                  margin: EdgeInsets.symmetric(horizontal: 5.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.3),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: imageUrl.startsWith('http')
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            imageUrl,
                            fit: BoxFit.cover,
                          ),
                  ),
                );
              },
            );
          }).toList(),
        ),
        SizedBox(height: 16),
      ],
    );
  }
  Widget _buildThreeImageLayout() {
    // Sample images for the layout
    final List<String> layoutImages = [
      'assets/images/demo_image.jpg',
      'assets/images/demo_image.jpg',
      'assets/images/demo_image.jpg',
    ];
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.widthPercentage(context, 2.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left image (takes 50% width)
          Expanded(
            flex: 1,
            child: Container(
              height: Responsive.heightPercentage(context, 25),
              margin: EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: layoutImages[0].startsWith('http')
                    ? Image.network(
                        layoutImages[0],
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        layoutImages[0],
                        fit: BoxFit.cover,
                      ),
              ),
            ),
          ),

          // Right side with two images (takes 50% width)
          Expanded(
            flex: 1,
            child: Column(
              children: [
                // Top right image
                Container(
                  height: Responsive.heightPercentage(context, 12.25),
                  margin: EdgeInsets.only(bottom: 5, left: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: layoutImages[1].startsWith('http')
                        ? Image.network(
                            layoutImages[1],
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            layoutImages[1],
                            fit: BoxFit.cover,
                          ),
                  ),
                ),

                // Bottom right image
                Container(
                  height: Responsive.heightPercentage(context, 12.25),
                  margin: EdgeInsets.only(left: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: layoutImages[2].startsWith('http')
                        ? Image.network(
                            layoutImages[2],
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            layoutImages[2],
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NewlyLaunchedCarousel extends StatefulWidget {
  final List<Product> products;

  const _NewlyLaunchedCarousel({required this.products});

  @override
  __NewlyLaunchedCarouselState createState() => __NewlyLaunchedCarouselState();
}
class __NewlyLaunchedCarouselState extends State<_NewlyLaunchedCarousel>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;
  int _itemCount = 0;

  @override
  void initState() {
    super.initState();
    _itemCount = widget.products.length;

    // Create a large item count for infinite scrolling
    final initialPage = _itemCount * 1000;
    _pageController = PageController(
      viewportFraction: 1.0,
      initialPage: initialPage,
    );

    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_pageController.hasClients) {
        final nextPage = _pageController.page!.round() + 1;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = [Color(0xFFB8860B), Color(0xFFFFD700)];

    return GestureDetector(
      onTap: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => NewlyLaunchedScreen()));
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradientColors),
          borderRadius: BorderRadius.circular(24), // Outer border radius
        ),
        child: Padding(
          padding: const EdgeInsets.all(3.0), // Border thickness
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // Background Newly Launched Image
                    Image.asset(
                      'assets/images/newly_aunched.png',
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),

                    // Carousel at the bottom with small height
                    Positioned(
                      bottom: 25, // Position above the indicators
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 60, // Small height for carousel
                        child: PageView.builder(
                          pageSnapping: true,
                          controller: _pageController,
                          itemCount: _itemCount *
                              2000, // Very large number for infinite effect
                          onPageChanged: (index) {
                            final actualIndex = index % _itemCount;
                            setState(() => _currentPage = actualIndex);

                            // Create a seamless infinite loop by jumping to the middle
                            // when we're near the edges of the virtual list
                            if (index <= 1 || index >= _itemCount * 2000 - 2) {
                              Future.delayed(const Duration(milliseconds: 300),
                                  () {
                                if (_pageController.hasClients) {
                                  final middleIndex =
                                      _itemCount * 1000 + actualIndex;
                                  _pageController.jumpToPage(middleIndex);
                                }
                              });
                            }
                          },
                          itemBuilder: (context, index) {
                            final product = widget.products[index % _itemCount];
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 15),
                              child: product.imageUrl.startsWith('http')
                                  ? Image.network(
                                      product.imageUrl,
                                      fit: BoxFit.contain,
                                    )
                                  : Image.asset(
                                      product.imageUrl,
                                      fit: BoxFit.contain,
                                    ),
                            );
                          },
                        ),
                      ),
                    ),

                    // Gradient overlay at bottom for better indicator visibility
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 30,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.5),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}