import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/dummy/sample_products.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/product_provider.dart';
import '../../widgets/banner_slider.dart';
import '../../widgets/category_chip_list.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/product_card.dart';
import '../../widgets/search_bar_widget.dart';
import '../admin/add_edit_product_screen.dart';


class HomeScreen extends StatelessWidget {
  final VoidCallback? onOpenCart;
  final VoidCallback? onOpenWishlist;

  const HomeScreen({
    super.key,
    this.onOpenCart,
    this.onOpenWishlist,
  });

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final authProvider = context.watch<AuthProvider>();
    final products = productProvider.filteredProducts;

    return Scaffold(
      floatingActionButton: authProvider.isAdmin
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Add Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddEditProductScreen()),
                );
              },
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => productProvider.fetchProducts(),
          child: MaxWidthContainer(
            maxWidth: 1280,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // Top Search Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (authProvider.isAdmin) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primarySubtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.shield_rounded, color: AppColors.primary, size: 18),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Admin Mode: Tap products to view or use Floating Action Button to add new items.',
                                    style: TextStyle(
                                      color: AppColors.primaryDark,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SearchBarWidget(),
                      ],
                    ),
                  ),
                ),

                // Hero Promo Banner Slider (Only show when not actively searching)
                if (productProvider.searchQuery.isEmpty &&
                    productProvider.selectedCategory == 'All') ...[
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: BannerSlider(),
                    ),
                  ),
                ],

                // Categories Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: CategoryChipList(
                      categories: SampleProducts.categories,
                      selectedCategory: productProvider.selectedCategory,
                      onCategorySelected: (cat) => productProvider.selectCategory(cat),
                    ),
                  ),
                ),

                // Section Header & Active Filters Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              productProvider.searchQuery.isNotEmpty
                                  ? 'Search Results'
                                  : productProvider.selectedCategory == 'All'
                                      ? 'Featured & Popular'
                                      : productProvider.selectedCategory,
                              style: AppTypography.headingMedium,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primarySubtle,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${products.length}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (productProvider.searchQuery.isNotEmpty ||
                            productProvider.selectedCategory != 'All')
                          TextButton(
                            onPressed: () => productProvider.clearFilters(),
                            child: const Text('Clear Filter'),
                          ),
                      ],
                    ),
                  ),
                ),

                // Product Grid or Empty State
                if (productProvider.isLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No products found',
                      message: 'We couldn\'t find any products matching your query or filter.',
                      actionText: 'Reset Filters',
                      onAction: () => productProvider.clearFilters(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveLayout.getGridColumnCount(context),
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.70,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return ProductCard(product: products[index]);
                        },
                        childCount: products.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
