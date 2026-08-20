import '../dummy/sample_products.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel?> getProductById(String id);
  Future<ProductModel> addProduct(ProductModel product);
  Future<ProductModel> updateProduct(ProductModel product);
  Future<bool> deleteProduct(String id);
  Future<void> resetToDefaultProducts();
}

class LocalProductRepository implements ProductRepository {
  final LocalStorageService _storage;

  LocalProductRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService.instance;

  @override
  Future<List<ProductModel>> getProducts() async {
    final rawList = await _storage.getJsonList(AppConstants.keyProducts);
    if (rawList == null || rawList.isEmpty) {
      final defaultList = SampleProducts.defaultProducts;
      await _storage.setJsonList(
        AppConstants.keyProducts,
        defaultList.map((e) => e.toJson()).toList(),
      );
      return defaultList;
    }
    return rawList.map((e) => ProductModel.fromJson(e)).toList();
  }

  @override
  Future<ProductModel?> getProductById(String id) async {
    final products = await getProducts();
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ProductModel> addProduct(ProductModel product) async {
    final products = await getProducts();
    final updatedList = [product, ...products];
    await _storage.setJsonList(
      AppConstants.keyProducts,
      updatedList.map((e) => e.toJson()).toList(),
    );
    return product;
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    final products = await getProducts();
    final index = products.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      products[index] = product;
    } else {
      products.insert(0, product);
    }
    await _storage.setJsonList(
      AppConstants.keyProducts,
      products.map((e) => e.toJson()).toList(),
    );
    return product;
  }

  @override
  Future<bool> deleteProduct(String id) async {
    final products = await getProducts();
    final initialLength = products.length;
    products.removeWhere((p) => p.id == id);
    if (products.length != initialLength) {
      await _storage.setJsonList(
        AppConstants.keyProducts,
        products.map((e) => e.toJson()).toList(),
      );
      return true;
    }
    return false;
  }

  @override
  Future<void> resetToDefaultProducts() async {
    final defaultList = SampleProducts.defaultProducts;
    await _storage.setJsonList(
      AppConstants.keyProducts,
      defaultList.map((e) => e.toJson()).toList(),
    );
  }
}

class ApiProductRepository implements ProductRepository {
  final ApiService _api;

  ApiProductRepository({ApiService? api}) : _api = api ?? ApiService.instance;

  @override
  Future<List<ProductModel>> getProducts() async {
    final result = await _api.executeTask(ApiConstants.taskGetProducts);
    if (result.isSuccess && result.data is List) {
      final list = result.data as List;
      return list.map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    }
    throw Exception(result.message);
  }

  @override
  Future<ProductModel?> getProductById(String id) async {
    final result = await _api.executeTask(
      ApiConstants.taskGetProductById,
      queryParams: {'id': id},
    );
    if (result.isSuccess && result.data is Map) {
      return ProductModel.fromJson(Map<String, dynamic>.from(result.data as Map));
    }
    return null;
  }

  @override
  Future<ProductModel> addProduct(ProductModel product) async {
    final result = await _api.executeTask(
      ApiConstants.taskAddProduct,
      payload: product.toJson(),
    );
    if (result.isSuccess && result.data is Map) {
      return ProductModel.fromJson(Map<String, dynamic>.from(result.data as Map));
    }
    throw Exception(result.message);
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    final result = await _api.executeTask(
      ApiConstants.taskUpdateProduct,
      payload: product.toJson(),
    );
    if (result.isSuccess && result.data is Map) {
      return ProductModel.fromJson(Map<String, dynamic>.from(result.data as Map));
    }
    throw Exception(result.message);
  }

  @override
  Future<bool> deleteProduct(String id) async {
    final result = await _api.executeTask(
      ApiConstants.taskDeleteProduct,
      queryParams: {'id': id},
    );
    return result.isSuccess;
  }

  @override
  Future<void> resetToDefaultProducts() async {
    final result = await _api.executeTask(ApiConstants.taskResetCatalog);
    if (!result.isSuccess) {
      throw Exception(result.message);
    }
  }
}

class HybridProductRepository implements ProductRepository {
  final LocalProductRepository _localRepo;
  final ApiProductRepository _apiRepo;
  final ApiService _api;

  HybridProductRepository({
    LocalProductRepository? localRepo,
    ApiProductRepository? apiRepo,
    ApiService? api,
  })  : _localRepo = localRepo ?? LocalProductRepository(),
        _apiRepo = apiRepo ?? ApiProductRepository(),
        _api = api ?? ApiService.instance;

  @override
  Future<List<ProductModel>> getProducts() async {
    if (_api.useRemoteApi) {
      try {
        final products = await _apiRepo.getProducts();
        if (products.isNotEmpty) return products;
      } catch (_) {
        // Fallback to local
      }
    }
    return _localRepo.getProducts();
  }

  @override
  Future<ProductModel?> getProductById(String id) async {
    if (_api.useRemoteApi) {
      try {
        final p = await _apiRepo.getProductById(id);
        if (p != null) return p;
      } catch (_) {}
    }
    return _localRepo.getProductById(id);
  }

  @override
  Future<ProductModel> addProduct(ProductModel product) async {
    if (_api.useRemoteApi) {
      try {
        final saved = await _apiRepo.addProduct(product);
        await _localRepo.addProduct(saved);
        return saved;
      } catch (_) {}
    }
    return _localRepo.addProduct(product);
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    if (_api.useRemoteApi) {
      try {
        final updated = await _apiRepo.updateProduct(product);
        await _localRepo.updateProduct(updated);
        return updated;
      } catch (_) {}
    }
    return _localRepo.updateProduct(product);
  }

  @override
  Future<bool> deleteProduct(String id) async {
    if (_api.useRemoteApi) {
      try {
        await _apiRepo.deleteProduct(id);
      } catch (_) {}
    }
    return _localRepo.deleteProduct(id);
  }

  @override
  Future<void> resetToDefaultProducts() async {
    if (_api.useRemoteApi) {
      try {
        await _apiRepo.resetToDefaultProducts();
      } catch (_) {}
    }
    await _localRepo.resetToDefaultProducts();
  }
}
