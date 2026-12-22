import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/navigation/app_page_route.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/price_formatter.dart';
import '../../../data/models/cart_item.dart';
import '../../../logic/cart/cart_cubit.dart';
import '../../../logic/cart/cart_state.dart';
import '../../widgets/product_grid_shimmer.dart';
import '../../widgets/quantity_stepper.dart';
import '../../widgets/state_views.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<CartCubit, CartState>(
            buildWhen: (CartState previous, CartState current) =>
                previous.totalItemCount != current.totalItemCount,
            builder: (BuildContext context, CartState state) {
              final int count = state.totalItemCount;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('My Cart'),
                  if (count > 0)
                    Text(
                      '$count item${count == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        body: BlocBuilder<CartCubit, CartState>(
          builder: (BuildContext context, CartState state) {
            if (state.isEmpty) {
              return EmptyView(
                message: 'Your cart is empty',
                subtitle: "Looks like you haven't added anything yet.",
                icon: Icons.shopping_cart_outlined,
                actionLabel: 'Start shopping',
                onAction: () => Navigator.of(
                  context,
                ).popUntil((Route<dynamic> r) => r.isFirst),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: state.items.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (BuildContext context, int index) => _CartTile(
                key: ValueKey<int>(state.items[index].productId),
                item: state.items[index],
              ),
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
          buildWhen: (CartState previous, CartState current) =>
              previous.isEmpty != current.isEmpty ||
              previous.subtotalInCents != current.subtotalInCents,
          builder: (BuildContext context, CartState state) {
            if (state.isEmpty) return const SizedBox.shrink();
            return _CartSummaryBar(state: state);
          },
        ),
      ),
    );
  }
}

class _CartTile extends StatefulWidget {
  const _CartTile({super.key, required this.item});

  final CartItem item;

  @override
  State<_CartTile> createState() => _CartTileState();
}

class _CartTileState extends State<_CartTile> {
  bool _removing = false;
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entered = true);
    });
  }

  Future<void> _removeWithUndo() async {
    final CartCubit cubit = context.read<CartCubit>();
    setState(() => _removing = true);
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    cubit.remove(widget.item.productId);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          persist: false,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          content: Text('Removed ${widget.item.title}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.restore(widget.item),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final CartItem item = widget.item;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: _removing || !_entered ? 0 : 1,
        child: _removing
            ? const SizedBox(width: double.infinity)
            : Dismissible(
                key: ValueKey<int>(item.productId),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.onError,
                  ),
                ),
                onDismissed: (DismissDirection direction) =>
                    context.read<CartCubit>().remove(item.productId),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            width: 72,
                            height: 72,
                            color: theme.colorScheme.surfaceContainerHigh,
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            child: CachedNetworkImage(
                              imageUrl: item.thumbnail,
                              fit: BoxFit.contain,
                              placeholder: (BuildContext context, String url) =>
                                  const ShimmerBox(),
                              errorWidget:
                                  (
                                    BuildContext context,
                                    String url,
                                    Object error,
                                  ) => Icon(
                                    Icons.broken_image_outlined,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _removeWithUndo,
                                    icon: const Icon(Icons.delete_outline),
                                    tooltip: 'Remove item',
                                  ),
                                ],
                              ),
                              Text(
                                formatCents(item.unitPriceInCents),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  QuantityStepper(
                                    quantity: item.quantity,
                                    onIncrement: item.quantity >= item.stock
                                        ? null
                                        : () => context
                                              .read<CartCubit>()
                                              .increment(item.productId),
                                    onDecrement: () => context
                                        .read<CartCubit>()
                                        .decrement(item.productId),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        formatCents(item.lineTotalInCents),
                                        textAlign: TextAlign.right,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _CartSummaryBar extends StatelessWidget {
  const _CartSummaryBar({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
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
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SummaryRow(label: 'Subtotal', value: state.subtotalInCents),
              const SizedBox(height: AppSpacing.xs),
              _SummaryRow(label: 'Delivery', value: state.deliveryInCents),
              const Divider(height: AppSpacing.xl),
              _SummaryRow(
                label: 'Total',
                value: state.totalInCents,
                emphasize: true,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).push(AppPageRoute(builder: (_) => const CheckoutScreen())),
                  child: Text('Checkout · ${formatCents(state.totalInCents)}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final int value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? labelStyle = emphasize
        ? theme.textTheme.titleMedium
        : theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          );
    final TextStyle? valueStyle = emphasize
        ? theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary)
        : theme.textTheme.bodyLarge;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: labelStyle,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(formatCents(value), style: valueStyle),
      ],
    );
  }
}
