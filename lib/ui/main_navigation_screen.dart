import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_typography.dart';
import '../core/utils/responsive_layout.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import 'features/admin/admin_dashboard_screen.dart';
import 'features/cart/cart_screen.dart';
import 'features/home/home_screen.dart';
import 'features/orders/orders_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/wishlist/wishlist_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final wishlistProvider = context.watch<WishlistProvider>();
    final authProvider = context.watch<AuthProvider>();
    final isDesktop = ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context);

    final List<Widget> screens = [
      HomeScreen(
        onOpenCart: () => _onTabSelected(2),
        onOpenWishlist: () => _onTabSelected(1),
      ),
      const WishlistScreen(),
      const CartScreen(),
      const OrdersScreen(),
      if (authProvider.isAdmin) const AdminDashboardScreen(),
      const ProfileScreen(),
    ];

    // Adjust index if out of bounds after role switch
    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      body: Row(
        children: [
          // Navigation Rail on Web / Desktop
          if (isDesktop) ...[
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _onTabSelected,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.shopping_bag_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'GoCart',
                      style: AppTypography.headingMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront_rounded),
                  label: Text('Shop'),
                ),
                NavigationRailDestination(
                  icon: Badge(
                    isLabelVisible: wishlistProvider.itemCount > 0,
                    label: Text('${wishlistProvider.itemCount}'),
                    child: const Icon(Icons.favorite_border_rounded),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: wishlistProvider.itemCount > 0,
                    label: Text('${wishlistProvider.itemCount}'),
                    child: const Icon(Icons.favorite_rounded),
                  ),
                  label: const Text('Wishlist'),
                ),
                NavigationRailDestination(
                  icon: Badge(
                    isLabelVisible: cartProvider.totalItemCount > 0,
                    label: Text('${cartProvider.totalItemCount}'),
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: cartProvider.totalItemCount > 0,
                    label: Text('${cartProvider.totalItemCount}'),
                    child: const Icon(Icons.shopping_cart_rounded),
                  ),
                  label: const Text('Cart'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long_rounded),
                  label: Text('Orders'),
                ),
                if (authProvider.isAdmin)
                  const NavigationRailDestination(
                    icon: Icon(Icons.admin_panel_settings_outlined),
                    selectedIcon: Icon(Icons.admin_panel_settings_rounded),
                    label: Text('Admin'),
                  ),
                const NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(thickness: 1, width: 1),
          ],
          // Main Body Screen
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
          ),
        ],
      ),
      // Bottom Navigation Bar on Mobile
      bottomNavigationBar: isDesktop
          ? null
          : BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _onTabSelected,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textMuted,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.storefront_outlined),
                  activeIcon: Icon(Icons.storefront_rounded),
                  label: 'Shop',
                ),
                BottomNavigationBarItem(
                  icon: Badge(
                    isLabelVisible: wishlistProvider.itemCount > 0,
                    label: Text('${wishlistProvider.itemCount}'),
                    child: const Icon(Icons.favorite_outline_rounded),
                  ),
                  activeIcon: Badge(
                    isLabelVisible: wishlistProvider.itemCount > 0,
                    label: Text('${wishlistProvider.itemCount}'),
                    child: const Icon(Icons.favorite_rounded),
                  ),
                  label: 'Wishlist',
                ),
                BottomNavigationBarItem(
                  icon: Badge(
                    isLabelVisible: cartProvider.totalItemCount > 0,
                    label: Text('${cartProvider.totalItemCount}'),
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                  activeIcon: Badge(
                    isLabelVisible: cartProvider.totalItemCount > 0,
                    label: Text('${cartProvider.totalItemCount}'),
                    child: const Icon(Icons.shopping_cart_rounded),
                  ),
                  label: 'Cart',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined),
                  activeIcon: Icon(Icons.receipt_long_rounded),
                  label: 'Orders',
                ),
                if (authProvider.isAdmin)
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.admin_panel_settings_outlined),
                    activeIcon: Icon(Icons.admin_panel_settings_rounded),
                    label: 'Admin',
                  ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
    );
  }
}
