import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/debouncer.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/models/product.dart';
import '../../../logic/products/products_cubit.dart';
import '../../../logic/products/products_state.dart';
import '../../../logic/theme/theme_cubit.dart';
import '../../widgets/cart_badge.dart';
import '../../widgets/category_chips.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_grid_shimmer.dart';
import '../../widgets/state_views.dart';
import '../cart/cart_screen.dart';
import '../product_detail/product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(
    duration: const Duration(milliseconds: 400),
  );
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onScroll() {
    final ProductsState state = context.read<ProductsCubit>().state;
    if (state.status != ProductsStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    final ScrollPosition position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<ProductsCubit>().loadMore();
    }
  }

  void _maybeFillScreen() {
    if (!_scrollController.hasClients) return;
    final ProductsState state = context.read<ProductsCubit>().state;
    if (state.status == ProductsStatus.success &&
        !state.isLoadingMore &&
        state.hasMore &&
        _scrollController.position.maxScrollExtent <= 0) {
      context.read<ProductsCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Shop'),
        actions: [
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (BuildContext context, ThemeMode mode) {
              final bool isDark = mode == ThemeMode.dark;
              return IconButton(
                onPressed: () => context.read<ThemeCubit>().toggle(),
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
              );
            },
          ),
          CartBadge(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _SearchField(
              controller: _searchController,
              onChanged: (String value) {
                setState(() {});
                _debouncer.run(
                  () => context.read<ProductsCubit>().search(value),
                );
              },
              onClear: () {
                _searchController.clear();
                _debouncer.dispose();
                context.read<ProductsCubit>().search('');
                setState(() {});
              },
            ),
          ),
          const SizedBox(height: 8),
          const CategoryChips(),
          const SizedBox(height: 8),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return BlocConsumer<ProductsCubit, ProductsState>(
      listener: (BuildContext context, ProductsState state) {
        if (state.status == ProductsStatus.success) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _maybeFillScreen(),
          );
        }
      },
      builder: (BuildContext context, ProductsState state) {
        switch (state.status) {
          case ProductsStatus.initial:
          case ProductsStatus.loading:
            return ProductGridShimmer(
              columns: gridColumnsForWidth(MediaQuery.of(context).size.width),
            );
          case ProductsStatus.failure:
            return _buildRefreshable(
              child: state.failure != null
                  ? viewForFailure(
                      state.failure!,
                      () => context.read<ProductsCubit>().retry(),
                    )
                  : ErrorView(
                      message: 'Something went wrong.',
                      onRetry: () => context.read<ProductsCubit>().retry(),
                    ),
            );
          case ProductsStatus.success:
            if (state.products.isEmpty) {
              return _buildRefreshable(
                child: EmptyView(
                  message: state.query.isNotEmpty
                      ? 'No results for "${state.query}"'
                      : 'No products found',
                ),
              );
            }
            return _buildGrid(state);
        }
      },
    );
  }

  Widget _buildRefreshable({required Widget child}) {
    return RefreshIndicator(
      onRefresh: () => context.read<ProductsCubit>().refresh(),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: child,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGrid(ProductsState state) {
    final double width = MediaQuery.of(context).size.width;
    final int columns = gridColumnsForWidth(width);
    final double aspectRatio = gridChildAspectRatioForWidth(width);
    return RefreshIndicator(
      onRefresh: () => context.read<ProductsCubit>().refresh(),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: aspectRatio,
              ),
              delegate: SliverChildBuilderDelegate((
                BuildContext context,
                int index,
              ) {
                final Product product = state.products[index];
                return ProductCard(
                  product: product,
                  onTap: () => _openDetails(product),
                );
              }, childCount: state.products.length),
            ),
          ),
          SliverToBoxAdapter(child: _buildFooter(state)),
        ],
      ),
    );
  }

  Widget _buildFooter(ProductsState state) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreFailed) {
      return Center(
        child: TextButton(
          onPressed: () => context.read<ProductsCubit>().retry(),
          child: const Text("Couldn't load more. Tap to retry"),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  void _openDetails(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          productId: product.id,
          thumbnail: product.thumbnail,
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search products',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(onPressed: onClear, icon: const Icon(Icons.clear)),
      ),
    );
  }
}
