import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/order_model.dart';
import '../../widgets/status_chip.dart';

class OrderDetailsScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsScreen({super.key, required this.order});

  int _getStatusStep(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.processing:
        return 1;
      case OrderStatus.shipped:
        return 2;
      case OrderStatus.delivered:
        return 3;
      case OrderStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = _getStatusStep(order.status);
    final formattedDate = DateFormat('MMMM d, yyyy • h:mm a').format(order.orderDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
      ),
      body: MaxWidthContainer(
        maxWidth: 800,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Order ID', style: AppTypography.bodySmall),
                            Text(
                              order.id,
                              style: AppTypography.headingSmall.copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                        StatusChip(status: order.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Placed on $formattedDate',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Timeline Tracker (if not cancelled)
              if (order.status != OrderStatus.cancelled) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tracking Timeline', style: AppTypography.headingSmall),
                      const SizedBox(height: 16),
                      _buildTimelineItem(
                        title: 'Order Placed',
                        subtitle: 'We have received your order.',
                        isDone: currentStep >= 0,
                        isCurrent: currentStep == 0,
                      ),
                      _buildTimelineItem(
                        title: 'Processing',
                        subtitle: 'Your items are being packed at the warehouse.',
                        isDone: currentStep >= 1,
                        isCurrent: currentStep == 1,
                      ),
                      _buildTimelineItem(
                        title: 'Shipped',
                        subtitle: 'Package is on the way with courier.',
                        isDone: currentStep >= 2,
                        isCurrent: currentStep == 2,
                      ),
                      _buildTimelineItem(
                        title: 'Delivered',
                        subtitle: 'Delivered to your doorstep.',
                        isDone: currentStep >= 3,
                        isCurrent: currentStep == 3,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Ordered Items
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Items (${order.items.length})', style: AppTypography.headingSmall),
                    const Divider(height: 24),
                    ...order.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  item.product.imageUrl,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    width: 50,
                                    height: 50,
                                    color: Colors.grey.shade200,
                                    child: const Icon(Icons.image, size: 20),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.title,
                                      style: AppTypography.labelLarge,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${CurrencyFormatter.format(item.product.price)} x ${item.quantity}',
                                      style: AppTypography.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                CurrencyFormatter.format(item.subtotal),
                                style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        )),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal', style: AppTypography.bodyMedium),
                        Text(CurrencyFormatter.format(order.subtotal), style: AppTypography.labelLarge),
                      ],
                    ),
                    if (order.discount > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Discount', style: TextStyle(color: AppColors.success)),
                          Text('-${CurrencyFormatter.format(order.discount)}',
                              style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Delivery Fee', style: AppTypography.bodyMedium),
                        Text(
                          order.deliveryFee == 0 ? 'FREE' : CurrencyFormatter.format(order.deliveryFee),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: order.deliveryFee == 0 ? AppColors.success : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Grand Total', style: AppTypography.headingSmall),
                        Text(
                          CurrencyFormatter.format(order.totalAmount),
                          style: AppTypography.priceLarge.copyWith(fontSize: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Shipping & Payment Info
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delivery & Payment Details', style: AppTypography.headingSmall),
                    const Divider(height: 24),
                    Text('Recipient', style: AppTypography.bodySmall),
                    Text(
                      '${order.shippingAddress.fullName} (${order.shippingAddress.phone})',
                      style: AppTypography.labelMedium,
                    ),
                    const SizedBox(height: 12),
                    Text('Shipping Address', style: AppTypography.bodySmall),
                    Text(
                      order.shippingAddress.formattedAddress,
                      style: AppTypography.labelMedium,
                    ),
                    const SizedBox(height: 12),
                    Text('Payment Method', style: AppTypography.bodySmall),
                    Text(
                      order.paymentMethod,
                      style: AppTypography.labelMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required bool isDone,
    required bool isCurrent,
    bool isLast = false,
  }) {
    final color = isDone ? AppColors.primary : AppColors.divider;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? AppColors.primary : Colors.transparent,
                border: Border.all(color: color, width: 2),
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isDone ? AppColors.primary : AppColors.divider,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: isCurrent || isDone ? FontWeight.w700 : FontWeight.w500,
                    color: isDone ? AppColors.textPrimary : AppColors.textMuted,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDone ? AppColors.textSecondary : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
