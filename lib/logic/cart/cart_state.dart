import 'package:equatable/equatable.dart';

import '../../core/constants/api_constants.dart';
import '../../data/models/cart_item.dart';

class CartState extends Equatable {
  const CartState({this.items = const <CartItem>[]});

  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;

  int get totalItemCount =>
      items.fold(0, (int sum, CartItem item) => sum + item.quantity);

  int get subtotalInCents =>
      items.fold(0, (int sum, CartItem item) => sum + item.lineTotalInCents);

  int get deliveryInCents => isEmpty ? 0 : ApiConstants.deliveryChargeCents;

  int get totalInCents => subtotalInCents + deliveryInCents;

  @override
  List<Object?> get props => [items];
}
