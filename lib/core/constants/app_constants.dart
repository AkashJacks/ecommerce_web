class AppConstants {
  AppConstants._();

  static const String appName = 'GoCart';
  static const String appTagline = 'Your Smart eCommerce Destination';
  static const String appVersion = '1.0.0';

  // SharedPreferences Keys
  static const String keyProducts = 'gocart_products_v1';
  static const String keyCartItems = 'gocart_cart_items_v1';
  static const String keyOrders = 'gocart_orders_v1';
  static const String keyWishlist = 'gocart_wishlist_v1';
  static const String keyUserRole = 'gocart_user_role_v1';
  static const String keyUserProfile = 'gocart_user_profile_v1';
  static const String keyThemeMode = 'gocart_theme_mode_v1';
  static const String keyFirstLaunch = 'gocart_is_first_launch_v1';

  // Admin Defaults
  static const String defaultAdminPin = '1234';

  // Currency
  static const String defaultCurrencySymbol = '\$';
  static const String defaultCurrencyCode = 'USD';

  // Promo Codes (Sample)
  static const Map<String, double> validPromoCodes = {
    'GOCART10': 0.10, // 10% discount
    'SAVE20': 0.20, // 20% discount
    'WELCOME50': 0.50, // 50% discount
  };

  // Delivery configuration
  static const double freeDeliveryThreshold = 50.0;
  static const double standardDeliveryFee = 4.99;
  static const double defaultTaxRate = 0.08; // 8%
}
