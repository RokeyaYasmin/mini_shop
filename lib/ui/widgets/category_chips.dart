import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/category.dart';
import '../../logic/categories/categories_cubit.dart';
import '../../logic/categories/categories_state.dart';
import '../../logic/products/products_cubit.dart';
import '../../logic/products/products_state.dart';
import 'product_grid_shimmer.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (BuildContext context, CategoriesState categoriesState) {
        if (categoriesState.status == CategoriesStatus.loading ||
            categoriesState.status == CategoriesStatus.initial) {
          return const _CategoryChipsShimmer();
        }
        if (categoriesState.status == CategoriesStatus.failure) {
          return SizedBox(
            height: 40,
            child: Center(
              child: TextButton.icon(
                onPressed: () => context.read<CategoriesCubit>().retry(),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Retry'),
              ),
            ),
          );
        }
        return BlocBuilder<ProductsCubit, ProductsState>(
          buildWhen: (ProductsState previous, ProductsState current) =>
              previous.selectedCategory != current.selectedCategory,
          builder: (BuildContext context, ProductsState productsState) {
            final String? selected = productsState.selectedCategory;
            return SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: categoriesState.categories.length + 1,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  if (index == 0) {
                    return ChoiceChip(
                      label: const Text('All'),
                      selected: selected == null,
                      onSelected: (_) =>
                          context.read<ProductsCubit>().selectCategory(null),
                    );
                  }
                  final Category category =
                      categoriesState.categories[index - 1];
                  return ChoiceChip(
                    label: Text(category.name),
                    selected: selected == category.slug,
                    onSelected: (_) => context
                        .read<ProductsCubit>()
                        .selectCategory(category.slug),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _CategoryChipsShimmer extends StatelessWidget {
  const _CategoryChipsShimmer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: 5,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) => SizedBox(
          width: 70,
          height: 32,
          child: ShimmerBox(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }
}
