import 'package:flutter/foundation.dart';
import '../data/models/product_model.dart';
import '../data/repositories/product_repository.dart';

enum ProductSortOption {
  featured('Featured'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  highestRated('Highest Rated'),
  newest('Newest Arrivals');

  final String label;
  const ProductSortOption(this.label);
}

class ProductProvider extends ChangeNotifier {
  final ProductRepository repository;

  ProductProvider({required this.repository}) {
    fetchProducts();
  }

  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  ProductSortOption _sortOption = ProductSortOption.featured;
  ProductSortOption get sortOption => _sortOption;

  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _products = await repository.getProducts();
    } catch (e) {
      _errorMessage = 'Failed to load products: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(ProductSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = 'All';
    _searchQuery = '';
    _sortOption = ProductSortOption.featured;
    notifyListeners();
  }

  List<ProductModel> get filteredProducts {
    var result = List<ProductModel>.from(_products);

    // Filter by Category
    if (_selectedCategory != 'All') {
      result = result
          .where((p) => p.category.toLowerCase() == _selectedCategory.toLowerCase())
          .toList();
    }

    // Filter by Search Query
    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.toLowerCase().trim();
      result = result.where((p) {
        final matchesTitle = p.title.toLowerCase().contains(query);
        final matchesDescription = p.description.toLowerCase().contains(query);
        final matchesCategory = p.category.toLowerCase().contains(query);
        final matchesTags = p.tags.any((t) => t.toLowerCase().contains(query));
        return matchesTitle || matchesDescription || matchesCategory || matchesTags;
      }).toList();
    }

    // Sort
    switch (_sortOption) {
      case ProductSortOption.featured:
        result.sort((a, b) {
          if (a.isFeatured && !b.isFeatured) return -1;
          if (!a.isFeatured && b.isFeatured) return 1;
          return b.rating.compareTo(a.rating);
        });
        break;
      case ProductSortOption.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.highestRated:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case ProductSortOption.newest:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return result;
  }

  List<ProductModel> get featuredProducts =>
      _products.where((p) => p.isFeatured).toList();

  List<ProductModel> get popularProducts =>
      _products.where((p) => p.isPopular).toList();

  List<String> get availableCategories {
    final set = <String>{'All'};
    for (final p in _products) {
      if (p.category.isNotEmpty) {
        set.add(p.category);
      }
    }
    return set.toList();
  }

  // Admin CRUD Methods
  Future<bool> addProduct(ProductModel product) async {
    try {
      final created = await repository.addProduct(product);
      _products = [created, ..._products];
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add product: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      final updated = await repository.updateProduct(product);
      final index = _products.indexWhere((p) => p.id == updated.id);
      if (index >= 0) {
        _products[index] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update product: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      final success = await repository.deleteProduct(id);
      if (success) {
        _products.removeWhere((p) => p.id == id);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _errorMessage = 'Failed to delete product: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> resetDefaultCatalog() async {
    _isLoading = true;
    notifyListeners();
    await repository.resetToDefaultProducts();
    await fetchProducts();
  }
}
