import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../providers/cart_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_view.dart';
import '../checkout/checkout_screen.dart';
import '../product_details/product_details_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController = TextEditingController();
  String? _promoError;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyCoupon(CartProvider cart) {
    setState(() => _promoError = null);
    final code = _promoController.text.trim();
    if (code.isEmpty) return;

    final success = cart.applyPromoCode(code);
    if (!success) {
      setState(() {
        _promoError = 'Invalid promo code. Try "GOCART10" or "SAVE20"';
      });
    } else {
      _promoController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code "$code" applied successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    if (cart.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Cart')),
        body: EmptyStateView(
          icon: Icons.shopping_cart_outlined,
          title: 'Your cart is empty',
          message: 'Explore our catalog and add items you like to your shopping cart!',
          actionText: 'Start Shopping',
          onAction: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('My Cart (${cart.totalItemCount})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.error),
            tooltip: 'Clear Cart',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Clear Cart?'),
                  content: const Text('Are you sure you want to remove all items from your cart?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                      onPressed: () {
                        cart.clearCart();
                        Navigator.pop(ctx);
                      },
                      child: const Text('Clear All'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: MaxWidthContainer(
        maxWidth: 1100,
        child: ResponsiveLayout(
          mobile: _buildMobileLayout(context, cart),
          desktop: _buildDesktopLayout(context, cart),
        ),
      ),
      bottomNavigationBar: ResponsiveLayout.isDesktop(context)
          ? null
          : _buildMobileBottomBar(context, cart),
    );
  }

  Widget _buildMobileLayout(BuildContext context, CartProvider cart) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCartItemsList(cart),
          const SizedBox(height: 20),
          _buildPromoCodeSection(cart),
          const SizedBox(height: 20),
          _buildSummaryCard(cart),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, CartProvider cart) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: _buildCartItemsList(cart),
          ),
          const SizedBox(width: 32),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                _buildPromoCodeSection(cart),
                const SizedBox(height: 20),
                _buildSummaryCard(cart),
                const SizedBox(height: 20),
                CustomButton(
                  text: 'Proceed to Checkout',
                  icon: Icons.lock_outline_rounded,
                  variant: ButtonVariant.primary,
                  width: double.infinity,
                  height: 52,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CheckoutScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemsList(CartProvider cart) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cart.items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = cart.items[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Product Image
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsScreen(product: item.product),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    item.product.imageUrl,
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 76,
                      height: 76,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image_not_supported_rounded, size: 28),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.title,
                      style: AppTypography.headingSmall.copyWith(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (item.selectedSize != null)
                      Text(
                        'Size: ${item.selectedSize}',
                        style: AppTypography.bodySmall,
                      ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.format(item.product.price),
                      style: AppTypography.priceMedium.copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
              // Quantity & Delete
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                    onPressed: () => cart.removeItem(item.id),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.divider),
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.background,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: () => cart.updateQuantity(item.id, item.quantity - 1),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.remove, size: 16),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ),
                        InkWell(
                          onTap: () => cart.updateQuantity(item.id, item.quantity + 1),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.add, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPromoCodeSection(CartProvider cart) {
    return Container(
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
            children: [
              const Icon(Icons.local_offer_outlined, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text('Promo Code / Coupon', style: AppTypography.labelLarge),
            ],
          ),
          const SizedBox(height: 12),
          if (cart.appliedPromoCode != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF047857)),
                      const SizedBox(width: 6),
                      Text(
                        '${cart.appliedPromoCode} (${(cart.promoDiscountPercent * 100).toInt()}% OFF)',
                        style: const TextStyle(
                          color: Color(0xFF047857),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => cart.removePromoCode(),
                    child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF047857)),
                  ),
                ],
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promoController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Enter promo (e.g. GOCART10)',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      errorText: _promoError,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CustomButton(
                  text: 'Apply',
                  height: 42,
                  variant: ButtonVariant.secondary,
                  onPressed: () => _applyCoupon(cart),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCard(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order Summary', style: AppTypography.headingSmall),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: AppTypography.bodyMedium),
              Text(CurrencyFormatter.format(cart.subtotal), style: AppTypography.labelLarge),
            ],
          ),
          if (cart.discountAmount > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Discount', style: const TextStyle(color: AppColors.success)),
                Text('-${CurrencyFormatter.format(cart.discountAmount)}',
                    style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700)),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Shipping', style: AppTypography.bodyMedium),
              Text(
                cart.deliveryFee == 0 ? 'FREE' : CurrencyFormatter.format(cart.deliveryFee),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: cart.deliveryFee == 0 ? AppColors.success : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Estimated Tax', style: AppTypography.bodyMedium),
              Text(CurrencyFormatter.format(cart.estimatedTax), style: AppTypography.labelLarge),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppTypography.headingSmall),
              Text(
                CurrencyFormatter.format(cart.grandTotal),
                style: AppTypography.priceLarge.copyWith(fontSize: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBottomBar(BuildContext context, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total', style: AppTypography.bodySmall),
                Text(
                  CurrencyFormatter.format(cart.grandTotal),
                  style: AppTypography.priceMedium.copyWith(fontSize: 20),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: CustomButton(
                text: 'Checkout',
                icon: Icons.arrow_forward_rounded,
                variant: ButtonVariant.primary,
                height: 50,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CheckoutScreen(),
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
