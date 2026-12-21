import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.productId,
    required this.title,
    required this.thumbnail,
    required this.unitPriceInCents,
    required this.quantity,
    this.stock = 999,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      unitPriceInCents: json['unitPriceInCents'] as int? ?? 0,
      quantity: json['quantity'] as int? ?? 0,
      stock: json['stock'] as int? ?? 999,
    );
  }

  final int productId;
  final String title;
  final String thumbnail;
  final int unitPriceInCents;
  final int quantity;
  final int stock;

  int get lineTotalInCents => unitPriceInCents * quantity;

  CartItem copyWith({
    int? productId,
    String? title,
    String? thumbnail,
    int? unitPriceInCents,
    int? quantity,
    int? stock,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
      unitPriceInCents: unitPriceInCents ?? this.unitPriceInCents,
      quantity: quantity ?? this.quantity,
      stock: stock ?? this.stock,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'productId': productId,
      'title': title,
      'thumbnail': thumbnail,
      'unitPriceInCents': unitPriceInCents,
      'quantity': quantity,
      'stock': stock,
    };
  }

  @override
  List<Object?> get props => [
    productId,
    title,
    thumbnail,
    unitPriceInCents,
    quantity,
    stock,
  ];
}
