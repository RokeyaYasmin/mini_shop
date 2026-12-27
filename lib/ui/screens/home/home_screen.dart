import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/navigation/app_page_route.dart';
import '../../../core/theme/app_spacing.dart';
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
import '../../widgets/round_icon_button.dart';
import '../../widgets/sort_button.dart';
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
  bool _showScrollToTop = false;
  SortOption? _sortOption;
  SortOption? _sortedBy;
  List<Product>? _sortSource;
  List<Product> _sortedProducts = const [];

  List<Product> _sorted(List<Product> products) {
    final SortOption? option = _sortOption;
    if (option == null) return products;
    if (option != _sortedBy || !identical(products, _sortSource)) {
      _sortedBy = option;
      _sortSource = products;
      _sortedProducts = option.apply(products);
    }
    return _sortedProducts;
  }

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
    if (!mounted) return;
    final ProductsState state = context.read<ProductsCubit>().state;
    if (state.status == ProductsStatus.success &&
        !state.isLoadingMore &&
        state.hasMore) {
      final ScrollPosition position = _scrollController.position;
      if (position.pixels >= position.maxScrollExtent - 300) {
        context.read<ProductsCubit>().loadMore();
      }
    }
    final double threshold = MediaQuery.of(context).size.height * 2;
    final bool shouldShow = _scrollController.offset > threshold;
    if (shouldShow != _showScrollToTop) {
      setState(() => _showScrollToTop = shouldShow);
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

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
  }

  double _pinnedHeaderHeight(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final double searchFieldHeight = 56 + (scale - 1).clamp(0.0, 1.0) * 16;
    const double chipsHeight = 40;
    const double verticalPadding = AppSpacing.md + AppSpacing.sm;
    return searchFieldHeight + AppSpacing.sm + chipsHeight + verticalPadding;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: _ScrollToTopButton(
        visible: _showScrollToTop,
        onPressed: _scrollToTop,
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => context.read<ProductsCubit>().refresh(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: _GreetingHeader(
                      sortOption: _sortOption,
                      onSortSelected: (SortOption option) =>
                          setState(() => _sortOption = option),
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _PinnedHeaderDelegate(
                      height: _pinnedHeaderHeight(context),
                      child: _SearchAndChips(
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
                  ),
                  BlocConsumer<ProductsCubit, ProductsState>(
                    listenWhen:
                        (ProductsState previous, ProductsState current) =>
                            previous.status != current.status,
                    listener: (BuildContext context, ProductsState state) {
                      if (state.status == ProductsStatus.success) {
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => _maybeFillScreen(),
                        );
                      }
                    },
                    buildWhen:
                        (ProductsState previous, ProductsState current) =>
                            previous.status != current.status ||
                            previous.products != current.products ||
                            previous.query != current.query ||
                            previous.selectedCategory !=
                                current.selectedCategory ||
                            previous.failure != current.failure,
                    builder: (BuildContext context, ProductsState state) =>
                        _buildContentSliver(context, state),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContentSliver(BuildContext context, ProductsState state) {
    switch (state.status) {
      case ProductsStatus.initial:
      case ProductsStatus.loading:
        return ProductGridShimmer(
          columns: gridColumnsForWidth(MediaQuery.of(context).size.width),
        );
      case ProductsStatus.failure:
        return SliverFillRemaining(
          hasScrollBody: false,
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
          return SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyView(
              message: state.query.isNotEmpty
                  ? 'No results for "${state.query}"'
                  : 'No products found',
            ),
          );
        }
        final double width = MediaQuery.of(context).size.width;
        final double textScale =
            MediaQuery.textScalerOf(context).scale(14) / 14;
        final int columns = gridColumnsForWidth(width);
        final double aspectRatio = gridChildAspectRatioForWidth(
          width,
          textScale,
        );
        final List<Product> products = _sorted(state.products);
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(child: _ResultsLine(state: state)),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: aspectRatio,
                ),
                delegate: SliverChildBuilderDelegate((
                  BuildContext context,
                  int index,
                ) {
                  final Product product = products[index];
                  return ProductCard(
                    key: ValueKey<int>(product.id),
                    product: product,
                    onTap: () => _openDetails(product),
                  );
                }, childCount: products.length),
              ),
            ),
            SliverToBoxAdapter(
              child: BlocBuilder<ProductsCubit, ProductsState>(
                buildWhen: (ProductsState previous, ProductsState current) =>
                    previous.isLoadingMore != current.isLoadingMore ||
                    previous.loadMoreFailed != current.loadMoreFailed ||
                    previous.hasMore != current.hasMore,
                builder: (BuildContext context, ProductsState footerState) =>
                    _buildFooter(footerState),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildFooter(ProductsState state) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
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
    if (!state.hasMore && state.products.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: Text(
            "You've reached the end",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  void _openDetails(Product product) {
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ProductDetailScreen(
          productId: product.id,
          thumbnail: product.thumbnail,
        ),
      ),
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  _PinnedHeaderDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) => true;
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({
    required this.sortOption,
    required this.onSortSelected,
  });

  final SortOption? sortOption;
  final ValueChanged<SortOption> onSortSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Discover',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Find your products',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SortButton(selected: sortOption, onSelected: onSortSelected),
          const SizedBox(width: AppSpacing.sm),
          const _ThemeToggleButton(),
          const SizedBox(width: AppSpacing.sm),
          CartBadge(
            onTap: () => Navigator.of(
              context,
            ).push(AppPageRoute(builder: (_) => const CartScreen())),
          ),
        ],
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.select<ThemeCubit, bool>(
      (ThemeCubit cubit) => cubit.state == ThemeMode.dark,
    );
    return RoundIconButton(
      onTap: () => context.read<ThemeCubit>().toggle(),
      tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) =>
            RotationTransition(turns: animation, child: child),
        child: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey<bool>(isDark),
        ),
      ),
    );
  }
}

class _SearchAndChips extends StatelessWidget {
  const _SearchAndChips({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        children: [
          _SearchField(
            controller: controller,
            onChanged: onChanged,
            onClear: onClear,
          ),
          const SizedBox(height: AppSpacing.sm),
          const CategoryChips(),
        ],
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

class _ResultsLine extends StatelessWidget {
  const _ResultsLine({required this.state});

  final ProductsState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String text = state.query.isNotEmpty
        ? 'Results for "${state.query}"'
        : 'Showing ${state.products.length} products';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ScrollToTopButton extends StatelessWidget {
  const _ScrollToTopButton({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedScale(
          scale: visible ? 1 : 0.6,
          duration: const Duration(milliseconds: 200),
          child: FloatingActionButton.small(
            onPressed: onPressed,
            child: const Icon(Icons.arrow_upward_rounded),
          ),
        ),
      ),
    );
  }
}
