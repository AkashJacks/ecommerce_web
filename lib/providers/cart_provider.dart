import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/product_model.dart';
import '../data/services/local_storage_service.dart';

class CartProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final _uuid = const Uuid();

  CartProvider({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService.instance {
    loadCart();
  }

  List<CartItemModel> _items = [];
  List<CartItemModel> get items => _items;

  String? _appliedPromoCode;
  String? get appliedPromoCode => _appliedPromoCode;

  double _promoDiscountPercent = 0.0;
  double get promoDiscountPercent => _promoDiscountPercent;

  int get totalItemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  double get discountAmount => subtotal * _promoDiscountPercent;

  double get deliveryFee {
    if (items.isEmpty || subtotal >= AppConstants.freeDeliveryThreshold) {
      return 0.0;
    }
    return AppConstants.standardDeliveryFee;
  }

  double get estimatedTax => (subtotal - discountAmount) * AppConstants.defaultTaxRate;

  double get grandTotal {
    if (items.isEmpty) return 0.0;
    final discountedSubtotal = subtotal - discountAmount;
    return (discountedSubtotal + deliveryFee + estimatedTax).clamp(0.0, double.infinity);
  }

  Future<void> loadCart() async {
    final rawList = await _storage.getJsonList(AppConstants.keyCartItems);
    if (rawList != null) {
      _items = rawList.map((e) => CartItemModel.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveCart() async {
    await _storage.setJsonList(
      AppConstants.keyCartItems,
      _items.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> addToCart(
    ProductModel product, {
    int quantity = 1,
    String? selectedSize,
    String? selectedColor,
  }) async {
    final existingIndex = _items.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.selectedSize == selectedSize &&
          item.selectedColor == selectedColor,
    );

    if (existingIndex >= 0) {
      final currentItem = _items[existingIndex];
      _items[existingIndex] = currentItem.copyWith(
        quantity: currentItem.quantity + quantity,
      );
    } else {
      _items.add(
        CartItemModel(
          id: _uuid.v4(),
          product: product,
          quantity: quantity,
          selectedSize: selectedSize,
          selectedColor: selectedColor,
        ),
      );
    }
    await _saveCart();
    notifyListeners();
  }

  Future<void> updateQuantity(String cartItemId, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeItem(cartItemId);
      return;
    }

    final index = _items.indexWhere((item) => item.id == cartItemId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: newQuantity);
      await _saveCart();
      notifyListeners();
    }
  }

  Future<void> removeItem(String cartItemId) async {
    _items.removeWhere((item) => item.id == cartItemId);
    await _saveCart();
    notifyListeners();
  }

  bool applyPromoCode(String code) {
    final cleanCode = code.trim().toUpperCase();
    if (AppConstants.validPromoCodes.containsKey(cleanCode)) {
      _appliedPromoCode = cleanCode;
      _promoDiscountPercent = AppConstants.validPromoCodes[cleanCode]!;
      notifyListeners();
      return true;
    }
    return false;
  }

  void removePromoCode() {
    _appliedPromoCode = null;
    _promoDiscountPercent = 0.0;
    notifyListeners();
  }

  Future<void> clearCart() async {
    _items.clear();
    _appliedPromoCode = null;
    _promoDiscountPercent = 0.0;
    await _storage.remove(AppConstants.keyCartItems);
    notifyListeners();
  }
}
