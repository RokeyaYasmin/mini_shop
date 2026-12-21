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
import 'ui/screens/home/home_screen.dart';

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
          buildWhen: (ThemeMode previous, ThemeMode current) =>
              previous != current,
          builder: (BuildContext context, ThemeMode themeMode) {
            return MaterialApp(
              title: 'Mini Shop',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              themeAnimationDuration: const Duration(milliseconds: 300),
              themeAnimationCurve: Curves.easeInOut,
              home: const HomeScreen(),
            );
          },
        ),
      ),
    );
  }
}
