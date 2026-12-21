import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/cart_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/services/theme_storage.dart';
import 'logic/cart/cart_cubit.dart';
import 'logic/categories/categories_cubit.dart';
import 'logic/products/products_cubit.dart';
import 'logic/theme/theme_cubit.dart';

class MiniShopApp extends StatelessWidget {
  const MiniShopApp({
    super.key,
    required this.productRepository,
    required this.cartRepository,
    required this.themeStorage,
  });

  final ProductRepository productRepository;
  final CartRepository cartRepository;
  final ThemeStorage themeStorage;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProductRepository>.value(value: productRepository),
        RepositoryProvider<CartRepository>.value(value: cartRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(themeStorage)),
          BlocProvider<CartCubit>(create: (_) => CartCubit(cartRepository)),
          BlocProvider<CategoriesCubit>(
            create: (_) => CategoriesCubit(productRepository)..load(),
          ),
          BlocProvider<ProductsCubit>(
            create: (_) => ProductsCubit(productRepository)..loadInitial(),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'Mini Shop',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              home: const _PlaceholderHome(),
            );
          },
        ),
      ),
    );
  }
}

class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini Shop')),
      body: const Center(child: Text('Coming soon')),
    );
  }
}
