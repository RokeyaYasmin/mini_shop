import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.productId,
    required this.title,
    required this.thumbnail,
    required this.unitPriceInCents,
    required this.quantity,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      unitPriceInCents: json['unitPriceInCents'] as int? ?? 0,
      quantity: json['quantity'] as int? ?? 0,
    );
  }

  final int productId;
  final String title;
  final String thumbnail;
  final int unitPriceInCents;
  final int quantity;

  int get lineTotalInCents => unitPriceInCents * quantity;

  CartItem copyWith({
    int? productId,
    String? title,
    String? thumbnail,
    int? unitPriceInCents,
    int? quantity,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
      unitPriceInCents: unitPriceInCents ?? this.unitPriceInCents,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'productId': productId,
      'title': title,
      'thumbnail': thumbnail,
      'unitPriceInCents': unitPriceInCents,
      'quantity': quantity,
    };
  }

  @override
  List<Object?> get props => [
    productId,
    title,
    thumbnail,
    unitPriceInCents,
    quantity,
  ];
}
