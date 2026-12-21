import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/utils/responsive.dart';

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({super.key, this.borderRadius = BorderRadius.zero});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
      highlightColor: isDark ? Colors.grey.shade700 : Colors.grey.shade100,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius,
        ),
      ),
    );
  }
}

class ProductGridShimmer extends StatelessWidget {
  const ProductGridShimmer({super.key, required this.columns});

  final int columns;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: columns * 4,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: gridChildAspectRatioForWidth(
          MediaQuery.of(context).size.width,
        ),
      ),
      itemBuilder: (BuildContext context, int index) =>
          const _ProductCardShimmer(),
    );
  }
}

class _ProductCardShimmer extends StatelessWidget {
  const _ProductCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ShimmerBox(borderRadius: BorderRadius.circular(12)),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 14,
              child: ShimmerBox(borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 14,
              width: 60,
              child: ShimmerBox(borderRadius: BorderRadius.circular(4)),
            ),
          ],
        ),
      ),
    );
  }
}
