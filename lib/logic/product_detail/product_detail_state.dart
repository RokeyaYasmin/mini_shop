import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../data/models/product.dart';

enum ProductDetailStatus { initial, loading, success, failure }

class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.failure,
  });

  final ProductDetailStatus status;
  final Product? product;
  final Failure? failure;

  @override
  List<Object?> get props => [status, product, failure];
}
