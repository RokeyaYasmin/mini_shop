import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/data/models/cart_item.dart';
import 'package:mini_shop/logic/cart/cart_state.dart';

void main() {
  const CartItem itemA = CartItem(
    productId: 1,
    title: 'Phone',
    thumbnail: '',
    unitPriceInCents: 1000,
    quantity: 2,
  );
  const CartItem itemB = CartItem(
    productId: 2,
    title: 'Case',
    thumbnail: '',
    unitPriceInCents: 500,
    quantity: 3,
  );

  test('subtotalInCents sums the line totals of all items', () {
    const CartState state = CartState(items: [itemA, itemB]);

    expect(state.subtotalInCents, 2000 + 1500);
  });

  test('deliveryInCents is 500 when the cart has items', () {
    const CartState state = CartState(items: [itemA]);

    expect(state.deliveryInCents, 500);
  });

  test('deliveryInCents is 0 when the cart is empty', () {
    const CartState state = CartState();

    expect(state.deliveryInCents, 0);
  });

  test('totalInCents adds the subtotal and the delivery charge', () {
    const CartState state = CartState(items: [itemA, itemB]);

    expect(state.totalInCents, state.subtotalInCents + 500);
  });

  test('totalItemCount sums the quantities of all items', () {
    const CartState state = CartState(items: [itemA, itemB]);

    expect(state.totalItemCount, 5);
  });
}
