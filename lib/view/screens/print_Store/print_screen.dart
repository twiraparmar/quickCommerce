import 'dart:async';

import 'package:blinkit_clone/data/models/product_model.dart';
import 'package:file_picker/file_picker.dart';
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
import 'document_page.dart';


class PrintScreenPage extends StatefulWidget {
  @override
  State<PrintScreenPage> createState() => _PrintScreenPageState();
}

class _PrintScreenPageState extends State<PrintScreenPage> {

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
  List<PlatformFile> _uploadedFiles = []; // Store uploaded files
  Timer? _uploadTimer;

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

  void _initSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done') {
          setState(() {
            _isListening = false;
          });
        }
      },
      onError: (errorNotification) {
        setState(() {
          _isListening = false;
        });
      },
    );
    if (available) {
      setState(() {});
    }
  }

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

  void _stopListening() {
    if (_isListening) {
      _speech.stop();
      setState(() {
        _isListening = false;
      });
    }
  }

  Future<void> _uploadFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      // Show upload progress bottom sheet
      _showUploadProgressSheet(result.files);
    }
  }

  void _completeUpload(List<PlatformFile> files) {
    setState(() {

      _uploadedFiles.addAll(files);
    });
    Navigator.of(context).pop();
    _showUploadSuccessDialog(files);
  }

  final StreamController<double> _uploadProgressController =
      StreamController<double>.broadcast();
  void _showUploadProgressSheet(List<PlatformFile> files) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (context) {
        return StreamBuilder<double>(
          stream: _uploadProgressController.stream,
          initialData: 0.0,
          builder: (context, snapshot) {
            final progress = snapshot.data ?? 0.0;
            return Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Uploading Files',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  SizedBox(height: 16),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Uploading ${files.length} file(s)...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 16),
                  if (progress < 1.0)
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                  if (progress >= 1.0)
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _completeUpload(files);
                      },
                      child: Text('Done'),
                    ),
                ],
              ),
            );
          },
        );
      },
    );

    // Start the upload simulation
    _simulateUploadWithStream(files);
  }
  void _simulateUploadWithStream(List<PlatformFile> files) async {
    const totalDuration = Duration(seconds: 3);
    const interval = Duration(milliseconds: 100);
    final totalSteps = totalDuration.inMilliseconds ~/ interval.inMilliseconds;

    for (int i = 0; i <= totalSteps; i++) {
      await Future.delayed(interval);
      if (_uploadProgressController.isClosed) break;

      final progress = i / totalSteps;
      _uploadProgressController.add(progress);

      if (i == totalSteps) {
        await Future.delayed(Duration(milliseconds: 500));
        if (!_uploadProgressController.isClosed) {
          _uploadProgressController.close();
        }
        _completeUpload(files);
      }
    }
  }
  void _showUploadSuccessDialog(List<PlatformFile> files) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60,
                ),
              ),

              SizedBox(height: 20),
              Text(
                'Upload Successful!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              SizedBox(height: 12),
              Text(
                '${files.length} file(s) uploaded successfully',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 28),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close success dialog
                  _navigateToDocumentsPage(); // Navigate to documents page
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: Text(
                  'View Documents',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Just close the dialog
                },
                child: Text(
                  'Continue Browsing',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.green,
                  ),
                ),

              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToDocumentsPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentsPage(uploadedFiles: _uploadedFiles),
      ),
    );
  }

  @override
  void dispose() {
    _uploadTimer?.cancel();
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
      setState(() {
        _showTopBar = false;
      });
    } else if (currentOffset < _lastScrollOffset && !_showTopBar) {
      setState(() {
        _showTopBar = true;
      });
    }

    _lastScrollOffset = currentOffset;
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
              AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _showTopBar ? 1.0 : 0.0,
                child: Visibility(
                  visible: _showTopBar,
                  child: _buildTopBar(),
                ),
              ),
              _buildSearchBar(),
            ],
          ),
        ),
      ),

      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            // Print Store Header Section with improved decoration
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "Print Store",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Blinkit ensures secure prints at every stage",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Documents",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildFeatureItem("Price starting at ₹3/page"),
                            _buildFeatureItem("Paper quality: 70 GSM"),
                            _buildFeatureItem("Single side prints"),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _uploadFiles,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                              ),
                              child: const Text(
                                "Upload Files",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Image.asset(
                        "assets/images/demo/printstore.png",
                        height: 120,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _buildMostSearchedSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 16,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMostSearchedSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Aarti Store',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
                childAspectRatio: 0.48,
              ),
              itemCount: AppData.aartiItems.length,
              itemBuilder: (context, index) {
                return _buildMostSearchedItem(AppData.aartiItems[index]);
              },
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildMostSearchedItem(Product product) {
    return CustomProductCard(
      name: product.name,
      timeRemaining: product.timeRemaining.toString(),
      discount: product.discount ?? '',
      currentPrice: product.price,
      originalPrice: product.originalPrice ?? '',
      imageUrl: product.imageUrl,
      category: product.category ?? 'Recently Ordered',
      id: product.id,
      productList: AppData.aartiItems,
      index: AppData.aartiItems.indexOf(product),
      showCategory: false,
      showDiscount: false,
      showFavoriteButton: false,
      showCartButton: true,
      imageHeightRatio: 0.7,
      useProviderForFavorites: false,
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
                _searchFocusNode.unfocus();
              },
            ),
          ],
        ),
      ),
    );
  }
}
