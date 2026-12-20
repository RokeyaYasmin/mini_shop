import 'package:equatable/equatable.dart';

import 'product.dart';

class ProductPage extends Equatable {
  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductPage.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawProducts =
        json['products'] as List<dynamic>? ?? const <dynamic>[];
    return ProductPage(
      products: rawProducts
          .map((dynamic e) => Product.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: _asInt(json['total']),
      skip: _asInt(json['skip']),
      limit: _asInt(json['limit']),
    );
  }

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => skip + products.length < total;

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    return 0;
  }

  @override
  List<Object?> get props => [products, total, skip, limit];
}
