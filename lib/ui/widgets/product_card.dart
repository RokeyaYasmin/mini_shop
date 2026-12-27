import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/product.dart';
import '../../logic/cart/cart_cubit.dart';
import 'low_stock_tag.dart';
import 'price_text.dart';
import 'product_grid_shimmer.dart';
import 'rating_view.dart';

class ProductCard extends StatefulWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 100),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _ProductImage(product: product)),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                RatingView(rating: product.rating),
                const SizedBox(height: AppSpacing.xs),
                PriceText(product: product),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        color: colorScheme.surfaceContainerHigh,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'product-${product.id}',
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double devicePixelRatio = MediaQuery.of(
                    context,
                  ).devicePixelRatio;
                  final int cacheWidth =
                      (constraints.maxWidth * devicePixelRatio).round();
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: CachedNetworkImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.contain,
                      memCacheWidth: cacheWidth,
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
                },
              ),
            ),
            if (product.hasDiscount)
              Positioned(
                top: AppSpacing.xs,
                left: AppSpacing.xs,
                child: _DiscountBadge(
                  percent: product.discountPercentage.round(),
                ),
              ),
            if (product.isLowStock)
              const Positioned(
                top: AppSpacing.xs,
                right: AppSpacing.xs,
                child: LowStockTag(),
              ),
            if (!product.isInStock)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.scrim.withValues(alpha: 0.45),
                  ),
                  child: Center(
                    child: Text(
                      'Out of stock',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: AppSpacing.xs,
              bottom: AppSpacing.xs,
              child: _AddButton(product: product),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: colorScheme.error,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        '-$percent%',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: colorScheme.onError,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final int quantity = context.select<CartCubit, int>((CartCubit cubit) {
      for (final item in cubit.state.items) {
        if (item.productId == product.id) return item.quantity;
      }
      return 0;
    });
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool enabled = product.isInStock && quantity < product.stock;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTap: enabled ? () => _onTap(context) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 32,
              constraints: const BoxConstraints(minWidth: 32),
              padding: quantity > 0
                  ? const EdgeInsets.symmetric(horizontal: AppSpacing.sm)
                  : EdgeInsets.zero,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: quantity > 0
                    ? colorScheme.primaryContainer
                    : colorScheme.primary,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: quantity > 0
                    ? null
                    : [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                child: quantity > 0
                    ? Text(
                        '$quantity',
                        key: ValueKey<int>(quantity),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : Icon(
                        Icons.add_rounded,
                        key: const ValueKey<String>('add'),
                        size: 18,
                        color: colorScheme.onPrimary,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context) {
    context.read<CartCubit>().add(product);
    HapticFeedback.lightImpact();
  }
}
