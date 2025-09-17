import 'package:blinkit_clone/core/theme/app_colors.dart';
import 'package:blinkit_clone/view/screens/authentication/login_screen.dart';
import 'package:blinkit_clone/view/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'data/hive_storage/address_storage.dart';
import 'data/hive_storage/cart_Service.dart';
import 'data/hive_storage/favorite_storage.dart';
import 'data/models/address_model.dart';
import 'data/models/document_print_job.dart';
import 'data/models/product_model.dart';
import 'data/providers/address_provider.dart';
import 'data/providers/cart_provider.dart';
import 'data/providers/favorite_provider.dart';
import 'data/providers/theme_provider.dart';
import 'view/screens/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 1. Get application documents directory
    final appDocumentDir = await getApplicationDocumentsDirectory();

    // 2. Initialize Hive with the valid path
    await Hive.initFlutter(appDocumentDir.path);

    // 3. Register adapter (typeId must match your model)
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProductAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(AddressAdapter());
    }
    Hive.registerAdapter(DocumentPrintJobAdapter());
    // 4. Open box
    await Hive.openBox<Product>('cart');
    await Hive.openBox<Product>('favorites');
    await Hive.openBox<Address>('user_addresses');
    await Hive.initFlutter();
    await Hive.deleteBoxFromDisk('addresses');
    runApp(const MyApp());
  } catch (e) {
    print('Hive initialization failed: $e');
    // Fallback - run app without Hive persistence
    runApp(const MyApp());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override

  Widget build(BuildContext context) {
    final CartService cartService = CartService();
    final FavoritesService favoritesService = FavoritesService();
    final AddressService addressService = AddressService();
    // Initialize address service

    addressService.init();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (context) => CartProvider(cartService)..loadCartItems(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              FavoritesProvider(favoritesService)..loadFavorites(),
        ),
        ChangeNotifierProvider(
          create: (context) => AddressProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Flutter Demo',
            themeMode: themeProvider.themeMode, // <-- important
            theme: ThemeData(
                fontFamily: "CeraPro",
              scaffoldBackgroundColor: Colors.white, // Light grey background
              colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryLight),
              useMaterial3: true,
            ),

            darkTheme: ThemeData.dark(), // optional dark theme
            home: SplashScreen(),
          );
        },

      ),
    );
  }
}
