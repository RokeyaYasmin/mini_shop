import '../../core/network/api_client.dart';

class ProductApiService {
  ProductApiService(this._apiClient);

  final ApiClient _apiClient;

  static const String _listFields =
      'id,title,price,discountPercentage,rating,thumbnail,stock,brand,category';

  Future<Map<String, dynamic>> fetchProducts({
    required int limit,
    required int skip,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/products',
      queryParameters: <String, dynamic>{
        'limit': limit,
        'skip': skip,
        'select': _listFields,
      },
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/products/search',
      queryParameters: <String, dynamic>{
        'q': query,
        'limit': limit,
        'skip': skip,
        'select': _listFields,
      },
    );
    return response.data!;
  }

  Future<List<dynamic>> fetchCategories() async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      '/products/categories',
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> fetchProductsByCategory({
    required String slug,
    required int limit,
    required int skip,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/products/category/$slug',
      queryParameters: <String, dynamic>{
        'limit': limit,
        'skip': skip,
        'select': _listFields,
      },
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> fetchProductById(int id) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/products/$id',
    );
    return response.data!;
  }
}
