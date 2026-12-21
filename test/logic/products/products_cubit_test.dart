import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/core/errors/failure.dart';
import 'package:mini_shop/core/utils/result.dart';
import 'package:mini_shop/data/models/product.dart';
import 'package:mini_shop/data/models/product_page.dart';
import 'package:mini_shop/data/repositories/product_repository.dart';
import 'package:mini_shop/logic/products/products_cubit.dart';
import 'package:mini_shop/logic/products/products_state.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repository;

  const Product productA = Product(
    id: 1,
    title: 'Phone',
    description: '',
    category: 'smartphones',
    price: 10,
    discountPercentage: 0,
    rating: 4.5,
    stock: 5,
    thumbnail: '',
    images: [],
  );
  const Product productB = Product(
    id: 2,
    title: 'Case',
    description: '',
    category: 'accessories',
    price: 5,
    discountPercentage: 0,
    rating: 4,
    stock: 5,
    thumbnail: '',
    images: [],
  );

  setUp(() {
    repository = MockProductRepository();
  });

  blocTest<ProductsCubit, ProductsState>(
    'loadInitial emits loading then success with the fetched products',
    setUp: () {
      when(() => repository.fetchProducts(skip: 0, limit: 10)).thenAnswer(
        (_) async => const Success(
          ProductPage(
            products: [productA, productB],
            total: 2,
            skip: 0,
            limit: 10,
          ),
        ),
      );
    },
    build: () => ProductsCubit(repository),
    act: (ProductsCubit cubit) => cubit.loadInitial(),
    expect: () => [
      isA<ProductsState>().having(
        (ProductsState s) => s.status,
        'status',
        ProductsStatus.loading,
      ),
      isA<ProductsState>()
          .having(
            (ProductsState s) => s.status,
            'status',
            ProductsStatus.success,
          )
          .having((ProductsState s) => s.products.length, 'products', 2),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'loadInitial emits failure status when the repository call fails',
    setUp: () {
      when(
        () => repository.fetchProducts(skip: 0, limit: 10),
      ).thenAnswer((_) async => const Error(NetworkFailure()));
    },
    build: () => ProductsCubit(repository),
    act: (ProductsCubit cubit) => cubit.loadInitial(),
    expect: () => [
      isA<ProductsState>().having(
        (ProductsState s) => s.status,
        'status',
        ProductsStatus.loading,
      ),
      isA<ProductsState>().having(
        (ProductsState s) => s.status,
        'status',
        ProductsStatus.failure,
      ),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'loadMore appends products to the existing list',
    setUp: () {
      when(() => repository.fetchProducts(skip: 0, limit: 10)).thenAnswer(
        (_) async => const Success(
          ProductPage(products: [productA], total: 2, skip: 0, limit: 10),
        ),
      );
      when(() => repository.fetchProducts(skip: 1, limit: 10)).thenAnswer(
        (_) async => const Success(
          ProductPage(products: [productB], total: 2, skip: 1, limit: 10),
        ),
      );
    },
    build: () => ProductsCubit(repository),
    act: (ProductsCubit cubit) async {
      await cubit.loadInitial();
      await cubit.loadMore();
    },
    expect: () => [
      isA<ProductsState>().having(
        (ProductsState s) => s.status,
        'status',
        ProductsStatus.loading,
      ),
      isA<ProductsState>().having(
        (ProductsState s) => s.products.length,
        'products',
        1,
      ),
      isA<ProductsState>().having(
        (ProductsState s) => s.isLoadingMore,
        'isLoadingMore',
        true,
      ),
      isA<ProductsState>().having(
        (ProductsState s) => s.products.length,
        'products',
        2,
      ),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'loadMore does not call the repository again when hasMore is false',
    setUp: () {
      when(() => repository.fetchProducts(skip: 0, limit: 10)).thenAnswer(
        (_) async => const Success(
          ProductPage(products: [productA], total: 1, skip: 0, limit: 10),
        ),
      );
    },
    build: () => ProductsCubit(repository),
    act: (ProductsCubit cubit) async {
      await cubit.loadInitial();
      await cubit.loadMore();
    },
    expect: () => [
      isA<ProductsState>().having(
        (ProductsState s) => s.status,
        'status',
        ProductsStatus.loading,
      ),
      isA<ProductsState>().having(
        (ProductsState s) => s.products.length,
        'products',
        1,
      ),
    ],
    verify: (_) {
      verify(() => repository.fetchProducts(skip: 0, limit: 10)).called(1);
      verifyNever(() => repository.fetchProducts(skip: 1, limit: 10));
    },
  );
}
