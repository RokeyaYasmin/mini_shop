import '../models/cart_item.dart';
import '../services/cart_storage.dart';

class CartRepository {
  CartRepository(this._storage);

  final CartStorage _storage;

  Future<void> saveCart(List<CartItem> items) => _storage.save(items);

  List<CartItem> loadCart() => _storage.load();
}
