// app_data.dart
import 'package:flutter/material.dart';
import 'models/product_model.dart';

class AppData {
  // Tab data
  static final List<Map<String, dynamic>> tabs = [
    {
      'title': 'All',
      'scroll1': 'assets/images/icons/organic-product (2).png',
      'scroll2': 'assets/images/icons/organic-product (1).png',
      'scroll3': 'assets/images/icons/organic-product.png'
    },
    {
      'title': 'Electronics',
      'scroll1': 'assets/images/icons/headphones (2).png',
      'scroll2': 'assets/images/icons/headphones (1).png',
      'scroll3': 'assets/images/icons/headphones.png'
    },
    {
      'title': 'Beauty',
      'scroll1': 'assets/images/icons/cosmetics.png',
      'scroll2': 'assets/images/icons/cosmetics (1).png',
      'scroll3': 'assets/images/icons/cosmetics (3).png'
    },
    {
      'title': 'Decor',
      'scroll1': 'assets/images/icons/living-room.png',
      'scroll2': 'assets/images/icons/living-room (1).png',
      'scroll3': 'assets/images/icons/sofa.png'
    },
    {
      'title': 'Kids',
      'scroll1': 'assets/images/icons/formula.png',
      'scroll2': 'assets/images/icons/formula (1).png',
      'scroll3': 'assets/images/icons/formula (2).png'
    },
    {
      'title': 'Gifting',
      'scroll1': 'assets/images/icons/gift.png',
      'scroll2': 'assets/images/icons/gift.png',
      'scroll3': 'assets/images/icons/present.png'
    },
    {
      'title': 'Premium',
      'scroll1': 'assets/images/icons/diamond.png',
      'scroll2': 'assets/images/icons/diamond (1).png',
      'scroll3': 'assets/images/icons/diamond (2).png'
    },
  ];

// Vibrant but light colors for black text visibility
  static final List<Color> tabBackgroundColors = [
    Color(0xFFFFF3E0), // Soft peach
    Color(0xFFE8F5E9), // Mint cream

    Color(0xFFFBE9E7), // Blush pink
    Color(0xFFEDE7F6), // Pale lilac
    Color(0xFFF1F8E9), // Pale green
    Color(0xFFE1F5FE), // Ice blue
    Color(0xFFF3E5F5), // Lavender mist
  ];
  // Tab background images
  static final List<String> tabBackgroundImages = [
    'assets/images/background.jpg',
    'assets/images/background.jpg',
    'assets/images/background.jpg',
    'assets/images/background.jpg',
    'assets/images/background.jpg',
    'assets/images/background.jpg',
    'assets/images/background.jpg',
  ];

  // Image cards
  static final List<Map<String, dynamic>> imageCards = [
    {
      'tag': 'Fresh picks',
      'imageUrl': 'assets/images/image_6.png',
    },
    {
      'tag': 'Fresh picks',
      'imageUrl': 'assets/images/image_5.png',
    },
    {
      'tag': 'Special offers',
      'imageUrl': 'assets/images/image_4.png',
    },
    {
      'tag': 'Fresh picks',
      'imageUrl': 'assets/images/image_3.png',
    },
    {
      'tag': 'Featured',
      'imageUrl': 'assets/images/image_2.png',
    },
    {
      'tag': 'Fresh picks',
      'imageUrl': 'assets/images/image_1.png',
    },
    {
      'tag': 'New arrivals',
      'imageUrl': 'assets/images/image_3.png',
    },
  ];

  static final List<Product> groceryItems = [
    Product(
      id: '1',
      name: 'Surf Excel Detergent Powder',
      price: '450',
      originalPrice: '650',
      discount: '30%',
      timeRemaining: '5 MINS',
      category: 'Staples',
      imageUrl: 'assets/images/demo/surfexel.jpg',
    ),
    Product(
      id: '2',
      name: 'Parle-G Biscuits',
      price: '320',
      originalPrice: '400',
      discount: '20%',
      timeRemaining: '7 MINS',
      category: 'Staples',
      imageUrl: 'assets/images/demo/parleg.jpg',
    ),
    Product(
      id: '3',
      name: 'Britannia Marie Gold',
      price: '250',
      originalPrice: '300',
      discount: '16%',
      timeRemaining: '3 MINS',
      category: 'Oils',
      imageUrl: 'assets/images/demo/mariegold.jpg',
    ),
    Product(
      id: '4',
      name: 'Vim Dishwash Bar',
      price: '180',
      originalPrice: '250',
      discount: '28%',
      timeRemaining: '10 MINS',
      category: 'Spices',
      imageUrl: 'assets/images/demo/vim.jpg',
    ),
    Product(
      id: '5',
      name: 'Vim Dishwash Bar',
      price: '380',
      originalPrice: '500',
      discount: '24%',
      timeRemaining: '12 MINS',
      category: 'Pulses',
      imageUrl: 'assets/images/demo/surfexcel.jpg',
    ),
    Product(
      id: '6',
      name: 'Ghee',
      price: '220',
      originalPrice: '280',
      discount: '21%',
      timeRemaining: '2 MINS',
      category: 'Beverages',
      imageUrl: 'assets/images/demo/ghee.jpg',
    ),
  ];
  static final List<Product> products = [
    Product(
      id: 'prod_001',
      name: 'Dantkanti',
      price: '250',
      imageUrl: 'assets/images/demo/dantkanti.jpg',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'prod_002',
      name: 'Tazza Tea',
      price: '60',
      imageUrl: 'assets/images/demo/tazza.jpg',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'prod_003',
      name: 'Honey',
      price: '180',
      imageUrl: 'assets/images/demo/honey.jpg',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'prod_004',
      name: 'Red Label Tea',
      price: '399',
      imageUrl: 'assets/images/demo/redlabel_tea.jpg',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'prod_005',
      name: 'Garam Masala',
      price: '120',
      imageUrl: 'assets/images/demo/garam_masala.jpg',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'prod_006',
      name: 'Aashirwad Atta (5kg)',
      price: '110',
      imageUrl: 'assets/images/demo/ashirwad.jpg',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'prod_007',
      name: 'A2 Milk (1L)',
      price: '85',
      imageUrl: 'assets/images/demo/s-l400.jpg',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'prod_008',
      name: 'Natural Jaggery (500g)',
      price: '70',
      imageUrl: 'assets/images/demo/s-l1200.jpg',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
  ];

  static final List<Product> newlyLaunchedProducts = [
    Product(
      id: 'n_prod_001',
      name: 'Organic Almonds',
      price: '250',
      imageUrl: 'assets/images/demo/almond.png',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'n_prod_002',
      name: 'Fresh Bananas',
      price: '60',
      imageUrl: 'assets/images/demo/bananas.png',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'n_prod_003',
      name: 'Cold Pressed Coconut Oil',
      price: '180',
      imageUrl: 'assets/images/demo/coconut-oil.png',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'n_prod_004',
      name: 'Desi Ghee (500ml)',
      price: '399',
      imageUrl: 'assets/images/demo/ghee.png',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'n_prod_005',
      name: 'Basmati Rice (1kg)',
      price: '120',
      imageUrl: 'assets/images/demo/rice.png',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'n_prod_006',
      name: 'Moong Dal (1kg)',
      price: '110',
      imageUrl: 'assets/images/demo/gujarati-dal.png',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'prod_007',
      name: 'A2 Milk (1L)',
      price: '85',
      imageUrl: 'assets/images/demo/milk.png',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
    Product(
      id: 'n_prod_008',
      name: 'Natural Jaggery (500g)',
      price: '70',
      imageUrl: 'assets/images/demo/jaggery.png',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
    ),
  ];

  static final List<Product> popularProducts = [
    Product(
      id: 'p1',
      name: 'Premium Floral Design Rakhi By Aurum',
      price: '49',
      originalPrice: '159',
      discount: '69% OFF',
      timeRemaining: '8 MINS',
      category: 'Floral Metal',
      imageUrl: 'assets/images/demo/surfexel.jpg',
    ),
    Product(
      id: 'p2',
      name: 'Voylla Evil Eye Lumba Rakhi Set (Blue)',
      price: '469',
      originalPrice: '999',
      discount: '53% OFF',
      timeRemaining: '8 MINS',
      category: 'Lobster',
      imageUrl: 'assets/images/demo/parleg.jpg',
    ),
    Product(
      id: 'p3',
      name: 'Voylla Evil Eye Bhaiya Bhabi Statement Necklace',
      price: '229',
      originalPrice: '1799',
      discount: '87% OFF',
      timeRemaining: '8 MINS',
      category: 'Ethnic',
      imageUrl: 'assets/images/demo/mariegold.jpg',
    ),
    Product(
      id: 'p4',
      name: 'Classic Red Thread Rakhi',
      price: '65',
      originalPrice: '66',
      discount: '2% OFF',
      timeRemaining: '5 MINS',
      category: 'CLR',
      imageUrl: 'assets/images/demo/vim.jpg',
    ),
    Product(
      id: 'p5',
      name: 'Voylla Gold Plated Rakhi Combo Pack',
      price: '699',
      originalPrice: '999',
      discount: '30% OFF',
      timeRemaining: '10 MINS',
      category: 'Top Picks',
      imageUrl: 'assets/images/demo/surfexcel.jpg',
    ),
    Product(
      id: 'p6',
      name: 'Albion Hamilton Ethnic Bhaiya Bhabhi Set',
      price: '399',
      originalPrice: '899',
      discount: '55% OFF',
      timeRemaining: '15 MINS',
      category: 'Top Picks',
      imageUrl: 'assets/images/demo/ghee.jpg',
    ),
  ];

  static final List<Product> aartiItems = [
    Product(
      id: 'a1',
      name: 'Traditional Brass Aarti Diya',
      price: '199',
      originalPrice: '299',
      discount: '33% OFF',
      timeRemaining: '5 MINS',
      category: 'Brass',
      imageUrl: 'assets/images/demo/dantkanti.jpg',
    ),
    Product(
      id: 'a2',
      name: 'Silver Plated Pooja Thali Set',
      price: '899',
      originalPrice: '1499',
      discount: '40% OFF',
      timeRemaining: '12 MINS',
      category: 'Silver',
      imageUrl: 'assets/images/demo/tazza.jpg',
    ),
    Product(
      id: 'a3',
      name: 'Designer Akhand Jyoti Diya',
      price: '349',
      originalPrice: '799',
      discount: '56% OFF',
      timeRemaining: '8 MINS',
      category: 'Decorative',
      imageUrl: 'assets/images/demo/honey.jpg',
    ),
    Product(
      id: 'a4',
      name: 'Pure Copper Aarti Spoon Set',
      price: '149',
      originalPrice: '249',
      discount: '40% OFF',
      timeRemaining: '10 MINS',
      category: 'Copper',
      imageUrl: 'assets/images/demo/redlabel_tea.jpg',
    ),
    Product(
      id: 'a5',
      name: 'Gold Plated Aarti Thali',
      price: '1299',
      originalPrice: '1999',
      discount: '35% OFF',
      timeRemaining: '15 MINS',
      category: 'Gold',
      imageUrl: 'assets/images/demo/garam_masala.jpg',
    ),
    Product(
      id: 'a6',
      name: 'Ethnic Meenakari Aarti Plate',
      price: '499',
      originalPrice: '899',
      discount: '45% OFF',
      timeRemaining: '7 MINS',
      category: 'Meenakari',
      imageUrl: 'assets/images/demo/ashirwad.jpg',
    ),
  ];

  // Slider images
  static final List<String> sliderImages = [
    'assets/images/demo_image.jpg',
    'assets/images/demo_image.jpg',
    'assets/images/demo_image.jpg',
    'assets/images/demo_image.jpg',
  ];

  // Grocery categories
  static final List<Map<String, dynamic>> groceryCategories = [
    {'image': 'assets/images/image_1.png', 'title': 'Fruits & Vegetables'},
    {'image': 'assets/images/image_2.png', 'title': 'Fruits & Vegetables'},
    {'image': 'assets/images/image_3.png', 'title': 'Fruits & Vegetables'},
    // {'image': Icons.cookie, 'title': 'Snacks'},
    // {'image': Icons.emoji_food_beverage, 'title': 'Tea & Coffee'},
    // {'image': Icons.icecream, 'title': 'Frozen Foods'},
  ];

  // Electronics categories
  static final List<Map<String, dynamic>> electronicsCategories = [
    {'icon': Icons.phone_android, 'title': 'Smartphones'},
    {'icon': Icons.computer, 'title': 'Laptops'},
    {'icon': Icons.headset, 'title': 'Audio Devices'},
    {'icon': Icons.tv, 'title': 'Televisions'},
    {'icon': Icons.videogame_asset, 'title': 'Gaming'},
    {'icon': Icons.watch, 'title': 'Wearables'},
  ];

  // Fashion categories
  static final List<Map<String, dynamic>> fashionCategories = [
    {'icon': Icons.man, 'title': "Men's Wear"},
    {'icon': Icons.woman, 'title': "Women's Wear"},
    {'icon': Icons.child_care, 'title': "Kids' Wear"},
    {'icon': Icons.watch, 'title': 'Watches'},
    {'icon': Icons.shopping_bag, 'title': 'Bags'},
    {'icon': Icons.sports_baseball, 'title': 'Sports Wear'},
  ];
  // Grocery and kitchen categories
  static final List<Map<String, dynamic>> groceryKitchenCategories = [
    {
      'image': 'assets/images/demo/ashirwad.jpg',
      'title': 'Fruits & Vegetables'
    },
    {'image': 'assets/images/demo/s-l400.jpg', 'title': 'Dairy & Eggs'},
    {'image': 'assets/images/demo/s-l1200.jpg', 'title': 'Beverages'},
    {'image': 'assets/images/demo/surfexcel.jpg', 'title': 'Snacks'},
    {'image': 'assets/images/demo/dantkanti.jpg', 'title': 'Tea & Coffee'},
    {'image': 'assets/images/demo/tazza.jpg', 'title': 'Frozen Foods'},
  ];
}