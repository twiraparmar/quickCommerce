// screens/category_screen.dart
import 'package:blinkit_clone/core/utils/custom_image_class.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../data/models/category_model.dart';
import '../../../data/providers/address_provider.dart';
import '../../../data/providers/theme_provider.dart';
import '../home_page/widgets/address_bottomsheet.dart';
import '../product/product_screen.dart';
import '../profile/profile_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<String> _searchResults = [];
  bool _isSearching = false;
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
  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _lastWords = '';
  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _initSpeech();
  }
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
    super.dispose();
  }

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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final crossAxisCount = screenWidth > 600 ? 5 : 4;
    final theme = Theme.of(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        // appBar: AppBar(
        //   title: const Text("Categories"),
        //   backgroundColor:theme.scaffoldBackgroundColor,
        //
        //   elevation: 0,
        // ),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(200),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500), // 👈 smooth transition
            curve: Curves.easeInOut, // 👈 easing
            color: Colors.black,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _buildTopBar(),
                _buildSearchBar(),
                // const SizedBox(height: 12),
                // _buildTabBar(),
              ],
            ),
          ),
        ),
        body: ListView.builder(
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 8 : 16,
            vertical: 8,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return Padding(
              padding: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 8 : 0,
                    ),
                    child: Text(
                      category.title,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 16 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: category.subCategories.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: isSmallScreen ? 8 : 12,
                      mainAxisSpacing: isSmallScreen ? 8 : 12,
                      childAspectRatio: screenWidth > 600 ? 0.9 : 0.75,
                    ),
                    itemBuilder: (context, subIndex) {
                      final sub = category.subCategories[subIndex];
                      return CategoryGridItem(
                        name: sub.name,
                        imageUrl: sub.imageUrl,
                        subCategory: sub,
                        isSmallScreen: isSmallScreen,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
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
                              color: Colors.white.withValues(alpha: 0.8)),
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


  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchResults = [];
      _isSearching = false;
    });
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

class CategoryGridItem extends StatelessWidget {
  final String name;
  final String imageUrl;
  final SubCategory subCategory;
  final bool isSmallScreen;

  const CategoryGridItem({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.subCategory,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductScreen(subCategory: subCategory),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: isSmallScreen ? 50 : 60,
            width: isSmallScreen ? 50 : 60,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imageUrl.startsWith('http')
                  ? CustomCachedImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                    )
                  : Image.asset(
                      imageUrl,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 2 : 4),
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isSmallScreen ? 10 : 12,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
