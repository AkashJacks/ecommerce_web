class ApiConstants {
  ApiConstants._();

  // Default XAMPP URL on local machine
  // For Flutter Web: http://localhost/gocart_api/ecommerce_api.php
  // For Android Emulator: http://10.0.2.2/gocart_api/ecommerce_api.php
  // For Physical Device / LAN: http://<YOUR_PC_IP>/gocart_api/ecommerce_api.php
  static const String defaultXamppUrl = 'http://localhost/gocart_api/ecommerce_api.php';
  static const String androidEmulatorXamppUrl = 'http://10.0.2.2/gocart_api/ecommerce_api.php';

  static const String keyApiBaseUrl = 'gocart_api_base_url_v1';
  static const String keyUseRemoteApi = 'gocart_use_remote_api_v1';

  // $task Action Strings
  static const String taskPing = 'ping';
  static const String taskGetProducts = 'get_products';
  static const String taskGetProductById = 'get_product_by_id';
  static const String taskAddProduct = 'add_product';
  static const String taskUpdateProduct = 'update_product';
  static const String taskDeleteProduct = 'delete_product';
  static const String taskGetCategories = 'get_categories';
  static const String taskCreateOrder = 'create_order';
  static const String taskGetOrders = 'get_orders';
  static const String taskUpdateOrderStatus = 'update_order_status';
  static const String taskResetCatalog = 'reset_catalog';
}
