import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/data/models/product.dart';

void main() {
  test('fromJson parses full product data', () {
    final Product product = Product.fromJson(const <String, dynamic>{
      'id': 1,
      'title': 'Phone',
      'description': 'A phone',
      'category': 'smartphones',
      'price': 9.99,
      'discountPercentage': 7.17,
      'rating': 4.5,
      'stock': 10,
      'brand': 'Acme',
      'thumbnail': 'thumb.png',
      'images': ['a.png', 'b.png'],
    });

    expect(product.id, 1);
    expect(product.title, 'Phone');
    expect(product.description, 'A phone');
    expect(product.category, 'smartphones');
    expect(product.price, 9.99);
    expect(product.discountPercentage, 7.17);
    expect(product.rating, 4.5);
    expect(product.stock, 10);
    expect(product.brand, 'Acme');
    expect(product.thumbnail, 'thumb.png');
    expect(product.images, ['a.png', 'b.png']);
  });

  test('fromJson handles price given as an int', () {
    final Product product = Product.fromJson(const <String, dynamic>{
      'id': 2,
      'price': 10,
      'stock': 1,
    });

    expect(product.price, 10.0);
    expect(product.priceInCents, 1000);
  });

  test('fromJson defaults brand to an empty string when missing', () {
    final Product product = Product.fromJson(const <String, dynamic>{
      'id': 3,
      'price': 5,
      'stock': 1,
    });

    expect(product.brand, '');
  });

  test('discountedPriceInCents rounds the discounted price', () {
    final Product product = Product.fromJson(const <String, dynamic>{
      'id': 4,
      'price': 9.99,
      'discountPercentage': 7.17,
      'stock': 1,
    });

    expect(product.discountedPriceInCents, 927);
  });

  test('hasDiscount is false when discountPercentage is zero', () {
    final Product product = Product.fromJson(const <String, dynamic>{
      'id': 5,
      'price': 9.99,
      'discountPercentage': 0,
      'stock': 1,
    });

    expect(product.hasDiscount, isFalse);
  });

  test('isInStock is false when stock is zero', () {
    final Product product = Product.fromJson(const <String, dynamic>{
      'id': 6,
      'price': 9.99,
      'stock': 0,
    });

    expect(product.isInStock, isFalse);
  });
}
