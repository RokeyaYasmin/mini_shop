import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/models/category.dart';
import '../../logic/categories/categories_cubit.dart';
import '../../logic/categories/categories_state.dart';
import '../../logic/products/products_cubit.dart';
import '../../logic/products/products_state.dart';
import 'product_grid_shimmer.dart';

class CategoryChips extends StatefulWidget {
  const CategoryChips({super.key});

  @override
  State<CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<CategoryChips> {
  static const String _allKey = '__all__';
  final Map<String, GlobalKey> _chipKeys = <String, GlobalKey>{};

  GlobalKey _keyFor(String id) => _chipKeys.putIfAbsent(id, () => GlobalKey());

  void _scrollIntoView(String id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? chipContext = _chipKeys[id]?.currentContext;
      if (chipContext == null) return;
      Scrollable.ensureVisible(
        chipContext,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignment: 0.5,
      );
    });
  }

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
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: categoriesState.categories.length + 1,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int index) {
                  if (index == 0) {
                    final bool isSelected = selected == null;
                    return KeyedSubtree(
                      key: _keyFor(_allKey),
                      child: _CategoryChip(
                        label: 'All',
                        selected: isSelected,
                        onSelected: () {
                          context.read<ProductsCubit>().selectCategory(null);
                          _scrollIntoView(_allKey);
                        },
                      ),
                    );
                  }
                  final Category category =
                      categoriesState.categories[index - 1];
                  final bool isSelected = selected == category.slug;
                  return KeyedSubtree(
                    key: _keyFor(category.slug),
                    child: _CategoryChip(
                      label: category.displayName,
                      selected: isSelected,
                      onSelected: () {
                        context.read<ProductsCubit>().selectCategory(
                          category.slug,
                        );
                        _scrollIntoView(category.slug);
                      },
                    ),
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 200),
      style: TextStyle(
        color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: colorScheme.primary,
        onSelected: (_) => onSelected(),
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: 5,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) => SizedBox(
          width: 70,
          height: 32,
          child: ShimmerBox(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }
}
