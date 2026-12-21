import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/api_constants.dart';
import '../../core/utils/result.dart';
import '../../data/models/product_page.dart';
import '../../data/repositories/product_repository.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._repository) : super(const ProductsState());

  final ProductRepository _repository;
  int _requestId = 0;

  Future<void> loadInitial() => _loadFirstPage();

  Future<void> retry() async {
    if (state.status == ProductsStatus.failure) {
      await _loadFirstPage();
    } else if (state.loadMoreFailed) {
      await loadMore();
    }
  }

  Future<void> refresh() async {
    final int requestId = ++_requestId;
    final Result<ProductPage> result = await _fetchPage(0);
    if (isClosed) return;
    if (requestId != _requestId) return;
    if (result is Success<ProductPage>) {
      emit(
        ProductsState(
          status: ProductsStatus.success,
          products: result.data.products,
          hasMore: result.data.hasMore,
          query: state.query,
          selectedCategory: state.selectedCategory,
        ),
      );
    } else if (result is Error<ProductPage>) {
      if (state.products.isEmpty) {
        emit(
          ProductsState(
            status: ProductsStatus.failure,
            products: state.products,
            hasMore: state.hasMore,
            query: state.query,
            selectedCategory: state.selectedCategory,
            failure: result.failure,
          ),
        );
      } else {
        emit(
          ProductsState(
            status: state.status,
            products: state.products,
            hasMore: state.hasMore,
            isLoadingMore: false,
            query: state.query,
            selectedCategory: state.selectedCategory,
            failure: result.failure,
            loadMoreFailed: true,
          ),
        );
      }
    }
  }

  Future<void> search(String query) {
    emit(
      ProductsState(
        status: state.status,
        products: state.products,
        hasMore: state.hasMore,
        isLoadingMore: state.isLoadingMore,
        query: query,
        selectedCategory: null,
        failure: state.failure,
        loadMoreFailed: state.loadMoreFailed,
      ),
    );
    return _loadFirstPage();
  }

  Future<void> selectCategory(String? slug) {
    emit(
      ProductsState(
        status: state.status,
        products: state.products,
        hasMore: state.hasMore,
        isLoadingMore: state.isLoadingMore,
        query: '',
        selectedCategory: slug,
        failure: state.failure,
        loadMoreFailed: state.loadMoreFailed,
      ),
    );
    return _loadFirstPage();
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore ||
        !state.hasMore ||
        state.status != ProductsStatus.success) {
      return;
    }

    final int requestId = ++_requestId;
    emit(
      ProductsState(
        status: state.status,
        products: state.products,
        hasMore: state.hasMore,
        isLoadingMore: true,
        query: state.query,
        selectedCategory: state.selectedCategory,
        failure: state.failure,
      ),
    );

    final Result<ProductPage> result = await _fetchPage(state.products.length);
    if (isClosed) return;
    if (requestId != _requestId) return;

    if (result is Success<ProductPage>) {
      emit(
        ProductsState(
          status: ProductsStatus.success,
          products: [...state.products, ...result.data.products],
          hasMore: result.data.hasMore,
          query: state.query,
          selectedCategory: state.selectedCategory,
        ),
      );
    } else if (result is Error<ProductPage>) {
      emit(
        ProductsState(
          status: state.status,
          products: state.products,
          hasMore: state.hasMore,
          query: state.query,
          selectedCategory: state.selectedCategory,
          failure: result.failure,
          loadMoreFailed: true,
        ),
      );
    }
  }

  Future<void> _loadFirstPage() async {
    final int requestId = ++_requestId;
    emit(
      ProductsState(
        status: ProductsStatus.loading,
        products: state.products,
        hasMore: state.hasMore,
        query: state.query,
        selectedCategory: state.selectedCategory,
      ),
    );

    final Result<ProductPage> result = await _fetchPage(0);
    if (isClosed) return;
    if (requestId != _requestId) return;

    if (result is Success<ProductPage>) {
      emit(
        ProductsState(
          status: ProductsStatus.success,
          products: result.data.products,
          hasMore: result.data.hasMore,
          query: state.query,
          selectedCategory: state.selectedCategory,
        ),
      );
    } else if (result is Error<ProductPage>) {
      emit(
        ProductsState(
          status: ProductsStatus.failure,
          products: state.products,
          hasMore: state.hasMore,
          query: state.query,
          selectedCategory: state.selectedCategory,
          failure: result.failure,
        ),
      );
    }
  }

  Future<Result<ProductPage>> _fetchPage(int skip) {
    final String query = state.query.trim();
    if (query.isNotEmpty) {
      return _repository.searchProducts(
        query: query,
        skip: skip,
        limit: ApiConstants.pageSize,
      );
    }
    final String? category = state.selectedCategory;
    if (category != null) {
      return _repository.fetchProductsByCategory(
        slug: category,
        skip: skip,
        limit: ApiConstants.pageSize,
      );
    }
    return _repository.fetchProducts(skip: skip, limit: ApiConstants.pageSize);
  }
}
