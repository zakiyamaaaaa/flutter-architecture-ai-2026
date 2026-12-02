import 'package:flutter/material.dart';

/// カート点数バッジ付きのカートボタン。
class CartIconButton extends StatelessWidget {
  const CartIconButton({
    super.key,
    required this.itemCount,
    required this.onPressed,
  });

  final int itemCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'カート',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: itemCount > 0,
        label: Text('$itemCount'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
