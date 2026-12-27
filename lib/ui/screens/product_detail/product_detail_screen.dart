import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/navigation/app_page_route.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/category_formatter.dart';
import '../../../core/utils/price_formatter.dart';
import '../../../data/models/cart_item.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../logic/cart/cart_cubit.dart';
import '../../../logic/cart/cart_state.dart';
import '../../../logic/product_detail/product_detail_cubit.dart';
import '../../../logic/product_detail/product_detail_state.dart';
import '../../widgets/cart_badge.dart';
import '../../widgets/low_stock_tag.dart';
import '../../widgets/product_grid_shimmer.dart';
import '../../widgets/quantity_stepper.dart';
import '../../widgets/state_views.dart';
import '../cart/cart_screen.dart';

double _imageCardHeight(BuildContext context) {
  final double height = MediaQuery.of(context).size.height * 0.38;
  return height.clamp(260.0, 420.0);
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.thumbnail,
  });

  final int productId;
  final String thumbnail;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductDetailCubit>(
      create: (BuildContext context) =>
          ProductDetailCubit(context.read<ProductRepository>())
            ..load(productId),
      child: _ProductDetailView(productId: productId, thumbnail: thumbnail),
    );
  }
}

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({required this.productId, required this.thumbnail});

  final int productId;
  final String thumbnail;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  int _quantity = 1;
  int? _initializedForProductId;
  int _savedQuantity = 1;
  LocalHistoryEntry? _quantityBackEntry;

  void _ensureQuantityInitialized(Product product) {
    if (_initializedForProductId == product.id) return;
    final CartState cartState = context.read<CartCubit>().state;
    CartItem? existing;
    for (final CartItem item in cartState.items) {
      if (item.productId == product.id) {
        existing = item;
        break;
      }
    }
    final int maxQuantity = product.stock > 0 ? product.stock : 1;
    _quantity = (existing?.quantity ?? 1).clamp(1, maxQuantity);
    _savedQuantity = _quantity;
    _initializedForProductId = product.id;
  }

  void _setQuantity(int value) {
    setState(() => _quantity = value);
    if (value == _savedQuantity) {
      _quantityBackEntry?.remove();
    } else if (_quantityBackEntry == null) {
      // The back button resets an unsaved quantity before leaving the page.
      final LocalHistoryEntry entry = LocalHistoryEntry(
        onRemove: () {
          _quantityBackEntry = null;
          if (mounted) setState(() => _quantity = _savedQuantity);
        },
      );
      _quantityBackEntry = entry;
      ModalRoute.of(context)?.addLocalHistoryEntry(entry);
    }
  }

  void _onQuantitySaved() {
    _savedQuantity = _quantity;
    _quantityBackEntry?.remove();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductDetailCubit, ProductDetailState>(
      listener: (BuildContext context, ProductDetailState state) {
        if (state.product != null) _ensureQuantityInitialized(state.product!);
      },
      child: ScaffoldMessenger(
        child: Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text('Product Details'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.lg),
                child: CartBadge(
                  onTap: () => Navigator.of(
                    context,
                  ).push(AppPageRoute(builder: (_) => const CartScreen())),
                ),
              ),
            ],
          ),
          body: BlocBuilder<ProductDetailCubit, ProductDetailState>(
            builder: (BuildContext context, ProductDetailState state) {
              switch (state.status) {
                case ProductDetailStatus.initial:
                case ProductDetailStatus.loading:
                  return _LoadingBody(
                    productId: widget.productId,
                    thumbnail: widget.thumbnail,
                  );
                case ProductDetailStatus.failure:
                  return state.failure != null
                      ? viewForFailure(
                          state.failure!,
                          () => context.read<ProductDetailCubit>().retry(),
                        )
                      : ErrorView(
                          message: 'Something went wrong.',
                          onRetry: () =>
                              context.read<ProductDetailCubit>().retry(),
                        );
                case ProductDetailStatus.success:
                  final Product product = state.product!;
                  _ensureQuantityInitialized(product);
                  return _ProductDetailBody(
                    product: product,
                    quantity: _quantity,
                    onQuantityChanged: _setQuantity,
                  );
              }
            },
          ),
          bottomNavigationBar:
              BlocBuilder<ProductDetailCubit, ProductDetailState>(
                buildWhen:
                    (ProductDetailState previous, ProductDetailState current) =>
                        previous.product != current.product,
                builder: (BuildContext context, ProductDetailState state) {
                  final Product? product = state.product;
                  if (product == null) return const SizedBox.shrink();
                  return _BottomBar(
                    product: product,
                    quantity: _quantity,
                    onSaved: _onQuantitySaved,
                  );
                },
              ),
        ),
      ),
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody({required this.productId, required this.thumbnail});

  final int productId;
  final String thumbnail;

  @override
  Widget build(BuildContext context) {
    final double height = _imageCardHeight(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                child: Center(
                  child: Hero(
                    tag: 'product-$productId',
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: CachedNetworkImage(
                        imageUrl: thumbnail,
                        fit: BoxFit.contain,
                        placeholder: (BuildContext context, String url) =>
                            const ShimmerBox(),
                        errorWidget:
                            (BuildContext context, String url, Object error) =>
                                const ShimmerBox(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 22,
            width: 220,
            child: ShimmerBox(borderRadius: BorderRadius.circular(6)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 14,
            width: 140,
            child: ShimmerBox(borderRadius: BorderRadius.circular(6)),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 28,
            width: 120,
            child: ShimmerBox(borderRadius: BorderRadius.circular(6)),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 14,
            width: double.infinity,
            child: ShimmerBox(borderRadius: BorderRadius.circular(6)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 14,
            width: double.infinity,
            child: ShimmerBox(borderRadius: BorderRadius.circular(6)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 14,
            width: 180,
            child: ShimmerBox(borderRadius: BorderRadius.circular(6)),
          ),
        ],
      ),
    );
  }
}

class _ProductDetailBody extends StatelessWidget {
  const _ProductDetailBody({
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
  });

  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width >= 600;
    final double cardHeight = _imageCardHeight(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Widget imageCard = Padding(
              padding: const EdgeInsets.all(16),
              child: _ImageCard(product: product, height: cardHeight),
            );
            final Widget info = _ProductInfo(
              product: product,
              quantity: quantity,
              onQuantityChanged: onQuantityChanged,
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: constraints.maxWidth * 0.45,
                    child: imageCard,
                  ),
                  Expanded(child: SingleChildScrollView(child: info)),
                ],
              );
            }
            return SingleChildScrollView(
              child: Column(children: [imageCard, info]),
            );
          },
        ),
      ),
    );
  }
}

class _ImageCard extends StatefulWidget {
  const _ImageCard({required this.product, required this.height});

  final Product product;
  final double height;

  @override
  State<_ImageCard> createState() => _ImageCardState();
}

class _ImageCardState extends State<_ImageCard> {
  final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    final List<String> images = product.images.isNotEmpty
        ? product.images
        : <String>[product.thumbnail];
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: widget.height,
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: images.length,
              onPageChanged: (int index) => setState(() => _index = index),
              itemBuilder: (BuildContext context, int index) {
                final String url = images[index];
                final Widget image = Padding(
                  padding: const EdgeInsets.all(24),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.contain,
                    placeholder: (BuildContext context, String url) =>
                        const ShimmerBox(),
                    errorWidget:
                        (BuildContext context, String url, Object error) =>
                            Icon(
                              Icons.broken_image_outlined,
                              color: colorScheme.onSurfaceVariant,
                            ),
                  ),
                );
                if (index == 0) {
                  return Hero(tag: 'product-${product.id}', child: image);
                }
                return image;
              },
            ),
            if (product.hasDiscount)
              Positioned(
                top: 12,
                left: 12,
                child: _DiscountBadge(
                  percent: product.discountPercentage.round(),
                ),
              ),
            if (product.isLowStock)
              const Positioned(
                top: 12,
                right: 12,
                child: LowStockTag(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
              ),
            if (images.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: _PageDots(count: images.length, index: _index),
              ),
          ],
        ),
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.error,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '-$percent%',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: colorScheme.onError,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (int i) {
        final bool active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active
                ? colorScheme.primary
                : colorScheme.primary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  const _ProductInfo({
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
  });

  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final String subtitle = <String>[
      if (product.brand.isNotEmpty) product.brand,
      formatCategoryLabel(product.category),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _PriceBlock(product: product)),
              const SizedBox(width: 12),
              QuantityStepper(
                quantity: quantity,
                onDecrement: quantity > 1
                    ? () => onQuantityChanged(quantity - 1)
                    : null,
                onIncrement: quantity < product.stock
                    ? () => onQuantityChanged(quantity + 1)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StockLine(product: product),
          const SizedBox(height: 24),
          Text(
            'Product Details',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          _DescriptionBlock(description: product.description),
          const SizedBox(height: 24),
          _RatingRow(rating: product.rating),
        ],
      ),
    );
  }
}

class _PriceBlock extends StatelessWidget {
  const _PriceBlock({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? priceStyle = theme.textTheme.headlineSmall?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.bold,
    );

    if (!product.hasDiscount) {
      return Text(formatCents(product.priceInCents), style: priceStyle);
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text(
          formatCents(product.priceInCents),
          style: theme.textTheme.bodyMedium?.copyWith(
            decoration: TextDecoration.lineThrough,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(formatCents(product.discountedPriceInCents), style: priceStyle),
      ],
    );
  }
}

class _StockLine extends StatelessWidget {
  const _StockLine({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);

    if (!product.isInStock) {
      return Text(
        'Out of stock',
        style: style?.copyWith(color: AppColors.outOfStock),
      );
    }
    if (product.isLowStock) {
      return Text(
        'Only ${product.stock} left',
        style: style?.copyWith(color: AppColors.lowStock),
      );
    }
    return Text('In stock', style: style?.copyWith(color: AppColors.inStock));
  }
}

class _DescriptionBlock extends StatefulWidget {
  const _DescriptionBlock({required this.description});

  final String description;

  @override
  State<_DescriptionBlock> createState() => _DescriptionBlockState();
}

class _DescriptionBlockState extends State<_DescriptionBlock> {
  bool _expanded = false;
  LocalHistoryEntry? _backEntry;

  @override
  void dispose() {
    final LocalHistoryEntry? entry = _backEntry;
    _backEntry = null;
    entry?.remove();
    super.dispose();
  }

  void _toggle() {
    if (_expanded) {
      _collapse();
      return;
    }
    setState(() => _expanded = true);
    // The back button collapses the description before leaving the page.
    final LocalHistoryEntry entry = LocalHistoryEntry(
      onRemove: () {
        if (_backEntry == null) return;
        _backEntry = null;
        setState(() => _expanded = false);
      },
    );
    _backEntry = entry;
    ModalRoute.of(context)?.addLocalHistoryEntry(entry);
  }

  void _collapse() {
    final LocalHistoryEntry? entry = _backEntry;
    _backEntry = null;
    entry?.remove();
    setState(() => _expanded = false);
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      height: 1.5,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final TextPainter painter = TextPainter(
          text: TextSpan(text: widget.description, style: style),
          maxLines: 4,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: constraints.maxWidth);
        final bool isOverflowing = painter.didExceedMaxLines;
        final bool showFade = !_expanded && isOverflowing;

        final Widget text = Text(
          widget.description,
          style: style,
          maxLines: _expanded ? null : 4,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.clip,
        );

        return AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: Alignment.topLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              showFade
                  ? Stack(
                      children: [
                        text,
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: IgnorePointer(
                            child: Container(
                              height: 18,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Theme.of(
                                      context,
                                    ).colorScheme.surface.withValues(alpha: 0),
                                    Theme.of(context).colorScheme.surface,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : text,
              if (isOverflowing)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextButton(
                    onPressed: _toggle,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      alignment: Alignment.centerLeft,
                    ),
                    child: Text(_expanded ? 'Show less' : 'Read more'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: [
        Text(
          'Rating',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        _StarRow(rating: rating),
        const SizedBox(width: 8),
        Text(
          rating.toStringAsFixed(1),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    const Color color = AppColors.star;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(5, (int index) {
        final double starValue = rating - index;
        final IconData icon;
        if (starValue >= 1) {
          icon = Icons.star_rounded;
        } else if (starValue >= 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: 18, color: color);
      }),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.product,
    required this.quantity,
    required this.onSaved,
  });

  static const double _padding = 16;
  static const double _buttonHeight = 56;

  final Product product;
  final int quantity;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    final int cartQuantity = context.select<CartCubit, int>((CartCubit cubit) {
      for (final CartItem item in cubit.state.items) {
        if (item.productId == product.id) return item.quantity;
      }
      return 0;
    });
    final bool inCart = cartQuantity > 0;
    final bool sameQuantity = inCart && cartQuantity == quantity;
    final ThemeData theme = Theme.of(context);
    final int totalCents = product.discountedPriceInCents * quantity;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _buttonHeight),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accentPressed,
                  foregroundColor: theme.colorScheme.onPrimary,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: product.isInStock
                    ? () => sameQuantity
                          ? _goToCart(context)
                          : _addOrUpdate(context, inCart)
                    : null,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _buildLabel(sameQuantity, inCart, totalCents),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(bool sameQuantity, bool inCart, int totalCents) {
    if (!product.isInStock) {
      return const Text('Out of stock', key: ValueKey<String>('out-of-stock'));
    }
    if (sameQuantity) {
      return const Row(
        key: ValueKey<String>('go-to-cart'),
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_cart_outlined),
          SizedBox(width: 8),
          Text('Go to cart'),
        ],
      );
    }
    final String verb = inCart ? 'Update cart' : 'Add to cart';
    return Text(
      '$verb · ${formatCents(totalCents)}',
      key: ValueKey<String>('$verb-$totalCents'),
    );
  }

  void _goToCart(BuildContext context) {
    Navigator.of(
      context,
    ).push(AppPageRoute(builder: (_) => const CartScreen()));
  }

  void _addOrUpdate(BuildContext context, bool inCart) {
    context.read<CartCubit>().setQuantity(product, quantity);
    onSaved();
    HapticFeedback.lightImpact();
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          persist: false,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          content: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: colorScheme.onInverseSurface,
              ),
              const SizedBox(width: 12),
              Text(inCart ? 'Cart updated' : 'Added to cart'),
            ],
          ),
          action: SnackBarAction(
            label: 'View cart',
            onPressed: () => _goToCart(context),
          ),
        ),
      );
  }
}
