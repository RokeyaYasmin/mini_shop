import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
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
    final double textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final double width = MediaQuery.of(context).size.width;
    return SliverPadding(
      padding: const EdgeInsets.all(AppSpacing.md),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: gridChildAspectRatioForWidth(width, textScale),
        ),
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) => const _ProductCardShimmer(),
          childCount: columns * 4,
        ),
      ),
    );
  }
}

class _ProductCardShimmer extends StatelessWidget {
  const _ProductCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ShimmerBox(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 14,
              child: ShimmerBox(borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 14,
              width: 90,
              child: ShimmerBox(borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 12,
              width: 50,
              child: ShimmerBox(borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 16,
              width: 70,
              child: ShimmerBox(borderRadius: BorderRadius.circular(4)),
            ),
          ],
        ),
      ),
    );
  }
}
