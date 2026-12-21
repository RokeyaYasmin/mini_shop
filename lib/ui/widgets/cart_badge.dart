import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cart/cart_cubit.dart';
import '../../logic/cart/cart_state.dart';
import 'bounce_on_change.dart';
import 'round_icon_button.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (CartState previous, CartState current) =>
          previous.totalItemCount != current.totalItemCount,
      builder: (BuildContext context, CartState state) {
        final int count = state.totalItemCount;
        return RoundIconButton(
          onTap: onTap,
          tooltip: 'Open cart',
          icon: BounceOnChange(
            value: count,
            child: Badge(
              label: Text('$count'),
              isLabelVisible: count > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        );
      },
    );
  }
}
