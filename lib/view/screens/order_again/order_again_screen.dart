import 'package:blinkit_clone/data/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/app_data.dart';
import '../../../data/providers/address_provider.dart';
import '../../../data/providers/theme_provider.dart';
import '../home_page/widgets/address_bottomsheet.dart';
import '../home_page/widgets/sections_home.dart';
import '../profile/profile_screen.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
class OrderAgainPage extends StatefulWidget {
  @override
  State<OrderAgainPage> createState() => _OrderAgainPageState();
}

class _OrderAgainPageState extends State<OrderAgainPage> {
  TabController? _tabController;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  List<String> _searchResults = [];
  bool _isSearching = false;
  bool _showTopBar = true;
  double _lastScrollOffset = 0;
  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _lastWords = '';
  // Sample data for search
  final List<String> _allItems = [
    'Apples',
    'Bananas',
    'Oranges',
    'Strawberries',
    'Blueberries',
    'Carrots',
    'Broccoli',
    'Spinach',
    'Milk',
    'Cheese',
    'Yogurt',
    'Shampoo',
    'Soap',
    'Toothpaste',
    'Laundry Detergent',
    'Dish Soap',
    'Paper Towels',
    'Toilet Paper',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_handleScroll);
    _initSpeech();
  }
  // Initialize speech to text
  void _initSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        print('Speech status: $status');
        if (status == 'done') {
          setState(() {
            _isListening = false;
          });
        }
      },
      onError: (errorNotification) {
        print('Speech error: $errorNotification');
        setState(() {
          _isListening = false;
        });
      },
    );

    if (available) {
      setState(() {});
    }
  }
  // Start listening for speech
  void _startListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() {
          _isListening = true;
        });
        _speech.listen(
          onResult: (result) {
            setState(() {
              _lastWords = result.recognizedWords;
              if (result.finalResult) {
                _searchController.text = _lastWords;
                _onSearchChanged();
                _isListening = false;
              }
            });
          },
          listenFor: Duration(seconds: 30),
          pauseFor: Duration(seconds: 5),
          partialResults: true,
          localeId: 'en_US',
        );
      }
    }
  }

  // Stop listening for speech
  void _stopListening() {
    if (_isListening) {
      _speech.stop();
      setState(() {
        _isListening = false;
      });
    }
  }
  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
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

  final List<Color> _tabBackgroundColors = [
    Color(0xFF1D1615),
    Color(0xFF880E4F),
    Color(0xFF01579B),
  ];

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();

    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
    } else {
      setState(() {
        _isSearching = true;
        _searchResults = _allItems
            .where((item) => item.toLowerCase().contains(query))
            .toList();
      });
    }
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchResults = [];
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(_showTopBar ? 200 : 70),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          color: Colors.black,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Top bar with address info (hidden when scrolling)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _showTopBar ? 1.0 : 0.0,
                child: Visibility(
                  visible: _showTopBar,
                  child: _buildTopBar(),
                ),
              ),
              // Search bar (always visible)
              _buildSearchBar(),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: Responsive.heightPercentage(context, 35),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/cycle.png', // Replace with your image path
                    height: 120, // Adjust height as needed
                    width: 120,  // Adjust width as needed
                    fit: BoxFit.contain,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Reordering will be easy',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Items you order will show up here so you can buy them again easily',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            _buildRecentlyOrderedSection(),
            _buildMostSearchedSection(),
          ],
        ),
      ),
    );
  }Widget _buildMostSearchedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Most Searched',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(), // Disable GridView scrolling
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 items per row
              crossAxisSpacing: 12, // Horizontal spacing between items
              mainAxisSpacing: 12, // Vertical spacing between items
              childAspectRatio: 0.7, // Width/Height ratio (adjust as needed)
            ),
            itemCount: AppData.popularProducts.length,
            itemBuilder: (context, index) {
              return _buildMostSearchedItem(AppData.popularProducts[index]);
            },
          ),
        ),
      ],
    );
  }

// You'll also need to create the grid item builder method
  Widget _buildMostSearchedItem(Product product) {
    return  CustomProductCard(
      name: product.name,
      timeRemaining: product.timeRemaining.toString(),
      discount: product.discount ?? '',
      currentPrice: product.price,
      originalPrice: product.originalPrice ?? '',
      imageUrl: product.imageUrl,
      category: product.category ?? 'Recently Ordered',
      id: product.id,
      productList: AppData.popularProducts,
      index: AppData.popularProducts.indexOf(product),
      // Customization for the recently ordered view

      showFavoriteButton: true,
      showCartButton: true,
      imageHeightRatio: 0.7,
      useProviderForFavorites: true,
      fixedWidth: 140,
      fixedHeight: 180,
      imageHeight: 100,
    );
  }

  Widget _buildTopBar() {
    return Consumer<AddressProvider>(
      builder: (context, addressProvider, child) {
        final selectedAddress = addressProvider.selectedAddress;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16),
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
                    builder: (context) => const DeliveryLocationBottomSheet(),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Door Step',
                        style: TextStyle(fontSize: 12, color: Colors.white)),
                    const Text('8 minutes',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text(
                      selectedAddress?.title ?? 'Select delivery location',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white),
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
                              color: Colors.white.withOpacity(0.8)),
                        ),
                      ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => ProfilePage()));
                },
                child: CircleAvatar(
                  backgroundColor: Colors.grey.shade200,
                  child: Icon(Icons.person, color: Colors.black),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildSearchBar() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                decoration: InputDecoration(
                  hintText: 'Search for products...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  hintStyle: TextStyle(
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
                onTap: () {
                  setState(() {
                    _isSearching = true;
                  });
                },
              ),
            ),
            if (_isSearching)
              IconButton(
                icon: Icon(Icons.clear,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                onPressed: _clearSearch,
              ),
            // Replace the search icon with a microphone when not searching
            if (!_isSearching)
              IconButton(
                icon: Icon(
                  _isListening ? Icons.mic_off : Icons.mic,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),

                onPressed: () {
                  if (_isListening) {
                    _stopListening();
                  } else {
                    _startListening();
                  }
                },
              ),
            IconButton(
              icon: Icon(Icons.search,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
              onPressed: () {
                // Handle search action
                _searchFocusNode.unfocus();
              },
            ),
          ],
        ),
      ),
    );
  }

}

Widget _buildRecentlyOrderedSection() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(
          'Recently Ordered',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      Container(
        height: 250, // Slightly taller to accommodate the product card
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 12),
          itemCount: AppData.popularProducts.length,
          itemBuilder: (context, index) {
            return _buildRecentOrderItem(AppData.popularProducts[index]);
          },
        ),
      ),
    ],
  );
}

// Build individual recent order item using CustomProductCard
Widget _buildRecentOrderItem(Product order) {
  return CustomProductCard(
    name: order.name,
    timeRemaining: order.timeRemaining.toString(),
    discount: order.discount ?? '',
    currentPrice: order.price,
    originalPrice: order.originalPrice ?? '',
    imageUrl: order.imageUrl,
    category: order.category ?? 'Recently Ordered',
    id: order.id,
    productList: AppData.popularProducts,
    index: AppData.popularProducts.indexOf(order),
    // Customization for the recently ordered view
    showFavoriteButton: false,
    showCartButton: true,
    showCategory: false,
    showTimeRemaining: false,
    showDiscount: false,
    fixedWidth: 140,
    fixedHeight: 180,
    imageHeight: 100,
  );
}
