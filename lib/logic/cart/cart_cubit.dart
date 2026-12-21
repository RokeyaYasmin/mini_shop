import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import '../../data/repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit(this._repository) : super(CartState(items: _repository.loadCart()));

  final CartRepository _repository;

  void add(Product product) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index = items.indexWhere(
      (CartItem item) => item.productId == product.id,
    );
    if (index == -1) {
      items.add(
        CartItem(
          productId: product.id,
          title: product.title,
          thumbnail: product.thumbnail,
          unitPriceInCents: product.discountedPriceInCents,
          quantity: 1,
        ),
      );
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    }
    _apply(items);
  }

  void setQuantity(Product product, int quantity) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index = items.indexWhere(
      (CartItem item) => item.productId == product.id,
    );
    if (quantity <= 0) {
      if (index != -1) items.removeAt(index);
    } else if (index == -1) {
      items.add(
        CartItem(
          productId: product.id,
          title: product.title,
          thumbnail: product.thumbnail,
          unitPriceInCents: product.discountedPriceInCents,
          quantity: quantity,
        ),
      );
    } else {
      items[index] = items[index].copyWith(
        quantity: quantity,
        unitPriceInCents: product.discountedPriceInCents,
      );
    }
    _apply(items);
  }

  void increment(int productId) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index = items.indexWhere(
      (CartItem item) => item.productId == productId,
    );
    if (index == -1) return;
    items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    _apply(items);
  }

  void decrement(int productId) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int index = items.indexWhere(
      (CartItem item) => item.productId == productId,
    );
    if (index == -1) return;
    final int newQuantity = items[index].quantity - 1;
    if (newQuantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: newQuantity);
    }
    _apply(items);
  }

  void remove(int productId) {
    final List<CartItem> items = List<CartItem>.of(state.items)
      ..removeWhere((CartItem item) => item.productId == productId);
    _apply(items);
  }

  void restore(CartItem item) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    if (items.any((CartItem i) => i.productId == item.productId)) return;
    items.add(item);
    _apply(items);
  }

  void clear() {
    _apply(const <CartItem>[]);
  }

  void _apply(List<CartItem> items) {
    emit(CartState(items: items));
    _repository.saveCart(items);
  }
}
