import 'package:flutter/material.dart';

import '../../core/utils/price_formatter.dart';
import '../../data/models/product.dart';

class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.product,
    this.priceStyle,
    this.originalPriceStyle,
  });

  final Product product;
  final TextStyle? priceStyle;
  final TextStyle? originalPriceStyle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle resolvedPriceStyle =
        priceStyle ??
        theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.primary);

    if (!product.hasDiscount) {
      return Text(formatCents(product.priceInCents), style: resolvedPriceStyle);
    }

    final TextStyle resolvedOriginalStyle =
        originalPriceStyle ??
        theme.textTheme.bodySmall!.copyWith(
          decoration: TextDecoration.lineThrough,
          color: theme.colorScheme.onSurfaceVariant,
        );

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(
          formatCents(product.discountedPriceInCents),
          style: resolvedPriceStyle,
        ),
        Text(formatCents(product.priceInCents), style: resolvedOriginalStyle),
      ],
    );
  }
}
