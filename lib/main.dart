import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'data/repositories/cart_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/services/cart_storage.dart';
import 'data/services/product_api_service.dart';
import 'data/services/theme_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  final ApiClient apiClient = ApiClient();
  final ProductApiService productApiService = ProductApiService(apiClient);
  final ProductRepository productRepository = ProductRepository(
    productApiService,
  );
  final CartRepository cartRepository = CartRepository(CartStorage(prefs));
  final ThemeStorage themeStorage = ThemeStorage(prefs);

  runApp(
    MiniShopApp(
      productRepository: productRepository,
      cartRepository: cartRepository,
      themeStorage: themeStorage,
    ),
  );
}
