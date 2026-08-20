import 'package:flutter/foundation.dart';
import '../data/models/order_model.dart';
import '../data/models/product_model.dart';

class AdminProvider extends ChangeNotifier {
  // Metric calculations
  int getTotalProducts(List<ProductModel> products) => products.length;

  int getLowStockCount(List<ProductModel> products, {int threshold = 15}) {
    return products.where((p) => p.stockCount <= threshold).length;
  }

  int getActiveOrdersCount(List<OrderModel> orders) {
    return orders.where((o) =>
        o.status == OrderStatus.pending ||
        o.status == OrderStatus.processing ||
        o.status == OrderStatus.shipped).length;
  }

  double getTotalRevenue(List<OrderModel> orders) {
    return orders
        .where((o) => o.status != OrderStatus.cancelled)
        .fold(0.0, (sum, o) => sum + o.totalAmount);
  }
}
