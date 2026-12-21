import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/data/models/cart_item.dart';
import 'package:mini_shop/data/models/product.dart';
import 'package:mini_shop/data/repositories/cart_repository.dart';
import 'package:mini_shop/logic/cart/cart_cubit.dart';
import 'package:mini_shop/logic/cart/cart_state.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late MockCartRepository repository;

  const Product product = Product(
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

  setUpAll(() {
    registerFallbackValue(const <CartItem>[]);
  });

  setUp(() {
    repository = MockCartRepository();
    when(() => repository.loadCart()).thenReturn(<CartItem>[]);
    when(() => repository.saveCart(any())).thenAnswer((_) async {});
  });

  blocTest<CartCubit, CartState>(
    'adds quantity when the same product is added twice',
    build: () => CartCubit(repository),
    act: (CartCubit cubit) {
      cubit.add(product);
      cubit.add(product);
    },
    expect: () => [
      isA<CartState>().having(
        (CartState s) => s.items.single.quantity,
        'quantity',
        1,
      ),
      isA<CartState>().having(
        (CartState s) => s.items.single.quantity,
        'quantity',
        2,
      ),
    ],
  );

  blocTest<CartCubit, CartState>(
    'decrementing to zero removes the item',
    build: () => CartCubit(repository),
    seed: () => const CartState(
      items: [
        CartItem(
          productId: 1,
          title: 'Phone',
          thumbnail: '',
          unitPriceInCents: 1000,
          quantity: 1,
        ),
      ],
    ),
    act: (CartCubit cubit) => cubit.decrement(1),
    expect: () => [
      isA<CartState>().having((CartState s) => s.items, 'items', isEmpty),
    ],
  );

  blocTest<CartCubit, CartState>(
    'clear empties the cart',
    build: () => CartCubit(repository),
    seed: () => const CartState(
      items: [
        CartItem(
          productId: 1,
          title: 'Phone',
          thumbnail: '',
          unitPriceInCents: 1000,
          quantity: 2,
        ),
      ],
    ),
    act: (CartCubit cubit) => cubit.clear(),
    expect: () => [
      isA<CartState>().having((CartState s) => s.items, 'items', isEmpty),
    ],
  );

  test('adding a product saves the cart to storage', () {
    final CartCubit cubit = CartCubit(repository);

    cubit.add(product);

    verify(() => repository.saveCart(any())).called(1);
  });

  blocTest<CartCubit, CartState>(
    'setQuantity adds a new item with the given quantity',
    build: () => CartCubit(repository),
    act: (CartCubit cubit) => cubit.setQuantity(product, 3),
    expect: () => [
      isA<CartState>().having(
        (CartState s) => s.items.single.quantity,
        'quantity',
        3,
      ),
    ],
  );

  blocTest<CartCubit, CartState>(
    'setQuantity updates the quantity of an existing item',
    build: () => CartCubit(repository),
    seed: () => const CartState(
      items: [
        CartItem(
          productId: 1,
          title: 'Phone',
          thumbnail: '',
          unitPriceInCents: 1000,
          quantity: 1,
        ),
      ],
    ),
    act: (CartCubit cubit) => cubit.setQuantity(product, 5),
    expect: () => [
      isA<CartState>().having(
        (CartState s) => s.items.single.quantity,
        'quantity',
        5,
      ),
    ],
  );

  blocTest<CartCubit, CartState>(
    'setQuantity with zero removes the item',
    build: () => CartCubit(repository),
    seed: () => const CartState(
      items: [
        CartItem(
          productId: 1,
          title: 'Phone',
          thumbnail: '',
          unitPriceInCents: 1000,
          quantity: 2,
        ),
      ],
    ),
    act: (CartCubit cubit) => cubit.setQuantity(product, 0),
    expect: () => [
      isA<CartState>().having((CartState s) => s.items, 'items', isEmpty),
    ],
  );

  blocTest<CartCubit, CartState>(
    'add fills the stock field from the product and clamps to it',
    build: () => CartCubit(repository),
    act: (CartCubit cubit) {
      for (int i = 0; i < 10; i++) {
        cubit.add(product);
      }
    },
    expect: () => List.generate(
      product.stock,
      (int i) => isA<CartState>()
          .having((CartState s) => s.items.single.quantity, 'quantity', i + 1)
          .having(
            (CartState s) => s.items.single.stock,
            'stock',
            product.stock,
          ),
    ),
  );

  blocTest<CartCubit, CartState>(
    'increment clamps to the stored stock',
    build: () => CartCubit(repository),
    seed: () => CartState(
      items: [
        CartItem(
          productId: 1,
          title: 'Phone',
          thumbnail: '',
          unitPriceInCents: 1000,
          quantity: product.stock - 1,
          stock: product.stock,
        ),
      ],
    ),
    act: (CartCubit cubit) {
      cubit.increment(1);
      cubit.increment(1);
    },
    expect: () => [
      isA<CartState>().having(
        (CartState s) => s.items.single.quantity,
        'quantity',
        product.stock,
      ),
    ],
  );

  blocTest<CartCubit, CartState>(
    'setQuantity clamps the requested quantity to the product stock',
    build: () => CartCubit(repository),
    act: (CartCubit cubit) => cubit.setQuantity(product, product.stock + 5),
    expect: () => [
      isA<CartState>()
          .having(
            (CartState s) => s.items.single.quantity,
            'quantity',
            product.stock,
          )
          .having(
            (CartState s) => s.items.single.stock,
            'stock',
            product.stock,
          ),
    ],
  );
}
