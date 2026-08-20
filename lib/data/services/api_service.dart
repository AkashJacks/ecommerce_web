import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import 'local_storage_service.dart';

class ApiResult<T> {
  final bool isSuccess;
  final T? data;
  final String message;

  const ApiResult.success(this.data, {this.message = 'Success'}) : isSuccess = true;
  const ApiResult.failure(this.message)
      : isSuccess = false,
        data = null;
}

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  String _currentBaseUrl = ApiConstants.defaultXamppUrl;
  bool _useRemoteApi = false;

  String get baseUrl => _currentBaseUrl;
  bool get useRemoteApi => _useRemoteApi;

  Future<void> init() async {
    final storage = LocalStorageService.instance;
    final savedUrl = await storage.getString(ApiConstants.keyApiBaseUrl);
    if (savedUrl != null && savedUrl.isNotEmpty) {
      _currentBaseUrl = savedUrl;
    }
    final savedUseRemote = await storage.getBool(ApiConstants.keyUseRemoteApi);
    if (savedUseRemote != null) {
      _useRemoteApi = savedUseRemote;
    }
  }

  Future<void> setBaseUrl(String url) async {
    _currentBaseUrl = url.trim();
    final storage = LocalStorageService.instance;
    await storage.setString(ApiConstants.keyApiBaseUrl, _currentBaseUrl);
  }

  Future<void> setUseRemoteApi(bool enable) async {
    _useRemoteApi = enable;
    final storage = LocalStorageService.instance;
    await storage.setBool(ApiConstants.keyUseRemoteApi, enable);
  }

  /// Tests connection to the XAMPP ecommerce_api.php using task=ping
  Future<ApiResult<Map<String, dynamic>>> testConnection([String? testUrl]) async {
    final targetUrl = testUrl ?? _currentBaseUrl;
    try {
      final uri = Uri.parse('$targetUrl?task=${ApiConstants.taskPing}');
      final response = await http.get(uri).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['status'] == 'success') {
          return ApiResult.success(
            decoded['data'] is Map ? Map<String, dynamic>.from(decoded['data'] as Map) : {},
            message: decoded['message'] ?? 'Connected successfully!',
          );
        }
      }
      return ApiResult.failure('Server returned code: ${response.statusCode}');
    } catch (e) {
      return ApiResult.failure('Cannot connect to XAMPP: $e\nMake sure Apache & MySQL are running.');
    }
  }

  /// Executes an API task request with payload
  Future<ApiResult<dynamic>> executeTask(
    String task, {
    Map<String, dynamic>? payload,
    Map<String, String>? queryParams,
  }) async {
    try {
      final query = Map<String, String>.from(queryParams ?? {});
      query['task'] = task;

      final uri = Uri.parse(_currentBaseUrl).replace(queryParameters: query);

      final bodyData = payload != null ? jsonEncode(payload) : null;
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: bodyData,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          if (decoded['status'] == 'success') {
            return ApiResult.success(decoded['data'], message: decoded['message'] ?? 'Success');
          } else {
            return ApiResult.failure(decoded['message'] ?? 'Unknown API Error');
          }
        }
        return ApiResult.success(decoded);
      }
      return ApiResult.failure('HTTP Error ${response.statusCode}: ${response.body}');
    } catch (e) {
      return ApiResult.failure('Failed to communicate with XAMPP API ($task): $e');
    }
  }
}
