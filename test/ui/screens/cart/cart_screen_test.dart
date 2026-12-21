import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/data/models/cart_item.dart';
import 'package:mini_shop/data/repositories/cart_repository.dart';
import 'package:mini_shop/logic/cart/cart_cubit.dart';
import 'package:mini_shop/ui/screens/cart/cart_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  testWidgets('shows the empty message when the cart has no items', (
    WidgetTester tester,
  ) async {
    final MockCartRepository repository = MockCartRepository();
    when(() => repository.loadCart()).thenReturn(<CartItem>[]);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<CartCubit>(
          create: (_) => CartCubit(repository),
          child: const CartScreen(),
        ),
      ),
    );

    expect(find.text('Your cart is empty'), findsOneWidget);
  });
}
