import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../data/models/product.dart';

enum ProductsStatus { initial, loading, success, failure }

class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const <Product>[],
    this.hasMore = true,
    this.isLoadingMore = false,
    this.query = '',
    this.selectedCategory,
    this.failure,
    this.loadMoreFailed = false,
  });

  final ProductsStatus status;
  final List<Product> products;
  final bool hasMore;
  final bool isLoadingMore;
  final String query;
  final String? selectedCategory;
  final Failure? failure;
  final bool loadMoreFailed;

  @override
  List<Object?> get props => [
    status,
    products,
    hasMore,
    isLoadingMore,
    query,
    selectedCategory,
    failure,
    loadMoreFailed,
  ];
}
