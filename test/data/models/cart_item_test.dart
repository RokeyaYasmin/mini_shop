import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/data/models/cart_item.dart';

void main() {
  test('toJson then fromJson returns an equal CartItem', () {
    const CartItem item = CartItem(
      productId: 1,
      title: 'Phone',
      thumbnail: 'thumb.png',
      unitPriceInCents: 999,
      quantity: 2,
      stock: 10,
    );

    final Map<String, dynamic> json = item.toJson();
    final CartItem parsed = CartItem.fromJson(json);

    expect(parsed, item);
  });

  test('fromJson defaults stock to 999 when missing', () {
    final CartItem item = CartItem.fromJson(const <String, dynamic>{
      'productId': 1,
      'title': 'Phone',
      'thumbnail': 'thumb.png',
      'unitPriceInCents': 999,
      'quantity': 2,
    });

    expect(item.stock, 999);
  });

  test('lineTotalInCents multiplies unit price by quantity', () {
    const CartItem item = CartItem(
      productId: 1,
      title: 'Phone',
      thumbnail: '',
      unitPriceInCents: 500,
      quantity: 3,
    );

    expect(item.lineTotalInCents, 1500);
  });
}
