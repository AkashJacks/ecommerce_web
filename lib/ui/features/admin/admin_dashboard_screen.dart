import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/product_model.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/product_provider.dart';
import '../../widgets/status_chip.dart';
import 'add_edit_product_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _productSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _confirmDeleteProduct(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text(
          'Are you sure you want to delete "${product.title}"? This will remove it from the home screen and product catalog.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context.read<ProductProvider>().deleteProduct(product.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Product "${product.title}" removed.'
                          : 'Failed to delete product.',
                    ),
                    backgroundColor: success ? AppColors.error : Colors.black87,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showOrderStatusDialog(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Update Status: ${order.id}'),
        children: OrderStatus.values.map((status) {
          final isSelected = order.status == status;
          return SimpleDialogOption(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<OrderProvider>().updateStatus(order.id, status);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Order ${order.id} status updated to ${status.label}'),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    status.label,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final adminProvider = context.watch<AdminProvider>();
    final authProvider = context.watch<AuthProvider>();

    final totalProducts = adminProvider.getTotalProducts(productProvider.products);
    final lowStockCount = adminProvider.getLowStockCount(productProvider.products);
    final activeOrders = adminProvider.getActiveOrdersCount(orderProvider.orders);
    final totalRevenue = adminProvider.getTotalRevenue(orderProvider.orders);

    final filteredProducts = productProvider.products.where((p) {
      if (_productSearchQuery.isEmpty) return true;
      final q = _productSearchQuery.toLowerCase();
      return p.title.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.id.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'ADMIN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('Control Panel'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore_page_outlined),
            tooltip: 'Reset to Default Catalog',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset Catalog?'),
                  content: const Text(
                    'This will reload the initial sample catalog of products into storage.',
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () {
                        productProvider.resetDefaultCatalog();
                        Navigator.pop(ctx);
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app_rounded),
            tooltip: 'Switch to Customer View',
            onPressed: () async {
              await authProvider.switchToCustomer();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Switched to Customer mode'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          indicatorColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            Tab(
              icon: const Icon(Icons.inventory_2_outlined),
              text: 'Products ($totalProducts)',
            ),
            Tab(
              icon: const Icon(Icons.shopping_bag_outlined),
              text: 'Store Orders (${orderProvider.orders.length})',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AddEditProductScreen(),
            ),
          );
        },
      ),
      body: MaxWidthContainer(
        maxWidth: 1200,
        child: Column(
          children: [
            // KPI Summary Cards
            Padding(
              padding: const EdgeInsets.all(16),
              child: ResponsiveLayout(
                mobile: _buildKpiGrid(totalProducts, lowStockCount, activeOrders, totalRevenue, crossAxisCount: 2),
                desktop: _buildKpiGrid(totalProducts, lowStockCount, activeOrders, totalRevenue, crossAxisCount: 4),
              ),
            ),
            const Divider(height: 1),
            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Products Management
                  _buildProductsTab(context, filteredProducts),
                  // Tab 2: Orders Management
                  _buildOrdersTab(context, orderProvider.orders),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiGrid(
    int totalProducts,
    int lowStockCount,
    int activeOrders,
    double totalRevenue, {
    required int crossAxisCount,
  }) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      childAspectRatio: 2.2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildKpiCard(
          title: 'Total Products',
          value: '$totalProducts',
          icon: Icons.grid_view_rounded,
          color: AppColors.primary,
        ),
        _buildKpiCard(
          title: 'Total Revenue',
          value: CurrencyFormatter.formatCompact(totalRevenue),
          icon: Icons.monetization_on_rounded,
          color: const Color(0xFF059669),
        ),
        _buildKpiCard(
          title: 'Active Orders',
          value: '$activeOrders',
          icon: Icons.local_shipping_rounded,
          color: const Color(0xFF0284C7),
        ),
        _buildKpiCard(
          title: 'Low Stock Alert',
          value: '$lowStockCount',
          icon: Icons.warning_amber_rounded,
          color: AppColors.error,
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: AppTypography.bodySmall, maxLines: 1),
                Text(
                  value,
                  style: AppTypography.headingMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTab(BuildContext context, List<ProductModel> products) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _productSearchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search products by title or category...',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              suffixIcon: _productSearchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _productSearchQuery = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? Center(
                  child: Text('No products match "$_productSearchQuery"',
                      style: AppTypography.bodyMedium),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  itemCount: products.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              product.imageUrl,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 56,
                                height: 56,
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.image_not_supported_rounded, size: 24),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.title,
                                  style: AppTypography.labelLarge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Text(
                                      product.category,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text('•', style: AppTypography.bodySmall),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Stock: ${product.stockCount}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: product.stockCount <= 10
                                            ? AppColors.error
                                            : AppColors.textSecondary,
                                        fontWeight: product.stockCount <= 10
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  CurrencyFormatter.format(product.price),
                                  style: AppTypography.priceMedium.copyWith(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                                tooltip: 'Edit Product',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => AddEditProductScreen(productToEdit: product),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                                tooltip: 'Delete Product',
                                onPressed: () => _confirmDeleteProduct(context, product),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildOrdersTab(BuildContext context, List<OrderModel> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Text('No orders received yet.', style: AppTypography.bodyMedium),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.id,
                    style: AppTypography.labelLarge.copyWith(color: AppColors.primary),
                  ),
                  InkWell(
                    onTap: () => _showOrderStatusDialog(context, order),
                    borderRadius: BorderRadius.circular(20),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusChip(status: order.status),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down_rounded, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Customer: ${order.shippingAddress.fullName} • ${order.shippingAddress.phone}',
                style: AppTypography.bodyMedium,
              ),
              Text(
                'Address: ${order.shippingAddress.formattedAddress}',
                style: AppTypography.bodySmall,
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${order.items.length} items (${order.paymentMethod})',
                    style: AppTypography.bodySmall,
                  ),
                  Text(
                    CurrencyFormatter.format(order.totalAmount),
                    style: AppTypography.priceMedium.copyWith(fontSize: 16),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
