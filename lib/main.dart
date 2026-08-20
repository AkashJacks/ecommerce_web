import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/services/api_service.dart';
import 'data/services/local_storage_service.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/wishlist_provider.dart';
import 'ui/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Local Storage & API settings
  final storageService = LocalStorageService.instance;
  await ApiService.instance.init();

  // Initialize Hybrid Repositories (Auto-syncs with XAMPP MySQL or offline SharedPreferences)
  final productRepository = HybridProductRepository();
  final orderRepository = HybridOrderRepository();
  final authRepository = LocalAuthRepository(storage: storageService);

  runApp(
    GoCartApp(
      productRepository: productRepository,
      orderRepository: orderRepository,
      authRepository: authRepository,
      storageService: storageService,
    ),
  );
}

class GoCartApp extends StatelessWidget {
  final ProductRepository productRepository;
  final OrderRepository orderRepository;
  final AuthRepository authRepository;
  final LocalStorageService storageService;

  const GoCartApp({
    super.key,
    required this.productRepository,
    required this.orderRepository,
    required this.authRepository,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(repository: authRepository),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(repository: productRepository),
        ),
        ChangeNotifierProvider<CartProvider>(
          create: (_) => CartProvider(storage: storageService),
        ),
        ChangeNotifierProvider<WishlistProvider>(
          create: (_) => WishlistProvider(storage: storageService),
        ),
        ChangeNotifierProvider<OrderProvider>(
          create: (_) => OrderProvider(repository: orderRepository),
        ),
        ChangeNotifierProvider<AdminProvider>(
          create: (_) => AdminProvider(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const MainNavigationScreen(),
      ),
    );
  }
}
