import '../../core/errors/error_mapper.dart';
import '../../core/utils/result.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/product_page.dart';
import '../services/product_api_service.dart';

class ProductRepository {
  ProductRepository(this._service);

  final ProductApiService _service;

  Future<Result<ProductPage>> fetchProducts({
    required int skip,
    required int limit,
  }) async {
    try {
      final Map<String, dynamic> json = await _service.fetchProducts(
        limit: limit,
        skip: skip,
      );
      return Success(ProductPage.fromJson(json));
    } catch (error) {
      return Error(mapErrorToFailure(error));
    }
  }

  Future<Result<ProductPage>> searchProducts({
    required String query,
    required int skip,
    required int limit,
  }) async {
    try {
      final Map<String, dynamic> json = await _service.searchProducts(
        query: query,
        limit: limit,
        skip: skip,
      );
      return Success(ProductPage.fromJson(json));
    } catch (error) {
      return Error(mapErrorToFailure(error));
    }
  }

  Future<Result<ProductPage>> fetchProductsByCategory({
    required String slug,
    required int skip,
    required int limit,
  }) async {
    try {
      final Map<String, dynamic> json = await _service.fetchProductsByCategory(
        slug: slug,
        limit: limit,
        skip: skip,
      );
      return Success(ProductPage.fromJson(json));
    } catch (error) {
      return Error(mapErrorToFailure(error));
    }
  }

  Future<Result<List<Category>>> fetchCategories() async {
    try {
      final List<dynamic> json = await _service.fetchCategories();
      return Success(json.map((dynamic e) => Category.fromJson(e)).toList());
    } catch (error) {
      return Error(mapErrorToFailure(error));
    }
  }

  Future<Result<Product>> fetchProductById(int id) async {
    try {
      final Map<String, dynamic> json = await _service.fetchProductById(id);
      return Success(Product.fromJson(json));
    } catch (error) {
      return Error(mapErrorToFailure(error));
    }
  }
}
