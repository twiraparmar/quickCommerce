import 'package:blinkit_clone/core/theme/app_colors.dart';
import 'package:blinkit_clone/core/utils/custom_image_class.dart';
import 'package:blinkit_clone/view/screens/home_page/widgets/sections_home.dart';
import 'package:blinkit_clone/view/screens/profile/profile_page_list/address_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/custom_dialog.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/hive_storage/cart_Service.dart';
import '../../../data/hive_storage/favorite_storage.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/document_print_job.dart'; // Import the document model
import '../../../data/providers/address_provider.dart';
import '../../../data/providers/theme_provider.dart';
import '../order_again/order_placed_screen.dart';
import '../product_detail/product_detail.dart';
import '../wishlist/wishlist_screen.dart';

class CartPage extends StatefulWidget {
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final CartService _cartService = CartService();
  ValueNotifier<List<Product>>? _favoritesNotifier;
  late final FavoritesService _favoritesService;
  @override
  void initState() {
    // TODO: implement initState

    super.initState();
    _favoritesService = FavoritesService();
    _favoritesNotifier = ValueNotifier<List<Product>>([]);

    _initFavorites();
  }

  Future<void> _initFavorites() async {
    final favoritesBox = await _favoritesService.favoriteBox;
    _favoritesNotifier?.value = favoritesBox.values.toList();

    // Listen to changes in the favorites box
    favoritesBox.listenable().addListener(() {
      _favoritesNotifier?.value = favoritesBox.values.toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            "Cart",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                )
              : null, // No back button if can't pop
        ),
        body: Column(
          children: [
            Expanded(
              child: FutureBuilder(
                future: Future.wait(
                    [_cartService.productBox, _cartService.documentsBox]),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return AnimatedBuilder(
                    animation: Listenable.merge([
                      Hive.box<Product>('cart').listenable(),
                      Hive.box<DocumentPrintJob>('document_cart').listenable(),
                    ]),
                    builder: (context, _) {
                      final productBox = Hive.box<Product>('cart');
                      final documentBox =
                          Hive.box<DocumentPrintJob>('document_cart');

                      final cartProducts = productBox.values.toList();
                      final cartDocuments = documentBox.values.toList();

                      final total =
                          _calculateTotal(cartProducts, cartDocuments);

                      if (cartProducts.isEmpty && cartDocuments.isEmpty) {
                        return _buildEmptyCart(context);
                      }

                      return Column(
                        children: [
                          // Cart Items List
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.all(8),
                              children: [
                                // Products Section
                                if (cartProducts.isNotEmpty) ...[
                                  Container(
                                    //height: 50,
                                    decoration: BoxDecoration(
                                        color: themeProvider.isDarkMode
                                            ? Colors.black
                                            : Colors.grey[50],
                                        borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(12),
                                            topRight: Radius.circular(12))),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 16),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.timelapse,
                                            color: AppColors.primaryLight,
                                            size: 20,
                                          ),
                                          SizedBox(
                                            width: 10,
                                          ),
                                          Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Delivery in 8 Minutes',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                'Shipment of ${productBox.values.fold(0, (sum, item) => sum + item.quantity)} items',
                                                style: TextStyle(
                                                    fontSize: 15,
                                                    color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Column(
                                    children: cartProducts.asMap().entries.map(
                                      (entry) {
                                        final index =
                                            entry.key; // index of product
                                        final product =
                                            entry.value; // actual product
                                        return Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      ProductDetailPage(
                                                    products: cartProducts,
                                                    initialIndex:
                                                        index, // 👈 pass index here
                                                  ),
                                                ),
                                              );
                                            },
                                            child: _buildProductItem(
                                                context, product),
                                          ),
                                        );
                                      },
                                    ).toList(),
                                  )
                                ],

                                // Documents Section
                                if (cartDocuments.isNotEmpty) ...[
                                  Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                        color: themeProvider.isDarkMode
                                            ? Colors.black
                                            :Colors.grey[50],
                                        borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(12),
                                            topRight: Radius.circular(12))),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 16),
                                      child: Text(
                                        'Documents',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  ...cartDocuments.map(
                                    (document) => Container(
                                      height: 50,
                                      decoration: BoxDecoration(
                                          color: themeProvider.isDarkMode
                                              ? Colors.black
                                              : Colors.grey[50],
                                          borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(12),
                                              topRight: Radius.circular(12))),
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12),
                                        child: _buildDocumentItem(
                                            context, document),
                                      ),
                                    ),
                                  ),
                                ],
                                ValueListenableBuilder<List<Product>>(
                                  valueListenable: _favoritesNotifier!,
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
                                              context, 30),
                                          child: ListView.builder(
                                            scrollDirection: Axis.horizontal,
                                            itemCount: favorites.length,
                                            itemBuilder: (context, index) {
                                              final product = favorites[index];
                                              return Container(
                                                width:
                                                    Responsive.widthPercentage(
                                                        context, 46),
                                                child: CustomProductCard(
                                                  imageFit: BoxFit.cover,
                                                  name: product.name,
                                                  imageUrl: product.imageUrl,
                                                  id: product.id,
                                                  timeRemaining: '24 HRS',
                                                  discount: 'SAVED',
                                                  currentPrice: product.price,
                                                  originalPrice: (double.parse(
                                                              product.price) *
                                                          1.5)
                                                      .toStringAsFixed(0),
                                                  category: 'Wishlist',

                                                  // ✅ Pass list of maps instead of mapping on a single product
                                                  productList: favorites,

                                                  index: index,
                                                  showFavoriteButton: true,
                                                  showCartButton: true,
                                                  showTimeRemaining: false,
                                                  showDiscount: false,
                                                  showCategory: false,
                                                  imageHeightRatio: 0.7,
                                                  useProviderForFavorites: true,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        _buildOrderSummary(total, context),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          _buildPlaceOrder(total, context),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductItem(BuildContext context, Product product) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Dismissible(
      key: Key('product_${product.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.grey),
      ),
      onDismissed: (direction) => _deleteProduct(context, product),
      child: Container(
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? Colors.black26 : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(10),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Product Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: product.imageUrl.startsWith('http')
                  ? CustomCachedImage(
                      imageUrl: product.imageUrl,
                      width: Responsive.widthPercentage(context, 25),
                      height: Responsive.widthPercentage(context, 25),
                    )
                  : Image.asset(
                      product.imageUrl,
                      width: Responsive.widthPercentage(context, 25),
                      height: Responsive.widthPercentage(context, 25),
                      fit: BoxFit.contain,
                    ),
            ),

            // Product Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${product.price}',
                            style: TextStyle(
                              color: Color(0xff0C831F),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 28, // Reduced height
                      constraints: const BoxConstraints(
                          minWidth: 60), // Minimum width to prevent squeezing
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
                            color: Colors.black
                                .withAlpha(25), // Fixed the withAlpha usage
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Decrease Quantity
                          GestureDetector(
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(Icons.remove,
                                  size: 14, color: Colors.white),
                            ),
                            onTap: () async {
                              if (product.quantity > 1) {
                                await _cartService.updateProductQuantity(
                                  product.id,
                                  product.quantity - 1,
                                );
                              } else {
                                // Delete the item when quantity is 1 and minus is clicked
                                await _deleteProduct(context, product);
                              }
                            },
                          ),

                          // Quantity Display
                          Text(
                            product.quantity.toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                          // Increase Quantity
                          GestureDetector(
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(Icons.add,
                                  size: 14, color: Colors.white),
                            ),
                            onTap: () async {
                              await _cartService.updateProductQuantity(
                                product.id,
                                product.quantity + 1,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem(BuildContext context, DocumentPrintJob document) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Dismissible(
      key: Key('document_${document.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) => _deleteDocument(context, document),
      child: Container(
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? Colors.black26 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(10),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Document Icon
            Container(
              width: Responsive.widthPercentage(context, 25),
              height: Responsive.widthPercentage(context, 25),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: const Icon(
                Icons.description,
                size: 40,
                color: Colors.grey,
              ),
            ),

            // Document Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.fileName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${document.totalPrice}',
                      style: TextStyle(
                        color: Color(0xff0C831F),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${document.copies} copy${document.copies > 1 ? 'ies' : ''}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          document.isColored ? 'Colored' : 'B&W',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          document.isPortrait ? 'Portrait' : 'Landscape',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(double total, BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    double handlingCharge = 7;
    double deliveryCharge = total >= 200 ? 0 : 30; // Free delivery if above 200
    double saved = 21; // Example saved amount, replace with real savings
    double grandTotal = total + handlingCharge + deliveryCharge;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bill Details Card
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: themeProvider.isDarkMode ? Colors.black26 : Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withAlpha(40),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Bill details",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),

              // Items total
              _billRow("Items total", "₹${total.toStringAsFixed(0)}",
                  subtitle: "Saved ₹$saved"),

              const SizedBox(height: 8),
              _billRow("Handling charge", "₹$handlingCharge"),

              const SizedBox(height: 8),
              _billRow("Delivery charge", "₹$deliveryCharge",
                  subtitle: deliveryCharge == 0
                      ? "FREE delivery applied"
                      : "Shop for ₹50 more to get FREE delivery"),

              const Divider(height: 20),

              _billRow("Grand total", "₹${grandTotal.toStringAsFixed(0)}",
                  isBold: true),

              const SizedBox(height: 8),
              Text("Your total savings ₹$saved",
                  style: TextStyle(color: Colors.blue.shade700)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceOrder(double total, BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    double handlingCharge = 7;
    double deliveryCharge = total >= 200 ? 0 : 30; // Free delivery if above 200
    double saved = 21; // Example saved amount, replace with real savings
    double grandTotal = total + handlingCharge + deliveryCharge;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? Colors.black26 : Colors.grey[50],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(60),
            blurRadius: 8,
            offset: const Offset(0, -3),
          )
        ],
      ),
      child:
          Consumer<AddressProvider>(builder: (context, addressProvider, child) {
        final selectedAddress = addressProvider.selectedAddress;

        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => AddressListPage()));
              },
              child: Container(
                child: Column(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.6,
                      child: Text(
                        "Deliver to",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          //color: txtColor.withValues(alpha: 0.8),
                        ),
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
                            //color: txtColor.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("PAY USING",
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Text("CRED UPI",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        )),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          // Get the current cart data
                          final productBox = Hive.box<Product>('cart');
                          final cartProducts = productBox.values.toList();

                          // Calculate total
                          final total = _calculateTotal(cartProducts, []);

                          // Navigate to OrderPlacedScreen with cart data
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OrderPlacedScreen(
                                orderItems: cartProducts,
                                totalAmount: total,
                                orderId:
                                    "ORD${DateTime.now().millisecondsSinceEpoch}",
                            deliveryAddress: selectedAddress?.address.toString() ?? '' ,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff0C831F),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        "₹${grandTotal.toStringAsFixed(0)}\n", // amount
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      //   color: Colors.black, // use white if dark mode
                                    ),
                                  ),
                                  TextSpan(
                                    text: "TOTAL", // label
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 20,
                            ),
                            const Text("Place Order",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  /// Reusable Bill Row Widget
  Widget _billRow(String title, String value,
      {String? subtitle, bool isBold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: TextStyle(
                    fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                    fontSize: isBold ? 16 : 14)),
            Text(value,
                style: TextStyle(
                    fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                    fontSize: isBold ? 16 : 14)),
          ],
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle,
              style: const TextStyle(color: Colors.orange, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text(
            'Your cart is empty',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            'Browse products and add items to your cart',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              CustomDialog(
                context: context,
                message: "Feature Under Implementation",
                buttons: [
                  CustomDialogButton(
                    text: "Cancel",
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ],
              ).show();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff0C831F),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text(
              'Continue Shopping',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  double _calculateTotal(
      List<Product> cartProducts, List<DocumentPrintJob> cartDocuments) {
    double productTotal = cartProducts.fold(0, (sum, item) {
      final price = double.tryParse(item.price.replaceAll('₹', '')) ?? 0;
      return sum + (price * item.quantity);
    });

    double documentTotal =
        cartDocuments.fold(0, (sum, item) => sum + item.totalPrice);

    return productTotal + documentTotal;
  }

  Future<void> _deleteProduct(BuildContext context, Product product) async {
    await _cartService.removeProductFromCart(product.id);
    CustomSnackbar.showSuccess(
      context: context,
      message: '${product.name} removed',
      actionLabel: 'UNDO',
      onActionPressed: () async {
        await _cartService.addProductToCart(product);
      },
    );
  }

  Future<void> _deleteDocument(
      BuildContext context, DocumentPrintJob document) async {
    await _cartService.removeDocumentFromCart(document.id);
    CustomSnackbar.showSuccess(
      context: context,
      message: '${document.fileName} removed',
      actionLabel: 'UNDO',
      onActionPressed: () async {
        await _cartService.addDocumentToCart(document);
      },
    );
  }
}
