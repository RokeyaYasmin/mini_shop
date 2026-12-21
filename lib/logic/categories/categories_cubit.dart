import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/result.dart';
import '../../data/models/category.dart';
import '../../data/repositories/product_repository.dart';
import 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository) : super(const CategoriesState());

  final ProductRepository _repository;

  Future<void> load() async {
    emit(const CategoriesState(status: CategoriesStatus.loading));
    final Result<List<Category>> result = await _repository.fetchCategories();
    if (isClosed) return;
    if (result is Success<List<Category>>) {
      emit(
        CategoriesState(
          status: CategoriesStatus.success,
          categories: result.data,
        ),
      );
    } else if (result is Error<List<Category>>) {
      emit(
        CategoriesState(
          status: CategoriesStatus.failure,
          failure: result.failure,
        ),
      );
    }
  }

  Future<void> retry() => load();
}
