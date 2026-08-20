import '../models/order_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';

abstract class OrderRepository {
  Future<List<OrderModel>> getOrders();
  Future<OrderModel?> getOrderById(String id);
  Future<OrderModel> createOrder(OrderModel order);
  Future<OrderModel> updateOrderStatus(String orderId, OrderStatus newStatus);
  Future<void> clearOrders();
}

class LocalOrderRepository implements OrderRepository {
  final LocalStorageService _storage;

  LocalOrderRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService.instance;

  @override
  Future<List<OrderModel>> getOrders() async {
    final rawList = await _storage.getJsonList(AppConstants.keyOrders);
    if (rawList == null) return [];
    return rawList.map((e) => OrderModel.fromJson(e)).toList();
  }

  @override
  Future<OrderModel?> getOrderById(String id) async {
    final orders = await getOrders();
    try {
      return orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    final orders = await getOrders();
    final updated = [order, ...orders];
    await _storage.setJsonList(
      AppConstants.keyOrders,
      updated.map((e) => e.toJson()).toList(),
    );
    return order;
  }

  @override
  Future<OrderModel> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final orders = await getOrders();
    final index = orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      final updatedOrder = orders[index].copyWith(status: newStatus);
      orders[index] = updatedOrder;
      await _storage.setJsonList(
        AppConstants.keyOrders,
        orders.map((e) => e.toJson()).toList(),
      );
      return updatedOrder;
    }
    throw Exception('Order $orderId not found');
  }

  @override
  Future<void> clearOrders() async {
    await _storage.remove(AppConstants.keyOrders);
  }
}

class ApiOrderRepository implements OrderRepository {
  final ApiService _api;

  ApiOrderRepository({ApiService? api}) : _api = api ?? ApiService.instance;

  @override
  Future<List<OrderModel>> getOrders() async {
    final result = await _api.executeTask(ApiConstants.taskGetOrders);
    if (result.isSuccess && result.data is List) {
      final list = result.data as List;
      return list.map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    }
    throw Exception(result.message);
  }

  @override
  Future<OrderModel?> getOrderById(String id) async {
    final result = await _api.executeTask(
      'get_order_by_id',
      queryParams: {'id': id},
    );
    if (result.isSuccess && result.data is Map) {
      return OrderModel.fromJson(Map<String, dynamic>.from(result.data as Map));
    }
    return null;
  }

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    final result = await _api.executeTask(
      ApiConstants.taskCreateOrder,
      payload: order.toJson(),
    );
    if (result.isSuccess && result.data is Map) {
      return OrderModel.fromJson(Map<String, dynamic>.from(result.data as Map));
    }
    throw Exception(result.message);
  }

  @override
  Future<OrderModel> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final result = await _api.executeTask(
      ApiConstants.taskUpdateOrderStatus,
      payload: {'order_id': orderId, 'status': newStatus.label},
    );
    if (result.isSuccess && result.data is Map) {
      return OrderModel.fromJson(Map<String, dynamic>.from(result.data as Map));
    }
    throw Exception(result.message);
  }

  @override
  Future<void> clearOrders() async {
    // No-op for remote API safety
  }
}

class HybridOrderRepository implements OrderRepository {
  final LocalOrderRepository _localRepo;
  final ApiOrderRepository _apiRepo;
  final ApiService _api;

  HybridOrderRepository({
    LocalOrderRepository? localRepo,
    ApiOrderRepository? apiRepo,
    ApiService? api,
  })  : _localRepo = localRepo ?? LocalOrderRepository(),
        _apiRepo = apiRepo ?? ApiOrderRepository(),
        _api = api ?? ApiService.instance;

  @override
  Future<List<OrderModel>> getOrders() async {
    if (_api.useRemoteApi) {
      try {
        final orders = await _apiRepo.getOrders();
        return orders;
      } catch (_) {}
    }
    return _localRepo.getOrders();
  }

  @override
  Future<OrderModel?> getOrderById(String id) async {
    if (_api.useRemoteApi) {
      try {
        final o = await _apiRepo.getOrderById(id);
        if (o != null) return o;
      } catch (_) {}
    }
    return _localRepo.getOrderById(id);
  }

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    if (_api.useRemoteApi) {
      try {
        final created = await _apiRepo.createOrder(order);
        await _localRepo.createOrder(created);
        return created;
      } catch (_) {}
    }
    return _localRepo.createOrder(order);
  }

  @override
  Future<OrderModel> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    if (_api.useRemoteApi) {
      try {
        final updated = await _apiRepo.updateOrderStatus(orderId, newStatus);
        await _localRepo.updateOrderStatus(orderId, newStatus);
        return updated;
      } catch (_) {}
    }
    return _localRepo.updateOrderStatus(orderId, newStatus);
  }

  @override
  Future<void> clearOrders() async {
    await _localRepo.clearOrders();
  }
}
