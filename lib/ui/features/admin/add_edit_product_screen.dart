import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/utils/validators.dart';
import '../../../data/dummy/sample_products.dart';
import '../../../data/models/product_model.dart';
import '../../../providers/product_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? productToEdit;

  const AddEditProductScreen({super.key, this.productToEdit});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _oldPriceController;
  late final TextEditingController _imageUrl1Controller;
  late final TextEditingController _imageUrl2Controller;
  late final TextEditingController _imageUrl3Controller;
  late final TextEditingController _imageUrl4Controller;
  late final TextEditingController _stockController;
  late final TextEditingController _tagsController;

  int _selectedPreviewTab = 0;
  late String _selectedCategory;
  late double _rating;
  late bool _isFeatured;
  late bool _isPopular;
  bool _isSaving = false;

  bool get isEditing => widget.productToEdit != null;

  @override
  void initState() {
    super.initState();
    final p = widget.productToEdit;

    final allImgs = p?.allImages ?? [];
    final img1 = allImgs.isNotEmpty ? allImgs[0] : (p?.imageUrl ?? '');
    final img2 = allImgs.length > 1 ? allImgs[1] : (p?.imageUrl2 ?? '');
    final img3 = allImgs.length > 2 ? allImgs[2] : (p?.imageUrl3 ?? '');
    final img4 = allImgs.length > 3 ? allImgs[3] : (p?.imageUrl4 ?? '');

    _titleController = TextEditingController(text: p?.title ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _priceController = TextEditingController(text: p != null ? p.price.toString() : '');
    _oldPriceController =
        TextEditingController(text: p?.oldPrice != null ? p!.oldPrice.toString() : '');
    _imageUrl1Controller = TextEditingController(text: img1);
    _imageUrl2Controller = TextEditingController(text: img2);
    _imageUrl3Controller = TextEditingController(text: img3);
    _imageUrl4Controller = TextEditingController(text: img4);
    _stockController =
        TextEditingController(text: p != null ? p.stockCount.toString() : '20');
    _tagsController = TextEditingController(text: p?.tags.join(', ') ?? '');

    _selectedCategory = p?.category ?? 'Electronics';
    _rating = p?.rating ?? 4.5;
    _isFeatured = p?.isFeatured ?? false;
    _isPopular = p?.isPopular ?? false;

    // Listen for image URL updates to refresh live preview
    _imageUrl1Controller.addListener(() => setState(() {}));
    _imageUrl2Controller.addListener(() => setState(() {}));
    _imageUrl3Controller.addListener(() => setState(() {}));
    _imageUrl4Controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _oldPriceController.dispose();
    _imageUrl1Controller.dispose();
    _imageUrl2Controller.dispose();
    _imageUrl3Controller.dispose();
    _imageUrl4Controller.dispose();
    _stockController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  String _getActivePreviewUrl() {
    switch (_selectedPreviewTab) {
      case 0:
        return _imageUrl1Controller.text.trim();
      case 1:
        return _imageUrl2Controller.text.trim();
      case 2:
        return _imageUrl3Controller.text.trim();
      case 3:
        return _imageUrl4Controller.text.trim();
      default:
        return _imageUrl1Controller.text.trim();
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty)
        .toList();

    final price = double.parse(_priceController.text.trim());
    final oldPrice = _oldPriceController.text.trim().isNotEmpty
        ? double.tryParse(_oldPriceController.text.trim())
        : null;
    final stock = int.parse(_stockController.text.trim());

    final img1 = _imageUrl1Controller.text.trim();
    final img2 = _imageUrl2Controller.text.trim().isNotEmpty ? _imageUrl2Controller.text.trim() : null;
    final img3 = _imageUrl3Controller.text.trim().isNotEmpty ? _imageUrl3Controller.text.trim() : null;
    final img4 = _imageUrl4Controller.text.trim().isNotEmpty ? _imageUrl4Controller.text.trim() : null;

    final imageList = <String>[img1];
    if (img2 != null) imageList.add(img2);
    if (img3 != null) imageList.add(img3);
    if (img4 != null) imageList.add(img4);

    final product = ProductModel(
      id: widget.productToEdit?.id ?? 'prod_${_uuid.v4().substring(0, 8)}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      price: price,
      oldPrice: oldPrice,
      category: _selectedCategory,
      imageUrl: img1,
      imageUrl2: img2,
      imageUrl3: img3,
      imageUrl4: img4,
      images: imageList,
      rating: _rating,
      reviewCount: widget.productToEdit?.reviewCount ?? 1,
      stockCount: stock,
      isFeatured: _isFeatured,
      isPopular: _isPopular,
      tags: tags,
      createdAt: widget.productToEdit?.createdAt ?? DateTime.now(),
    );

    final provider = context.read<ProductProvider>();
    bool success;

    if (isEditing) {
      success = await provider.updateProduct(product);
    } else {
      success = await provider.addProduct(product);
    }

    setState(() => _isSaving = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Product "${product.title}" updated successfully!'
                : 'Product "${product.title}" added to store with 4 images!',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save product.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = SampleProducts.categories.where((c) => c != 'All').toList();
    final activeUrl = _getActivePreviewUrl();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product (4 Images)' : 'Add New Product (4 Images)'),
      ),
      body: MaxWidthContainer(
        maxWidth: 850,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 4-Image Preview Gallery Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.photo_library_rounded, color: AppColors.primary, size: 20),
                              const SizedBox(width: 8),
                              Text('Product Visuals (4 Angle Preview)', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                            ],
                          ),
                          Text('Image ${_selectedPreviewTab + 1} of 4', style: AppTypography.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Main Active Image Display
                      Container(
                        height: 220,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.divider),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: activeUrl.isNotEmpty
                            ? Image.network(
                                activeUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.broken_image_rounded, size: 40, color: AppColors.error),
                                      SizedBox(height: 4),
                                      Text('Invalid Image URL', style: TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                ),
                              )
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate_rounded,
                                      size: 48,
                                      color: AppColors.textMuted.withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(height: 6),
                                    Text('No URL for Image ${_selectedPreviewTab + 1}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                  ],
                                ),
                              ),
                      ),
                      const SizedBox(height: 12),
                      // 4 Preview Selector Buttons
                      Row(
                        children: List.generate(4, (index) {
                          final isSelected = _selectedPreviewTab == index;
                          final hasUrl = (index == 0 && _imageUrl1Controller.text.isNotEmpty) ||
                              (index == 1 && _imageUrl2Controller.text.isNotEmpty) ||
                              (index == 2 && _imageUrl3Controller.text.isNotEmpty) ||
                              (index == 3 && _imageUrl4Controller.text.isNotEmpty);

                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: index < 3 ? 8 : 0),
                              child: InkWell(
                                onTap: () => setState(() => _selectedPreviewTab = index),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary : AppColors.background,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : AppColors.divider,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'View ${index + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        hasUrl ? '• Loaded' : '• Empty',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isSelected
                                              ? Colors.white70
                                              : hasUrl
                                                  ? AppColors.success
                                                  : AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Title & Category
                CustomTextField(
                  label: 'Product Title *',
                  hintText: 'e.g. Wireless Noise Cancelling Headphones',
                  controller: _titleController,
                  validator: (v) => Validators.requiredField(v, 'Title is required'),
                ),
                const SizedBox(height: 16),

                Text('Category', style: AppTypography.labelMedium),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: categories.contains(_selectedCategory) ? _selectedCategory : categories.first,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedCategory = val);
                    }
                  },
                ),
                const SizedBox(height: 20),

                // 4 IMAGE URL INPUTS SECTION
                Text('Product Photography (4 Images)', style: AppTypography.headingSmall.copyWith(fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  'Provide up to 4 high quality image URLs showing different perspectives (Front, Side, Back, Detail/Lifestyle).',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 12),

                CustomTextField(
                  label: 'Image 1: Main View / Thumbnail * (Required)',
                  hintText: 'https://images.unsplash.com/... (Main photo)',
                  controller: _imageUrl1Controller,
                  prefixIcon: const Icon(Icons.looks_one_rounded, color: AppColors.primary),
                  validator: Validators.validUrl,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  label: 'Image 2: Side / Angle View (Optional)',
                  hintText: 'https://images.unsplash.com/... (Side view)',
                  controller: _imageUrl2Controller,
                  prefixIcon: const Icon(Icons.looks_two_rounded, color: AppColors.secondary),
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  label: 'Image 3: Back / Context View (Optional)',
                  hintText: 'https://images.unsplash.com/... (Back / packaging view)',
                  controller: _imageUrl3Controller,
                  prefixIcon: const Icon(Icons.looks_3_rounded, color: Color(0xFF8B5CF6)),
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  label: 'Image 4: Lifestyle / Close-Up Detail View (Optional)',
                  hintText: 'https://images.unsplash.com/... (In-use / texture close-up)',
                  controller: _imageUrl4Controller,
                  prefixIcon: const Icon(Icons.looks_4_rounded, color: AppColors.accent),
                ),
                const SizedBox(height: 20),

                // Pricing
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Selling Price (\$)*',
                        hintText: 'e.g. 149.99',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        controller: _priceController,
                        validator: (v) => Validators.positiveNumber(v, 'Price'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        label: 'Original Price (\$ MRP)',
                        hintText: 'e.g. 199.99 (Optional)',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        controller: _oldPriceController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Stock & Rating
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Stock Quantity *',
                        hintText: 'e.g. 25',
                        keyboardType: TextInputType.number,
                        controller: _stockController,
                        validator: (v) => Validators.positiveInteger(v, 'Stock'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Rating (${_rating.toStringAsFixed(1)})', style: AppTypography.labelMedium),
                          Slider(
                            value: _rating,
                            min: 1.0,
                            max: 5.0,
                            divisions: 8,
                            activeColor: AppColors.accent,
                            label: _rating.toStringAsFixed(1),
                            onChanged: (val) => setState(() => _rating = val),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Product Description *',
                  hintText: 'Enter detailed specifications, dimensions, features and warranty...',
                  controller: _descriptionController,
                  maxLines: 4,
                  validator: (v) => Validators.requiredField(v, 'Description is required'),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Search Tags (Comma separated)',
                  hintText: 'e.g. headphones, audio, wireless, noise-cancelling',
                  controller: _tagsController,
                ),
                const SizedBox(height: 20),

                // Switches for Featured & Popular
                Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.divider),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        title: const Text('Featured on Home Screen'),
                        subtitle: const Text('Highlighted in top featured carousel & deals'),
                        value: _isFeatured,
                        activeThumbColor: AppColors.primary,
                        onChanged: (v) => setState(() => _isFeatured = v),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        title: const Text('Popular / Trending Product'),
                        subtitle: const Text('Highlighted in trending customer searches'),
                        value: _isPopular,
                        activeThumbColor: AppColors.primary,
                        onChanged: (v) => setState(() => _isPopular = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Submit Button
                CustomButton(
                  text: isEditing ? 'Update Product Details' : 'Publish Product to Store (4 Images)',
                  icon: isEditing ? Icons.save_rounded : Icons.add_photo_alternate_rounded,
                  variant: ButtonVariant.primary,
                  width: double.infinity,
                  height: 52,
                  isLoading: _isSaving,
                  onPressed: _handleSave,
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
