import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/product_model.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/wishlist_provider.dart';
import '../../widgets/custom_button.dart';
import '../checkout/checkout_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  String? _selectedSize;
  int _activeImageIndex = 0;
  final PageController _imagePageController = PageController();

  final List<String> _sizes = const ['S', 'M', 'L', 'XL', 'Universal'];

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  void _onThumbnailTapped(int index) {
    setState(() {
      _activeImageIndex = index;
    });
    _imagePageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final wishlistProvider = context.watch<WishlistProvider>();
    final isFavorite = wishlistProvider.isFavorite(product.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(product.category),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFavorite ? AppColors.error : AppColors.textPrimary,
            ),
            onPressed: () {
              wishlistProvider.toggleWishlist(product);
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Product link copied to clipboard!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: MaxWidthContainer(
        maxWidth: 1100,
        child: ResponsiveLayout(
          mobile: _buildMobileLayout(context, product),
          desktop: _buildDesktopLayout(context, product),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context, product),
    );
  }

  Widget _buildMobileLayout(BuildContext context, ProductModel product) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMultiImageGallery(product, height: 340),
          Padding(
            padding: const EdgeInsets.all(20),
            child: _buildDetailsContent(context, product),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, ProductModel product) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: _buildMultiImageGallery(product, height: 480),
          ),
          const SizedBox(width: 32),
          Expanded(
            flex: 6,
            child: _buildDetailsContent(context, product),
          ),
        ],
      ),
    );
  }

  Widget _buildMultiImageGallery(ProductModel product, {required double height}) {
    final allImages = product.allImages;

    return Column(
      children: [
        // Main Image Slider
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.divider),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _imagePageController,
                itemCount: allImages.length,
                onPageChanged: (index) {
                  setState(() {
                    _activeImageIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final imgUrl = allImages[index];
                  return Image.network(
                    imgUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.image_not_supported_rounded, size: 64, color: AppColors.textMuted),
                    ),
                  );
                },
              ),
              // Discount Tag
              if (product.discountPercentage > 0)
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${product.discountPercentage}% OFF',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              // Image Counter Pill (e.g. 1 / 4)
              Positioned(
                bottom: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.photo_library_outlined, size: 12, color: Colors.white70),
                      const SizedBox(width: 4),
                      Text(
                        '${_activeImageIndex + 1} / ${allImages.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // 4 Thumbnails Selector Strip
        if (allImages.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              itemCount: allImages.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final isSelected = _activeImageIndex == index;
                final imgUrl = allImages[index];
                return GestureDetector(
                  onTap: () => _onThumbnailTapped(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.divider,
                        width: isSelected ? 2.5 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : null,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.network(
                      imgUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Center(
                        child: Icon(Icons.image, size: 20, color: AppColors.textMuted),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsContent(BuildContext context, ProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category & Rating
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                product.category.toUpperCase(),
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.accent, size: 20),
                const SizedBox(width: 4),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${product.reviewCount} customer reviews)',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Title
        Text(
          product.title,
          style: AppTypography.displayMedium.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 12),
        // Price & Stock
        Row(
          children: [
            Text(
              CurrencyFormatter.format(product.price),
              style: AppTypography.priceLarge.copyWith(fontSize: 28),
            ),
            const SizedBox(width: 12),
            if (product.oldPrice != null && product.oldPrice! > product.price) ...[
              Text(
                CurrencyFormatter.format(product.oldPrice!),
                style: AppTypography.bodyMedium.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: AppColors.textMuted,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: product.isInStock ? AppColors.successLight : AppColors.errorLight,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                product.isInStock ? 'In Stock (${product.stockCount})' : 'Out of Stock',
                style: TextStyle(
                  color: product.isInStock ? const Color(0xFF047857) : AppColors.error,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 32),
        // Description
        Text('About this item', style: AppTypography.headingSmall),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary, height: 1.6),
        ),
        const SizedBox(height: 20),
        // Size Selector
        Text('Select Size', style: AppTypography.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: _sizes.map((size) {
            final isSelected = _selectedSize == size;
            return ChoiceChip(
              label: Text(size),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedSize = selected ? size : null;
                });
              },
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        // Quantity Selector
        Text('Quantity', style: AppTypography.labelLarge),
        const SizedBox(height: 8),
        Container(
          width: 140,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.divider),
            borderRadius: BorderRadius.circular(10),
            color: AppColors.surface,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_rounded, size: 18),
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
              ),
              Text(
                '$_quantity',
                style: AppTypography.headingSmall.copyWith(fontWeight: FontWeight.w700),
              ),
              IconButton(
                icon: const Icon(Icons.add_rounded, size: 18),
                onPressed: _quantity < product.stockCount
                    ? () => setState(() => _quantity++)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, ProductModel product) {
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
            Expanded(
              child: CustomButton(
                text: 'Add to Cart',
                icon: Icons.shopping_bag_outlined,
                variant: ButtonVariant.secondary,
                height: 50,
                onPressed: product.isInStock
                    ? () {
                        context.read<CartProvider>().addToCart(
                              product,
                              quantity: _quantity,
                              selectedSize: _selectedSize,
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added $_quantity x ${product.title} to cart'),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: CustomButton(
                text: 'Buy Now',
                icon: Icons.flash_on_rounded,
                variant: ButtonVariant.primary,
                height: 50,
                onPressed: product.isInStock
                    ? () {
                        context.read<CartProvider>().addToCart(
                              product,
                              quantity: _quantity,
                              selectedSize: _selectedSize,
                            );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        );
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
