import 'package:flutter/material.dart';
import '../../data/models/product.dart';

enum SortOption {
  priceLowToHigh('Price: low to high'),
  priceHighToLow('Price: high to low'),
  topRated('Top rated');

  const SortOption(this.label);

  final String label;

  List<Product> apply(List<Product> products) {
    return [...products]..sort((Product a, Product b) {
      final int result = switch (this) {
        SortOption.priceLowToHigh => a.discountedPriceInCents.compareTo(
          b.discountedPriceInCents,
        ),
        SortOption.priceHighToLow => b.discountedPriceInCents.compareTo(
          a.discountedPriceInCents,
        ),
        SortOption.topRated => b.rating.compareTo(a.rating),
      };
      return result != 0 ? result : a.id.compareTo(b.id);
    });
  }
}

class SortButton extends StatelessWidget {
  const SortButton({super.key, required this.selected, required this.onSelected});

  final SortOption? selected;
  final ValueChanged<SortOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<SortOption>(
      tooltip: 'Sort products',
      icon: const Icon(Icons.sort),
      initialValue: selected,
      onSelected: onSelected,
      itemBuilder: (BuildContext context) => [
        for (final SortOption option in SortOption.values)
          PopupMenuItem<SortOption>(value: option, child: Text(option.label)),
      ],
    );
  }
}




