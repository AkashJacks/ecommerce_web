import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/order_model.dart';
import '../data/repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository repository;
  final _uuid = const Uuid();

  OrderProvider({required this.repository}) {
    fetchOrders();
  }

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _orders = await repository.getOrders();
    } catch (e) {
      _errorMessage = 'Failed to load orders: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<OrderModel?> placeOrder({
    required List<CartItemModel> items,
    required double subtotal,
    required double discount,
    required double deliveryFee,
    required double totalAmount,
    required ShippingAddress shippingAddress,
    required String paymentMethod,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final newOrder = OrderModel(
        id: 'ORD-${_uuid.v4().substring(0, 8).toUpperCase()}',
        orderDate: DateTime.now(),
        items: List.from(items),
        subtotal: subtotal,
        discount: discount,
        deliveryFee: deliveryFee,
        totalAmount: totalAmount,
        status: OrderStatus.pending,
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
      );

      final created = await repository.createOrder(newOrder);
      _orders = [created, ..._orders];
      notifyListeners();
      return created;
    } catch (e) {
      _errorMessage = 'Failed to place order: $e';
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStatus(String orderId, OrderStatus newStatus) async {
    try {
      final updated = await repository.updateOrderStatus(orderId, newStatus);
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        _orders[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update order status: $e';
      notifyListeners();
      return false;
    }
  }
}
