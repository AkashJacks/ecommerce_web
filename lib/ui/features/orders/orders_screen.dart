import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/order_model.dart';
import '../../../providers/order_provider.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_chip.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Active', 'Delivered', 'Cancelled'];

  List<OrderModel> _filterOrders(List<OrderModel> orders) {
    if (_selectedFilter == 'All') return orders;
    if (_selectedFilter == 'Active') {
      return orders
          .where((o) =>
              o.status == OrderStatus.pending ||
              o.status == OrderStatus.processing ||
              o.status == OrderStatus.shipped)
          .toList();
    }
    if (_selectedFilter == 'Delivered') {
      return orders.where((o) => o.status == OrderStatus.delivered).toList();
    }
    if (_selectedFilter == 'Cancelled') {
      return orders.where((o) => o.status == OrderStatus.cancelled).toList();
    }
    return orders;
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();

    if (orderProvider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (orderProvider.orders.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Orders')),
        body: EmptyStateView(
          icon: Icons.inventory_2_outlined,
          title: 'No orders yet',
          message: 'You have not placed any orders yet. Start shopping and track your orders here!',
          actionText: 'Browse Catalog',
          onAction: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      );
    }

    final filteredList = _filterOrders(orderProvider.orders);

    return Scaffold(
      appBar: AppBar(
        title: Text('My Orders (${orderProvider.orders.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => orderProvider.fetchOrders(),
          ),
        ],
      ),
      body: MaxWidthContainer(
        maxWidth: 900,
        child: Column(
          children: [
            // Filter Pills
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final isSelected = _selectedFilter == filter;
                    return ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedFilter = filter);
                        }
                      },
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                    );
                  },
                ),
              ),
            ),
            // Orders List
            Expanded(
              child: filteredList.isEmpty
                  ? Center(
                      child: Text(
                        'No $_selectedFilter orders found.',
                        style: AppTypography.bodyMedium,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredList.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final order = filteredList[index];
                        final formattedDate =
                            DateFormat('MMM d, yyyy • h:mm a').format(order.orderDate);

                        return InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => OrderDetailsScreen(order: order),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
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
                                      style: AppTypography.labelLarge.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    StatusChip(status: order.status),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  formattedDate,
                                  style: AppTypography.bodySmall,
                                ),
                                const Divider(height: 20),
                                // Thumbnails Preview
                                Row(
                                  children: [
                                    ...order.items.take(3).map((item) => Container(
                                          margin: const EdgeInsets.only(right: 8),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Image.network(
                                              item.product.imageUrl,
                                              width: 48,
                                              height: 48,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) => Container(
                                                width: 48,
                                                height: 48,
                                                color: Colors.grey.shade200,
                                                child: const Icon(Icons.image, size: 20),
                                              ),
                                            ),
                                          ),
                                        )),
                                    if (order.items.length > 3)
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: AppColors.primarySubtle,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '+${order.items.length - 3}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    const Spacer(),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${order.items.length} ${order.items.length == 1 ? 'item' : 'items'}',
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
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
