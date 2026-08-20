import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../data/models/product_model.dart';
import '../data/services/local_storage_service.dart';

class WishlistProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  WishlistProvider({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService.instance {
    loadWishlist();
  }

  List<ProductModel> _items = [];
  List<ProductModel> get items => _items;

  int get itemCount => _items.length;

  bool isFavorite(String productId) {
    return _items.any((p) => p.id == productId);
  }

  Future<void> loadWishlist() async {
    final rawList = await _storage.getJsonList(AppConstants.keyWishlist);
    if (rawList != null) {
      _items = rawList.map((e) => ProductModel.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveWishlist() async {
    await _storage.setJsonList(
      AppConstants.keyWishlist,
      _items.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final index = _items.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _items.removeAt(index);
    } else {
      _items.add(product);
    }
    await _saveWishlist();
    notifyListeners();
  }

  Future<void> removeFromWishlist(String productId) async {
    _items.removeWhere((p) => p.id == productId);
    await _saveWishlist();
    notifyListeners();
  }

  Future<void> clearWishlist() async {
    _items.clear();
    await _storage.remove(AppConstants.keyWishlist);
    notifyListeners();
  }
}
