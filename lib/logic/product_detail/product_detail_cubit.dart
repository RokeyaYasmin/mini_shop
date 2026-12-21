import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/result.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import 'product_detail_state.dart';

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit(this._repository) : super(const ProductDetailState());

  final ProductRepository _repository;
  int _lastId = 0;

  Future<void> load(int id) async {
    _lastId = id;
    emit(const ProductDetailState(status: ProductDetailStatus.loading));
    final Result<Product> result = await _repository.fetchProductById(id);
    if (isClosed) return;
    if (result is Success<Product>) {
      emit(
        ProductDetailState(
          status: ProductDetailStatus.success,
          product: result.data,
        ),
      );
    } else if (result is Error<Product>) {
      emit(
        ProductDetailState(
          status: ProductDetailStatus.failure,
          failure: result.failure,
        ),
      );
    }
  }

  Future<void> retry() => load(_lastId);
}
