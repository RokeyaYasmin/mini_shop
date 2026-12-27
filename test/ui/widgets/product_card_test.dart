import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/core/utils/price_formatter.dart';
import 'package:mini_shop/data/models/cart_item.dart';
import 'package:mini_shop/data/models/product.dart';
import 'package:mini_shop/data/repositories/cart_repository.dart';
import 'package:mini_shop/logic/cart/cart_cubit.dart';
import 'package:mini_shop/ui/widgets/product_card.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  testWidgets('shows title, price and rating', (WidgetTester tester) async {
    const Product product = Product(
      id: 1,
      title: 'Wireless Mouse',
      description: '',
      category: 'electronics',
      price: 20,
      discountPercentage: 0,
      rating: 4.2,
      stock: 5,
      thumbnail: '',
      images: [],
    );

    final MockCartRepository repository = MockCartRepository();
    when(() => repository.loadCart()).thenReturn(<CartItem>[]);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<CartCubit>(
            create: (_) => CartCubit(repository),
            child: const SizedBox(
              width: 200,
              height: 300,
              child: ProductCard(product: product),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Wireless Mouse'), findsOneWidget);
    expect(find.text(formatCents(product.priceInCents)), findsOneWidget);
    expect(find.text('4.2'), findsOneWidget);
  });

  for (final (int stock, bool visible) in <(int, bool)>[
    (0, false),
    (1, true),
    (9, true),
    (10, false),
  ]) {
    testWidgets('low stock tag visible=$visible when stock is $stock', (
      WidgetTester tester,
    ) async {
      final MockCartRepository repository = MockCartRepository();
      when(() => repository.loadCart()).thenReturn(<CartItem>[]);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<CartCubit>(
              create: (_) => CartCubit(repository),
              child: SizedBox(
                width: 200,
                height: 300,
                child: ProductCard(
                  product: Product(
                    id: 1,
                    title: 'Wireless Mouse',
                    description: '',
                    category: 'electronics',
                    price: 20,
                    discountPercentage: 0,
                    rating: 4.2,
                    stock: stock,
                    thumbnail: '',
                    images: const [],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Low stock'), visible ? findsOneWidget : findsNothing);
    });
  }
}
