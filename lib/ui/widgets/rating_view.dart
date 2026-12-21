import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class RatingView extends StatelessWidget {
  const RatingView({super.key, required this.rating, this.iconSize = 14});

  final double rating;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: iconSize, color: AppColors.star),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
