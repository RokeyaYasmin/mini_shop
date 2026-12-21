import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/navigation/app_page_route.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/price_formatter.dart';
import '../../../data/models/cart_item.dart';
import '../../../logic/cart/cart_cubit.dart';
import '../../../logic/cart/cart_state.dart';
import '../../widgets/product_grid_shimmer.dart';
import '../order_success/order_success_screen.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (BuildContext context, CartState state) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xxxl,
            ),
            children: [
              const _SectionTitle('Order summary'),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      for (int i = 0; i < state.items.length; i++) ...[
                        _OrderSummaryRow(item: state.items[i]),
                        if (i != state.items.length - 1)
                          const Divider(height: AppSpacing.lg),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const _SectionTitle('Delivery'),
              const SizedBox(height: AppSpacing.sm),
              const _DeliveryInfoCard(),
              const SizedBox(height: AppSpacing.xl),
              const _SectionTitle('Price breakdown'),
              const SizedBox(height: AppSpacing.sm),
              _PriceBreakdownCard(state: state),
            ],
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        buildWhen: (CartState previous, CartState current) =>
            previous.totalInCents != current.totalInCents,
        builder: (BuildContext context, CartState state) =>
            _CheckoutBottomBar(totalInCents: state.totalInCents),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _OrderSummaryRow extends StatelessWidget {
  const _OrderSummaryRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Container(
            width: 40,
            height: 40,
            color: theme.colorScheme.surfaceContainerHigh,
            padding: const EdgeInsets.all(4),
            child: CachedNetworkImage(
              imageUrl: item.thumbnail,
              fit: BoxFit.contain,
              placeholder: (BuildContext context, String url) =>
                  const ShimmerBox(),
              errorWidget: (BuildContext context, String url, Object error) =>
                  Icon(
                    Icons.image_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'x${item.quantity}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          formatCents(item.lineTotalInCents),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _DeliveryInfoCard extends StatelessWidget {
  const _DeliveryInfoCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_shipping_outlined,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Standard delivery', style: theme.textTheme.bodyLarge),
                  Text(
                    '${formatCents(ApiConstants.deliveryChargeCents)} · Fixed charge',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceBreakdownCard extends StatelessWidget {
  const _PriceBreakdownCard({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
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
          ],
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

class _CheckoutBottomBar extends StatefulWidget {
  const _CheckoutBottomBar({required this.totalInCents});

  final int totalInCents;

  @override
  State<_CheckoutBottomBar> createState() => _CheckoutBottomBarState();
}

class _CheckoutBottomBarState extends State<_CheckoutBottomBar> {
  bool _placing = false;

  Future<void> _placeOrder(BuildContext context, CartState state) async {
    if (_placing) return;
    setState(() => _placing = true);
    final int amountPaidInCents = state.totalInCents;
    final int itemCount = state.totalItemCount;
    await Future.delayed(const Duration(milliseconds: 900));
    if (!context.mounted) return;
    context.read<CartCubit>().clear();
    Navigator.of(context).pushReplacement(
      AppPageRoute(
        builder: (_) => OrderSuccessScreen(
          amountPaidInCents: amountPaidInCents,
          itemCount: itemCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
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
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _placing
                    ? null
                    : () =>
                          _placeOrder(context, context.read<CartCubit>().state),
                child: _placing
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.onPrimary,
                        ),
                      )
                    : Text('Place Order · ${formatCents(widget.totalInCents)}'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
