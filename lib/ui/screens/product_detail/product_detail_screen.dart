import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/price_formatter.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../logic/cart/cart_cubit.dart';
import '../../../logic/product_detail/product_detail_cubit.dart';
import '../../../logic/product_detail/product_detail_state.dart';
import '../../widgets/cart_badge.dart';
import '../../widgets/product_grid_shimmer.dart';
import '../../widgets/rating_view.dart';
import '../../widgets/state_views.dart';
import '../cart/cart_screen.dart';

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

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView({required this.productId, required this.thumbnail});

  final int productId;
  final String thumbnail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product'),
        actions: [
          CartBadge(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
        ],
      ),
      body: BlocBuilder<ProductDetailCubit, ProductDetailState>(
        builder: (BuildContext context, ProductDetailState state) {
          switch (state.status) {
            case ProductDetailStatus.initial:
            case ProductDetailStatus.loading:
              return _LoadingBody(productId: productId, thumbnail: thumbnail);
            case ProductDetailStatus.failure:
              return state.failure != null
                  ? viewForFailure(
                      state.failure!,
                      () => context.read<ProductDetailCubit>().retry(),
                    )
                  : ErrorView(
                      message: 'Something went wrong.',
                      onRetry: () => context.read<ProductDetailCubit>().retry(),
                    );
            case ProductDetailStatus.success:
              return _ProductDetailBody(product: state.product!);
          }
        },
      ),
      bottomNavigationBar: BlocBuilder<ProductDetailCubit, ProductDetailState>(
        buildWhen: (ProductDetailState previous, ProductDetailState current) =>
            previous.product != current.product,
        builder: (BuildContext context, ProductDetailState state) {
          final Product? product = state.product;
          if (product == null) return const SizedBox.shrink();
          return _AddToCartBar(product: product);
        },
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
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Hero(
            tag: 'product-$productId',
            child: CachedNetworkImage(
              imageUrl: thumbnail,
              fit: BoxFit.cover,
              width: double.infinity,
              placeholder: (BuildContext context, String url) =>
                  const ShimmerBox(),
            ),
          ),
        ),
        const Expanded(child: LoadingView()),
      ],
    );
  }
}

class _ProductDetailBody extends StatelessWidget {
  const _ProductDetailBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final List<String> images = product.images.isNotEmpty
        ? product.images
        : <String>[product.thumbnail];
    final bool isWide = MediaQuery.of(context).size.width >= 600;
    final Widget gallery = _ProductGallery(
      productId: product.id,
      images: images,
    );
    final Widget info = _ProductInfo(product: product);

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: gallery),
          Expanded(child: SingleChildScrollView(child: info)),
        ],
      );
    }
    return SingleChildScrollView(child: Column(children: [gallery, info]));
  }
}

class _ProductGallery extends StatefulWidget {
  const _ProductGallery({required this.productId, required this.images});

  final int productId;
  final List<String> images;

  @override
  State<_ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<_ProductGallery> {
  final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (int index) => setState(() => _index = index),
            itemBuilder: (BuildContext context, int index) {
              final String url = widget.images[index];
              final Widget image = CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (BuildContext context, String url) =>
                    const ShimmerBox(),
                errorWidget: (BuildContext context, String url, Object error) =>
                    const ColoredBox(
                      color: Colors.black12,
                      child: Icon(Icons.broken_image_outlined),
                    ),
              );
              if (index == 0) {
                return Hero(tag: 'product-${widget.productId}', child: image);
              }
              return image;
            },
          ),
          if (widget.images.length > 1) ...[
            Positioned(
              top: 12,
              right: 12,
              child: _CounterBadge(
                current: _index + 1,
                total: widget.images.length,
              ),
            ),
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: _PageDots(count: widget.images.length, index: _index),
            ),
          ],
        ],
      ),
    );
  }
}

class _CounterBadge extends StatelessWidget {
  const _CounterBadge({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$current/$total',
        style: const TextStyle(color: Colors.white, fontSize: 12),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (int i) {
        final bool active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 10 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white54,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  const _ProductInfo({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(product.title, style: theme.textTheme.titleLarge),
          if (product.brand.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              product.brand,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              RatingView(rating: product.rating, iconSize: 18),
              const SizedBox(width: 12),
              _StockChip(inStock: product.isInStock, stock: product.stock),
            ],
          ),
          const SizedBox(height: 12),
          _DetailPrice(product: product),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(product.category, style: theme.textTheme.bodyMedium),
            ),
          ),
          const SizedBox(height: 16),
          Text('Description', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(product.description, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _StockChip extends StatelessWidget {
  const _StockChip({required this.inStock, required this.stock});

  final bool inStock;
  final int stock;

  @override
  Widget build(BuildContext context) {
    final Color color = inStock ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        inStock ? 'In stock ($stock)' : 'Out of stock',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _DetailPrice extends StatelessWidget {
  const _DetailPrice({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? priceStyle = theme.textTheme.headlineSmall?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w700,
    );

    if (!product.hasDiscount) {
      return Text(formatCents(product.priceInCents), style: priceStyle);
    }

    final int discountPercent = product.discountPercentage.round();
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      children: [
        Text(formatCents(product.discountedPriceInCents), style: priceStyle),
        Text(
          formatCents(product.priceInCents),
          style: theme.textTheme.titleMedium?.copyWith(
            decoration: TextDecoration.lineThrough,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '-$discountPercent%',
            style: TextStyle(
              color: theme.colorScheme.onErrorContainer,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: product.isInStock ? () => _addToCart(context) : null,
            child: Text(product.isInStock ? 'Add to cart' : 'Out of stock'),
          ),
        ),
      ),
    );
  }

  void _addToCart(BuildContext context) {
    context.read<CartCubit>().add(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Added to cart'),
        action: SnackBarAction(
          label: 'View cart',
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const CartScreen())),
        ),
      ),
    );
  }
}
