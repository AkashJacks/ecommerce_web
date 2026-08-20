import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/order_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/order_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _streetController;
  late final TextEditingController _cityController;
  late final TextEditingController _zipController;

  String _paymentMethod = 'Credit / Debit Card';
  bool _isProcessing = false;

  final List<String> _paymentOptions = [
    'Credit / Debit Card',
    'UPI / Net Banking',
    'Cash on Delivery',
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user.name);
    _phoneController = TextEditingController(text: user.phone);
    _streetController = TextEditingController(text: user.address);
    _cityController = TextEditingController(text: 'Springfield');
    _zipController = TextEditingController(text: '97477');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _handlePlaceOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty!')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    final shippingAddress = ShippingAddress(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
      zipCode: _zipController.text.trim(),
    );

    final order = await context.read<OrderProvider>().placeOrder(
          items: cart.items,
          subtotal: cart.subtotal,
          discount: cart.discountAmount,
          deliveryFee: cart.deliveryFee,
          totalAmount: cart.grandTotal,
          shippingAddress: shippingAddress,
          paymentMethod: _paymentMethod,
        );

    setState(() => _isProcessing = false);

    if (order != null && mounted) {
      // Clear cart
      await cart.clearCart();

      if (!mounted) return;
      // Navigate to success
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(order: order),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to place order. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: MaxWidthContainer(
        maxWidth: 1000,
        child: Form(
          key: _formKey,
          child: ResponsiveLayout(
            mobile: _buildMobileLayout(context, cart),
            desktop: _buildDesktopLayout(context, cart),
          ),
        ),
      ),
      bottomNavigationBar: ResponsiveLayout.isDesktop(context)
          ? null
          : _buildBottomCheckoutBar(context, cart),
    );
  }

  Widget _buildMobileLayout(BuildContext context, CartProvider cart) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildShippingSection(),
          const SizedBox(height: 24),
          _buildPaymentSection(),
          const SizedBox(height: 24),
          _buildOrderSummarySection(cart),
          const SizedBox(height: 40),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildShippingSection(),
                const SizedBox(height: 24),
                _buildPaymentSection(),
              ],
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                _buildOrderSummarySection(cart),
                const SizedBox(height: 20),
                CustomButton(
                  text: 'Place Order Now',
                  icon: Icons.lock_outline_rounded,
                  variant: ButtonVariant.primary,
                  width: double.infinity,
                  height: 52,
                  isLoading: _isProcessing,
                  onPressed: _handlePlaceOrder,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShippingSection() {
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
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Text('Shipping Address', style: AppTypography.headingSmall),
            ],
          ),
          const Divider(height: 24),
          CustomTextField(
            label: 'Full Name',
            hintText: 'e.g. John Doe',
            controller: _nameController,
            validator: Validators.requiredField,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Phone Number',
            hintText: 'e.g. +1 555-019-2834',
            keyboardType: TextInputType.phone,
            controller: _phoneController,
            validator: Validators.requiredField,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: 'Street Address',
            hintText: 'e.g. 123 Market Street, Apt 4B',
            controller: _streetController,
            validator: Validators.requiredField,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'City',
                  hintText: 'City',
                  controller: _cityController,
                  validator: Validators.requiredField,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  label: 'Zip Code',
                  hintText: 'Zip Code',
                  controller: _zipController,
                  validator: Validators.requiredField,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection() {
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
          Row(
            children: [
              const Icon(Icons.payment_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Text('Payment Method', style: AppTypography.headingSmall),
            ],
          ),
          const Divider(height: 24),
          ..._paymentOptions.map((method) {
            final isSelected = _paymentMethod == method;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.divider,
                  width: isSelected ? 1.8 : 1,
                ),
                color: isSelected ? AppColors.primarySubtle : Colors.transparent,
              ),
              child: ListTile(
                onTap: () => setState(() => _paymentMethod = method),
                leading: Icon(
                  method.contains('Card')
                      ? Icons.credit_card_rounded
                      : method.contains('UPI')
                          ? Icons.account_balance_wallet_rounded
                          : Icons.local_atm_rounded,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
                title: Text(
                  method,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.radio_button_checked, color: AppColors.primary)
                    : const Icon(Icons.radio_button_off, color: AppColors.textMuted),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOrderSummarySection(CartProvider cart) {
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
          Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Text('Order Summary (${cart.totalItemCount} items)', style: AppTypography.headingSmall),
            ],
          ),
          const Divider(height: 24),
          // Items list Preview
          ...cart.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.product.imageUrl,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 44,
                          height: 44,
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
                            style: AppTypography.labelMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text('Qty: ${item.quantity}', style: AppTypography.bodySmall),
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
          const Divider(height: 20),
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
                Text('Discount (${cart.appliedPromoCode})', style: const TextStyle(color: AppColors.success)),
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
              Text('Estimated Tax (8%)', style: AppTypography.bodyMedium),
              Text(CurrencyFormatter.format(cart.estimatedTax), style: AppTypography.labelLarge),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Grand Total', style: AppTypography.headingSmall),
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

  Widget _buildBottomCheckoutBar(BuildContext context, CartProvider cart) {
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
                Text('Total to pay', style: AppTypography.bodySmall),
                Text(
                  CurrencyFormatter.format(cart.grandTotal),
                  style: AppTypography.priceMedium.copyWith(fontSize: 20),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: CustomButton(
                text: 'Place Order',
                icon: Icons.lock_outline_rounded,
                variant: ButtonVariant.primary,
                height: 50,
                isLoading: _isProcessing,
                onPressed: _handlePlaceOrder,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
